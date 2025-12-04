#!/bin/bash

# GCP VM Stop Script for Flipkart Product Recommender System
# This script stops the running Flask application

echo "=========================================="
echo "Stopping Flipkart Product Recommender System"
echo "=========================================="

# Get port from environment or use default
FLASK_PORT=${FLASK_PORT:-"5000"}

# Find and kill the process running on the port
PID=$(lsof -ti:$FLASK_PORT)

if [ -z "$PID" ]; then
    echo "No process found running on port $FLASK_PORT"
    exit 0
fi

echo "Found process $PID running on port $FLASK_PORT"
echo "Stopping process..."

# Try graceful shutdown first
kill $PID

# Wait a bit
sleep 2

# Check if still running
if lsof -Pi :$FLASK_PORT -sTCP:LISTEN -t >/dev/null ; then
    echo "Process still running, forcing shutdown..."
    kill -9 $PID
fi

echo "Application stopped successfully"

