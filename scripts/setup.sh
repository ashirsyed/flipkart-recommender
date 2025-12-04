çç#!/bin/bash




# GCP VM Setup Script for Flipkart Product Recommender System
# This script sets up the environment on a fresh GCP VM instance

set -e  # Exit on any error

echo "=========================================="
echo "Setting up Flipkart Product Recommender System"
echo "=========================================="

# Check if running on Linux (GCP VM) or macOS (local)
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "Detected Linux environment (GCP VM)"
    echo "Note: On GCP VMs, sudo typically doesn't require a password"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Detected macOS environment (local testing)"
    echo "Note: This script is designed for Linux/GCP VM. Some commands may not work on macOS."
    echo "You may be prompted for your macOS user password for sudo commands."
else
    echo "Unknown OS type: $OSTYPE"
fi
echo ""

# Update system packages
echo "[1/7] Updating system packages..."
echo "Note: You may be prompted for your password for sudo commands"
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    sudo apt-get update -y
    sudo apt-get upgrade -y
elif [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Skipping system update on macOS (use 'brew update' manually if needed)"
else
    echo "WARNING: Unknown OS, skipping system update"
fi

# Install Python and essential tools
echo "[2/7] Installing Python and essential tools..."
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    sudo apt-get install -y \
        python3 \
        python3-pip \
        python3-venv \
        git \
        curl \
        wget \
        build-essential
elif [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Checking for Python on macOS..."
    if ! command -v python3 &> /dev/null; then
        echo "ERROR: Python3 not found. Please install it via Homebrew: brew install python3"
        exit 1
    fi
    echo "Python3 found: $(python3 --version)"
    # Check for pip and venv
    python3 -m pip --version || echo "WARNING: pip not found"
    python3 -m venv --help &> /dev/null || echo "WARNING: venv module not found"
else
    echo "WARNING: Unknown OS, skipping package installation"
fi

# Verify Python installation
python3 --version
pip3 --version

# Create application directory
echo "[3/7] Creating application directory..."
# Try to detect if we're in the project root or need to use VM path
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Check if we're in a valid project directory (has app.py or requirements.txt)
if [ -f "$PROJECT_ROOT/app.py" ] || [ -f "$PROJECT_ROOT/requirements.txt" ]; then
    APP_DIR="$PROJECT_ROOT"
    echo "Detected project directory: $APP_DIR"
elif [ -d "$HOME/flipkart-recommender" ] && [ -f "$HOME/flipkart-recommender/app.py" ]; then
    APP_DIR="$HOME/flipkart-recommender"
    echo "Using VM directory: $APP_DIR"
else
    # On VM, create the directory
    APP_DIR="$HOME/flipkart-recommender"
    mkdir -p "$APP_DIR"
    echo "Created VM directory: $APP_DIR"
    echo "NOTE: Please ensure project files are in this directory before continuing."
fi

cd "$APP_DIR"

# Clone repository (if using git) or prepare for file transfer
echo "[4/7] Preparing application files..."
# If you're using git, uncomment the following:
# git clone https://github.com/your-username/FLIPKART-PRODUCT-RECOMMENDER-SYSTEM.git .
# Otherwise, files should be transferred via scp or gcloud compute scp

# Create virtual environment
echo "[5/7] Creating Python virtual environment..."
python3 -m venv venv
source venv/bin/activate

# Upgrade pip
echo "[6/7] Upgrading pip and installing dependencies..."
pip install --upgrade pip setuptools wheel
pip install -r requirements.txt

# Check for .env file
echo "[7/7] Checking environment configuration..."
if [ ! -f .env ]; then
    echo "WARNING: .env file not found!"
    echo "Please create a .env file with the required environment variables."
    echo "You can copy env.example and fill in your values:"
    echo "  cp env.example .env"
    echo "  nano .env  # or use your preferred editor"
else
    echo "✓ .env file found"
fi

echo ""
echo "=========================================="
echo "Setup completed successfully!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Ensure your .env file is configured with all required keys"
echo "2. Run the deployment script: ./scripts/deploy.sh"
echo "3. Or start the app manually: ./scripts/start.sh"
echo ""

