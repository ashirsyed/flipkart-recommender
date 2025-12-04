# GCP VM Deployment Guide
## Flipkart Product Recommender System

This guide provides step-by-step instructions for deploying the Flipkart Product Recommender System on Google Cloud Platform (GCP) Compute Engine.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [GCP Setup](#gcp-setup)
3. [VM Instance Creation](#vm-instance-creation)
4. [Application Deployment](#application-deployment)
5. [Environment Configuration](#environment-configuration)
6. [Starting the Application](#starting-the-application)
7. [Firewall Configuration](#firewall-configuration)
8. [Monitoring and Maintenance](#monitoring-and-maintenance)
9. [Troubleshooting](#troubleshooting)

---

## Prerequisites

Before starting, ensure you have:

- **GCP Account**: A Google Cloud Platform account with billing enabled
- **GCP Project**: A GCP project created
- **gcloud CLI**: Google Cloud SDK installed and configured (optional but recommended)
- **API Keys**: 
  - Astra DB credentials (API endpoint, application token, keyspace)
  - Groq API key
- **SSH Access**: Ability to SSH into GCP VM instances

### Installing gcloud CLI (Optional)

If you don't have gcloud CLI installed:

**macOS:**
```bash
brew install google-cloud-sdk
```

**Linux:**
```bash
curl https://sdk.cloud.google.com | bash
exec -l $SHELL
```

**Windows:**
Download from: https://cloud.google.com/sdk/docs/install

**Initialize gcloud:**
```bash
gcloud init
gcloud auth login
```

---

## GCP Setup

### 1. Create a GCP Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click on the project dropdown at the top
3. Click "New Project"
4. Enter project name: `flipkart-recommender` (or your preferred name)
5. Click "Create"
6. Wait for the project to be created and select it

### 2. Enable Required APIs

Enable the Compute Engine API:

```bash
gcloud services enable compute.googleapis.com
```

Or via Console:
1. Go to "APIs & Services" > "Library"
2. Search for "Compute Engine API"
3. Click "Enable"

### 3. Set Up Billing

1. Go to "Billing" in the Cloud Console
2. Link a billing account to your project
3. Ensure billing is enabled

---

## VM Instance Creation

### Option 1: Using Google Cloud Console

1. **Navigate to Compute Engine:**
   - Go to "Compute Engine" > "VM instances"
   - Click "Create Instance"

2. **Configure the Instance:**
   - **Name**: `flipkart-recommender-vm`
   - **Region**: Choose a region close to your users (e.g., `us-central1`)
   - **Zone**: Select any zone in the region
   - **Machine Type**: 
     - For testing: `e2-medium` (2 vCPU, 4 GB RAM)
     - For production: `e2-standard-4` (4 vCPU, 16 GB RAM) or higher
   - **Boot Disk**: 
     - OS: Ubuntu 22.04 LTS
     - Boot disk type: Standard persistent disk
     - Size: 20 GB (minimum)

3. **Firewall:**
   - Check "Allow HTTP traffic"
   - Check "Allow HTTPS traffic"

4. **Advanced Options:**
   - Go to "Networking" tab
   - Add network tag: `flipkart-app`

5. **Click "Create"**

### Option 2: Using gcloud CLI

```bash
gcloud compute instances create flipkart-recommender-vm \
    --project=YOUR_PROJECT_ID \
    --zone=us-central1-a \
    --machine-type=e2-medium \
    --network-interface=network-tier=PREMIUM,stack-type=IPV4_ONLY,subnet=default \
    --maintenance-policy=MIGRATE \
    --provisioning-model=STANDARD \
    --service-account=YOUR_SERVICE_ACCOUNT@YOUR_PROJECT_ID.iam.gserviceaccount.com \
    --scopes=https://www.googleapis.com/auth/cloud-platform \
    --tags=flipkart-app,http-server,https-server \
    --create-disk=auto-delete=yes,boot=yes,device-name=flipkart-recommender-vm,image=projects/ubuntu-os-cloud/global/images/ubuntu-2204-jammy-v20241219,mode=rw,size=20,type=projects/YOUR_PROJECT_ID/zones/us-central1-a/diskTypes/pd-standard \
    --no-shielded-secure-boot \
    --shielded-vtpm \
    --shielded-integrity-monitoring \
    --labels=app=flipkart-recommender \
    --reservation-affinity=any
```

---

## Application Deployment

### Method 1: Automated Deployment (Recommended)

#### Step 1: Transfer Files to VM

**Using gcloud compute scp:**
```bash
# Transfer the entire project directory
gcloud compute scp --recurse \
    /path/to/FLIPKART-PRODUCT-RECOMMENDER-SYSTEM \
    flipkart-recommender-vm:~/ \
    --zone=us-central1-a
```

**Using scp (if you have SSH keys set up):**
```bash
scp -r /path/to/FLIPKART-PRODUCT-RECOMMENDER-SYSTEM \
    YOUR_USERNAME@EXTERNAL_IP:~/flipkart-recommender
```

**Using Git (if your code is in a repository):**
```bash
# SSH into the VM first
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a

# Then on the VM:
cd ~
git clone https://github.com/your-username/FLIPKART-PRODUCT-RECOMMENDER-SYSTEM.git flipkart-recommender
cd flipkart-recommender
```

#### Step 2: Run Setup Script

SSH into the VM:
```bash
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a
```

On the VM, navigate to the project directory and run setup:
```bash
cd ~/flipkart-recommender
chmod +x scripts/*.sh
./scripts/setup.sh
```

#### Step 3: Configure Environment Variables

```bash
# Copy the example env file
cp env.example .env

# Edit the .env file with your actual credentials
nano .env
# or
vim .env
```

Fill in all required values (see [Environment Configuration](#environment-configuration) section).

#### Step 4: Deploy the Application

```bash
./scripts/deploy.sh
```

#### Step 5: Start the Application

```bash
# For foreground execution (for testing)
./scripts/start.sh

# For background execution (production)
nohup ./scripts/start.sh > app.log 2>&1 &
```

### Method 2: Manual Deployment

If you prefer manual setup:

```bash
# 1. SSH into VM
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a

# 2. Update system
sudo apt-get update
sudo apt-get upgrade -y

# 3. Install Python and dependencies
sudo apt-get install -y python3 python3-pip python3-venv git

# 4. Navigate to home directory
cd ~
mkdir -p flipkart-recommender
cd flipkart-recommender

# 5. Transfer files (use one of the methods from Method 1)

# 6. Create virtual environment
python3 -m venv venv
source venv/bin/activate

# 7. Install dependencies
pip install --upgrade pip
pip install -r requirements.txt

# 8. Configure environment
cp env.example .env
nano .env  # Fill in your credentials

# 9. Start application
python app.py
```

---

## Environment Configuration

### Required Environment Variables

Create a `.env` file in the project root with the following variables:

```bash
# Astra DB Configuration
ASTRA_DB_API_ENDPOINT=https://your-astra-db-endpoint.datastax.com
ASTRA_DB_APPLICATION_TOKEN=your-astra-db-application-token-here
ASTRA_DB_KEYSPACE=your_keyspace_name

# Groq API Configuration
GROQ_API_KEY=your-groq-api-key-here

# Flask Configuration (Optional)
FLASK_HOST=0.0.0.0
FLASK_PORT=5000
FLASK_DEBUG=False
```

### Getting API Keys

#### Astra DB Credentials:
1. Go to [Astra DB Dashboard](https://astra.datastax.com/)
2. Create or select your database
3. Go to "Connect" tab
4. Copy:
   - **API Endpoint**: Found under "API Endpoint"
   - **Application Token**: Generate a new token or use existing one
   - **Keyspace**: Your database keyspace name

#### Groq API Key:
1. Go to [Groq Console](https://console.groq.com/)
2. Sign up or log in
3. Navigate to "API Keys"
4. Create a new API key
5. Copy the key (you won't be able to see it again)

### Security Best Practices

- **Never commit `.env` file to version control**
- Use GCP Secret Manager for production (optional):
  ```bash
  # Store secrets in GCP Secret Manager
  echo -n "your-secret-value" | gcloud secrets create astra-db-token --data-file=-
  
  # Access in your application
  from google.cloud import secretmanager
  client = secretmanager.SecretManagerServiceClient()
  name = "projects/YOUR_PROJECT/secrets/astra-db-token/versions/latest"
  response = client.access_secret_version(request={"name": name})
  secret = response.payload.data.decode("UTF-8")
  ```

---

## Starting the Application

### Development Mode (Testing)

```bash
cd ~/flipkart-recommender
source venv/bin/activate
./scripts/start.sh
```

### Production Mode (Background)

```bash
cd ~/flipkart-recommender
source venv/bin/activate

# Start in background with logging
nohup ./scripts/start.sh > app.log 2>&1 &

# Check if it's running
ps aux | grep gunicorn
# or
lsof -i :5000
```

### Using systemd (Recommended for Production)

Create a systemd service file:

```bash
sudo nano /etc/systemd/system/flipkart-recommender.service
```

Add the following content:

```ini
[Unit]
Description=Flipkart Product Recommender System
After=network.target

[Service]
Type=simple
User=YOUR_USERNAME
WorkingDirectory=/home/YOUR_USERNAME/flipkart-recommender
Environment="PATH=/home/YOUR_USERNAME/flipkart-recommender/venv/bin"
ExecStart=/home/YOUR_USERNAME/flipkart-recommender/venv/bin/gunicorn \
    -w 4 \
    -b 0.0.0.0:5000 \
    --timeout 120 \
    app:create_app
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Enable and start the service:

```bash
sudo systemctl daemon-reload
sudo systemctl enable flipkart-recommender
sudo systemctl start flipkart-recommender

# Check status
sudo systemctl status flipkart-recommender

# View logs
sudo journalctl -u flipkart-recommender -f
```

---

## Firewall Configuration

### Allow HTTP/HTTPS Traffic

1. **Via Console:**
   - Go to "VPC network" > "Firewall"
   - Click "Create Firewall Rule"
   - Name: `allow-flipkart-app`
   - Targets: `flipkart-app` (the network tag)
   - Source IP ranges: `0.0.0.0/0` (or restrict to specific IPs)
   - Protocols and ports: TCP:5000
   - Click "Create"

2. **Via gcloud CLI:**
```bash
gcloud compute firewall-rules create allow-flipkart-app \
    --allow tcp:5000 \
    --source-ranges 0.0.0.0/0 \
    --target-tags flipkart-app \
    --description "Allow traffic to Flipkart Recommender App"
```

### Get External IP

```bash
gcloud compute instances describe flipkart-recommender-vm \
    --zone=us-central1-a \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)'
```

Or check in the Console under "VM instances" > your instance > "External IP"

### Reserve Static IP (Recommended for Production)

```bash
# Create a static IP
gcloud compute addresses create flipkart-recommender-ip \
    --region=us-central1

# Assign to VM
gcloud compute instances add-access-config flipkart-recommender-vm \
    --zone=us-central1-a \
    --address=flipkart-recommender-ip
```

---

## Monitoring and Maintenance

### View Application Logs

```bash
# If using nohup
tail -f ~/flipkart-recommender/app.log

# If using systemd
sudo journalctl -u flipkart-recommender -f

# Check application status
curl http://EXTERNAL_IP:5000
curl http://EXTERNAL_IP:5000/metrics
```

### Monitor System Resources

```bash
# CPU and memory usage
htop
# or
top

# Disk usage
df -h

# Network connections
netstat -tulpn | grep 5000
```

### Update Application

```bash
cd ~/flipkart-recommender
source venv/bin/activate

# Pull latest changes (if using git)
git pull

# Run deployment script
./scripts/deploy.sh

# Restart application
./scripts/stop.sh
./scripts/start.sh

# Or if using systemd
sudo systemctl restart flipkart-recommender
```

### Backup

Regularly backup your `.env` file and any data:

```bash
# Backup .env file
cp .env .env.backup

# Backup entire application (optional)
tar -czf flipkart-recommender-backup-$(date +%Y%m%d).tar.gz ~/flipkart-recommender
```

---

## Troubleshooting

### Application Won't Start

1. **Check logs:**
   ```bash
   tail -f app.log
   # or
   sudo journalctl -u flipkart-recommender -n 50
   ```

2. **Verify environment variables:**
   ```bash
   source venv/bin/activate
   python3 -c "from flipkart.config import Config; import os; print(os.getenv('GROQ_API_KEY')[:10] if os.getenv('GROQ_API_KEY') else 'NOT SET')"
   ```

3. **Check port availability:**
   ```bash
   lsof -i :5000
   ```

4. **Test database connection:**
   ```bash
   source venv/bin/activate
   python3 -c "from flipkart.data_ingestion import DataIngestor; di = DataIngestor(); print('Connection OK')"
   ```

### Port Already in Use

```bash
# Find process using port 5000
lsof -ti:5000

# Kill the process
kill $(lsof -ti:5000)

# Or use the stop script
./scripts/stop.sh
```

### Module Not Found Errors

```bash
# Reinstall dependencies
source venv/bin/activate
pip install -r requirements.txt --force-reinstall
```

### Connection Timeout

1. Check firewall rules
2. Verify VM has external IP
3. Check security groups
4. Verify application is listening on `0.0.0.0` not `127.0.0.1`

### High Memory Usage

- Upgrade VM instance type
- Reduce Gunicorn workers: Change `-w 4` to `-w 2` in start.sh
- Monitor with: `htop` or `free -h`

### Database Connection Issues

1. Verify Astra DB credentials in `.env`
2. Check network connectivity:
   ```bash
   curl -I https://your-astra-db-endpoint.datastax.com
   ```
3. Verify API token is valid and not expired

---

## Quick Reference Commands

```bash
# SSH into VM
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a

# Transfer files
gcloud compute scp --recurse ./local/path flipkart-recommender-vm:~/remote/path --zone=us-central1-a

# Start application
cd ~/flipkart-recommender && source venv/bin/activate && ./scripts/start.sh

# Stop application
./scripts/stop.sh

# View logs
tail -f app.log

# Check status
curl http://EXTERNAL_IP:5000
curl http://EXTERNAL_IP:5000/metrics

# Restart (systemd)
sudo systemctl restart flipkart-recommender
```

---

## Next Steps

- Set up a reverse proxy (Nginx) for production
- Configure SSL/TLS certificates (Let's Encrypt)
- Set up monitoring (Prometheus + Grafana)
- Configure auto-scaling
- Set up CI/CD pipeline
- Implement health checks
- Set up log aggregation

---

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review application logs
3. Verify all environment variables are set correctly
4. Ensure all dependencies are installed

---

**Last Updated:** December 2024

