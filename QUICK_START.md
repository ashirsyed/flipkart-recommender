# Quick Start Guide - GCP Deployment

This is a condensed guide for quickly deploying the Flipkart Product Recommender System on GCP.

## Prerequisites Checklist

- [ ] GCP account with billing enabled
- [ ] GCP project created
- [ ] gcloud CLI installed (optional)
- [ ] Astra DB credentials ready
- [ ] Groq API key ready

## 5-Minute Deployment

### Step 1: Create VM Instance

**Via Console:**
1. Go to Compute Engine > VM instances > Create
2. Name: `flipkart-recommender-vm`
3. Machine: `e2-medium` (2 vCPU, 4GB RAM)
4. Boot disk: Ubuntu 22.04 LTS, 20GB
5. Firewall: Check HTTP and HTTPS
6. Click Create

**Via CLI:**
```bash
gcloud compute instances create flipkart-recommender-vm \
    --zone=us-central1-a \
    --machine-type=e2-medium \
    --image-family=ubuntu-2204-lts \
    --image-project=ubuntu-os-cloud \
    --tags=http-server,https-server
```

### Step 2: Transfer Files

```bash
# Get your VM's external IP
EXTERNAL_IP=$(gcloud compute instances describe flipkart-recommender-vm \
    --zone=us-central1-a \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)')

# Transfer files
gcloud compute scp --recurse \
    ./ \
    flipkart-recommender-vm:~/flipkart-recommender \
    --zone=us-central1-a
```

### Step 3: SSH and Setup

```bash
# SSH into VM
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a

# On the VM, run:
cd ~/flipkart-recommender
chmod +x scripts/*.sh
./scripts/setup.sh
```

### Step 4: Configure Environment

```bash
# Copy and edit env file
cp env.example .env
nano .env
```

Fill in:
- `ASTRA_DB_API_ENDPOINT`
- `ASTRA_DB_APPLICATION_TOKEN`
- `ASTRA_DB_KEYSPACE`
- `GROQ_API_KEY`

### Step 5: Deploy and Start

```bash
# Deploy
./scripts/deploy.sh

# Start (background)
nohup ./scripts/start.sh > app.log 2>&1 &
```

### Step 6: Configure Firewall

```bash
# Allow port 5000
gcloud compute firewall-rules create allow-flipkart-app \
    --allow tcp:5000 \
    --source-ranges 0.0.0.0/0 \
    --target-tags http-server
```

### Step 7: Test

```bash
# Get external IP
gcloud compute instances describe flipkart-recommender-vm \
    --zone=us-central1-a \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)'

# Test in browser or curl
curl http://EXTERNAL_IP:5000
```

## Environment Variables Required

Create `.env` file with:

```bash
ASTRA_DB_API_ENDPOINT=https://your-endpoint.datastax.com
ASTRA_DB_APPLICATION_TOKEN=your-token
ASTRA_DB_KEYSPACE=your_keyspace
GROQ_API_KEY=your-groq-key
FLASK_HOST=0.0.0.0
FLASK_PORT=5000
FLASK_DEBUG=False
```

## Production Setup (Optional)

For production, use systemd service:

```bash
# Install systemd service
./scripts/install-systemd.sh

# Start service
sudo systemctl start flipkart-recommender

# Enable auto-start on boot
sudo systemctl enable flipkart-recommender
```

## Common Commands

```bash
# View logs
tail -f app.log

# Stop app
./scripts/stop.sh

# Restart app
./scripts/stop.sh && ./scripts/start.sh

# Check if running
lsof -i :5000
```

## Troubleshooting

**App won't start:**
- Check `.env` file exists and has all variables
- Verify API keys are correct
- Check logs: `tail -f app.log`

**Can't access from browser:**
- Check firewall rules
- Verify VM has external IP
- Check app is listening on `0.0.0.0:5000`

**Port in use:**
```bash
./scripts/stop.sh
```

For detailed information, see [GCP_DEPLOYMENT.md](./GCP_DEPLOYMENT.md)

