#!/bin/bash

# Local Deployment Script - Deploys to GCP VM from your local machine
# Usage: ./scripts/deploy-from-local.sh [VM_NAME] [ZONE] [PROJECT_ID]

set -e

VM_NAME=${1:-"flipkart-recommender-vm"}
ZONE=${2:-"us-central1-a"}
PROJECT_ID=${3:-""}

echo "=========================================="
echo "Deploying to GCP VM from Local Machine"
echo "=========================================="
echo "VM Name: $VM_NAME"
echo "Zone: $ZONE"
echo "Project: $PROJECT_ID"
echo ""

# Check if gcloud is installed
if ! command -v gcloud &> /dev/null; then
    echo "ERROR: gcloud CLI is not installed."
    echo "Please install it from: https://cloud.google.com/sdk/docs/install"
    exit 1
fi

# Set project if provided
if [ ! -z "$PROJECT_ID" ]; then
    echo "Setting GCP project to: $PROJECT_ID"
    gcloud config set project "$PROJECT_ID"
fi

# Check if VM exists
echo "[1/5] Checking if VM exists..."
if ! gcloud compute instances describe "$VM_NAME" --zone="$ZONE" &> /dev/null; then
    echo "ERROR: VM '$VM_NAME' not found in zone '$ZONE'"
    echo "Please create the VM first or check the name/zone."
    exit 1
fi

# Transfer files
echo "[2/5] Transferring files to VM..."
gcloud compute scp --recurse \
    --zone="$ZONE" \
    ./ \
    "$VM_NAME:~/flipkart-recommender" \
    --exclude=".git" \
    --exclude="__pycache__" \
    --exclude="*.pyc" \
    --exclude=".env"

# Run setup on VM
echo "[3/5] Running setup on VM..."
gcloud compute ssh "$VM_NAME" --zone="$ZONE" --command="
    cd ~/flipkart-recommender
    chmod +x scripts/*.sh
    if [ ! -d venv ]; then
        ./scripts/setup.sh
    fi
"

# Check for .env file
echo "[4/5] Checking environment configuration..."
gcloud compute ssh "$VM_NAME" --zone="$ZONE" --command="
    cd ~/flipkart-recommender
    if [ ! -f .env ]; then
        echo 'WARNING: .env file not found on VM!'
        echo 'Please SSH into the VM and create it:'
        echo '  gcloud compute ssh $VM_NAME --zone=$ZONE'
        echo '  cd ~/flipkart-recommender'
        echo '  cp env.example .env'
        echo '  nano .env'
    else
        echo '✓ .env file found'
    fi
"

# Deploy application
echo "[5/5] Deploying application..."
gcloud compute ssh "$VM_NAME" --zone="$ZONE" --command="
    cd ~/flipkart-recommender
    source venv/bin/activate
    ./scripts/deploy.sh
"

# Get external IP
EXTERNAL_IP=$(gcloud compute instances describe "$VM_NAME" \
    --zone="$ZONE" \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)')

echo ""
echo "=========================================="
echo "Deployment completed!"
echo "=========================================="
echo ""
echo "VM External IP: $EXTERNAL_IP"
echo ""
echo "To start the application, SSH into the VM and run:"
echo "  gcloud compute ssh $VM_NAME --zone=$ZONE"
echo "  cd ~/flipkart-recommender"
echo "  ./scripts/start.sh"
echo ""
echo "Or start in background:"
echo "  nohup ./scripts/start.sh > app.log 2>&1 &"
echo ""
echo "Application will be available at: http://$EXTERNAL_IP:5000"
echo ""
echo "Don't forget to configure firewall rules:"
echo "  gcloud compute firewall-rules create allow-flipkart-app \\"
echo "      --allow tcp:5000 \\"
echo "      --source-ranges 0.0.0.0/0"
echo ""

