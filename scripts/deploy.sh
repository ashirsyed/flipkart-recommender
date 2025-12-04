#!/bin/bash

# GCP VM Deployment Script for Flipkart Product Recommender System
# This script deploys the application to the GCP VM

set -e  # Exit on any error

echo "=========================================="
echo "Deploying Flipkart Product Recommender System"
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
echo "[1/5] Activating virtual environment..."
if [ ! -d "venv" ]; then
    echo "ERROR: Virtual environment not found. Please run setup.sh first."
    exit 1
fi
source venv/bin/activate

# Pull latest changes (if using git)
echo "[2/5] Updating application files..."
# Uncomment if using git:
# git pull origin main

# Install/update dependencies
echo "[3/5] Installing/updating dependencies..."
pip install --upgrade pip
pip install -r requirements.txt

# Verify .env file exists
echo "[4/5] Verifying environment configuration..."
if [ ! -f .env ]; then
    echo "ERROR: .env file not found!"
    echo "Please create a .env file with the required environment variables."
    echo "You can copy env.example and fill in your values:"
    echo "  cp env.example .env"
    echo "  nano .env"
    exit 1
fi

# Load environment variables
export $(grep -v '^#' .env | xargs)

# Test configuration
echo "[5/5] Testing configuration..."
python3 -c "
from flipkart.config import Config
import os
from dotenv import load_dotenv
load_dotenv()

required_vars = [
    'ASTRA_DB_API_ENDPOINT',
    'ASTRA_DB_APPLICATION_TOKEN',
    'ASTRA_DB_KEYSPACE',
    'GROQ_API_KEY'
]

missing = [var for var in required_vars if not os.getenv(var)]
if missing:
    print(f'ERROR: Missing environment variables: {missing}')
    exit(1)
else:
    print('✓ All required environment variables are set')
"

if [ $? -ne 0 ]; then
    echo "ERROR: Configuration test failed!"
    exit 1
fi

echo ""
echo "=========================================="
echo "Deployment completed successfully!"
echo "=========================================="
echo ""
echo "To start the application, run:"
echo "  ./scripts/start.sh"
echo ""
echo "Or to run in the background:"
echo "  nohup ./scripts/start.sh > app.log 2>&1 &"
echo ""

