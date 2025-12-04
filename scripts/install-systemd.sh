#!/bin/bash

# Install systemd service for Flipkart Product Recommender System

set -e

echo "=========================================="
echo "Installing systemd service"
echo "=========================================="

APP_DIR="$HOME/flipkart-recommender"
SERVICE_FILE="flipkart-recommender.service"
CURRENT_USER=$(whoami)

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    echo "Please do not run this script as root. It will use sudo when needed."
    exit 1
fi

# Navigate to app directory
cd "$APP_DIR"

# Create logs directory
mkdir -p logs

# Create service file from template
echo "[1/4] Creating systemd service file..."
sed "s|YOUR_USERNAME|$CURRENT_USER|g" scripts/systemd-service-template.service > /tmp/$SERVICE_FILE

# Move service file to systemd directory
echo "[2/4] Installing service file..."
sudo cp /tmp/$SERVICE_FILE /etc/systemd/system/

# Reload systemd
echo "[3/4] Reloading systemd daemon..."
sudo systemctl daemon-reload

# Enable service
echo "[4/4] Enabling service..."
sudo systemctl enable $SERVICE_FILE

echo ""
echo "=========================================="
echo "Service installed successfully!"
echo "=========================================="
echo ""
echo "To start the service:"
echo "  sudo systemctl start flipkart-recommender"
echo ""
echo "To check status:"
echo "  sudo systemctl status flipkart-recommender"
echo ""
echo "To view logs:"
echo "  sudo journalctl -u flipkart-recommender -f"
echo ""

