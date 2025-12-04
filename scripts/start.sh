#!/bin/bash

# GCP VM Start Script for Flipkart Product Recommender System
# This script starts the Flask application

set -e  # Exit on any error

echo "=========================================="
echo "Starting Flipkart Product Recommender System"
echo "=========================================="

# Get the application directory
# Try to detect if we're in the project root or need to use VM path
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Check if we're in a valid project directory (has app.py or requirements.txt)
if [ -f "$PROJECT_ROOT/app.py" ] || [ -f "$PROJECT_ROOT/requirements.txt" ]; then
    APP_DIR="$PROJECT_ROOT"
elif [ -d "$HOME/flipkart-recommender" ] && [ -f "$HOME/flipkart-recommender/app.py" ]; then
    APP_DIR="$HOME/flipkart-recommender"
else
    echo "ERROR: Could not find project directory."
    echo "Please run this script from the project root or ensure the project is in ~/flipkart-recommender"
    exit 1
fi

cd "$APP_DIR"
echo "Using project directory: $APP_DIR"

# Activate virtual environment
if [ ! -d "venv" ]; then
    echo "ERROR: Virtual environment not found. Please run setup.sh first."
    exit 1
fi
source venv/bin/activate

# Check for .env file
if [ ! -f .env ]; then
    echo "ERROR: .env file not found!"
    echo "Please create a .env file with the required environment variables."
    exit 1
fi

# Load environment variables
export $(grep -v '^#' .env | xargs)

# Disable Metal/MPS on macOS to avoid XPC connection errors
# Force CPU usage for PyTorch (used by embedding models)
export PYTORCH_ENABLE_MPS_FALLBACK=1
export PYTORCH_MPS_HIGH_WATERMARK_RATIO=0.0

# Get host and port from environment or use defaults
FLASK_HOST=${FLASK_HOST:-"0.0.0.0"}
FLASK_PORT=${FLASK_PORT:-"5000"}
FLASK_DEBUG=${FLASK_DEBUG:-"False"}
GUNICORN_WORKERS=${GUNICORN_WORKERS:-"1"}

# Check if port is already in use
if lsof -Pi :$FLASK_PORT -sTCP:LISTEN -t >/dev/null ; then
    echo "WARNING: Port $FLASK_PORT is already in use."
    echo "Please stop the existing process or change the FLASK_PORT in .env"
    exit 1
fi

echo "Starting Flask application..."
echo "Host: $FLASK_HOST"
echo "Port: $FLASK_PORT"
echo "Debug: $FLASK_DEBUG"
echo ""
echo "Application will be available at: http://$FLASK_HOST:$FLASK_PORT"
echo "Press Ctrl+C to stop the application"
echo ""

# Start the application
# Using gunicorn for production (recommended)
if command -v gunicorn &> /dev/null; then
    echo "Starting with Gunicorn (production mode)..."
    # Reduced workers to 1 by default to avoid memory issues with embedding models
    # Each worker loads the embedding model which can be memory-intensive (~2-4GB RAM each)
    # Adjust GUNICORN_WORKERS in .env file based on available RAM
    echo "Using $GUNICORN_WORKERS worker(s) (set GUNICORN_WORKERS in .env to change)"
    gunicorn -w $GUNICORN_WORKERS -b $FLASK_HOST:$FLASK_PORT --timeout 120 --access-logfile - --error-logfile - app:app
else
    echo "Gunicorn not found. Starting with Flask development server..."
    echo "WARNING: This is not recommended for production!"
    export FLASK_APP=app.py
    export FLASK_ENV=production
    python app.py
fi

