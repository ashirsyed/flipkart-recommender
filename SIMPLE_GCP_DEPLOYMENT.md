# Simple GCP VM Deployment Guide
## Step-by-Step Instructions

This guide will help you deploy the Flipkart Product Recommender System to GCP in under 30 minutes.

---

## Prerequisites Checklist

Before starting, make sure you have:
- [ ] GCP account (sign up at https://cloud.google.com/)
- [ ] Billing enabled on your GCP project
- [ ] Astra DB account and credentials ready
- [ ] Groq API key ready
- [ ] `gcloud` CLI installed (optional but recommended)

---

## Step 1: Create GCP Project (2 minutes)

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click the project dropdown at the top
3. Click **"New Project"**
4. Enter project name: `flipkart-recommender`
5. Click **"Create"**
6. Wait for creation, then select the project

**Enable Billing:**
- Go to **"Billing"** in the left menu
- Link a billing account (you'll get $300 free credit for new accounts)

---

## Step 2: Create VM Instance (5 minutes)

### Option A: Using Google Cloud Console (Easiest)

1. **Navigate to Compute Engine:**
   - In the left menu, go to **"Compute Engine"** > **"VM instances"**
   - Click **"Create Instance"**

2. **Basic Configuration:**
   - **Name**: `flipkart-recommender-vm`
   - **Region**: Choose closest to you (e.g., `us-central1`, `us-east1`, `asia-southeast1`)
   - **Zone**: Any zone in the region (e.g., `us-central1-a`)

3. **Machine Configuration:**
   - **Machine family**: General-purpose
   - **Machine type**: **`e2-standard-2`** (2 vCPU, 8GB RAM)
     - *Why this?* Enough for 1 worker with embedding model (~4GB) + OS overhead
     - *For production with more traffic, use `e2-standard-4` (4 vCPU, 16GB RAM)*

4. **Boot Disk:**
   - Click **"Change"** under Boot disk
   - **Operating System**: Ubuntu
   - **Version**: Ubuntu 22.04 LTS
   - **Boot disk type**: Standard persistent disk
   - **Size**: 30 GB (minimum, 50GB recommended)
   - Click **"Select"**

5. **Firewall:**
   - Check **"Allow HTTP traffic"**
   - Check **"Allow HTTPS traffic"**

6. **Click "Create"** and wait 1-2 minutes

### Option B: Using gcloud CLI (Faster)

```bash
# Set your project
gcloud config set project YOUR_PROJECT_ID

# Create VM
gcloud compute instances create flipkart-recommender-vm \
    --zone=us-central1-a \
    --machine-type=e2-standard-2 \
    --image-family=ubuntu-2204-lts \
    --image-project=ubuntu-os-cloud \
    --boot-disk-size=50GB \
    --tags=http-server,https-server
```

---

## Step 3: Configure Firewall (1 minute)

Allow traffic on port 5000:

### Option A: Console
1. Go to **"VPC network"** > **"Firewall"**
2. Click **"Create Firewall Rule"**
3. **Name**: `allow-flipkart-app`
4. **Targets**: All instances in the network
5. **Source IP ranges**: `0.0.0.0/0` (or restrict to your IP)
6. **Protocols and ports**: Check **TCP** and enter `5000`
7. Click **"Create"**

### Option B: gcloud CLI
```bash
gcloud compute firewall-rules create allow-flipkart-app \
    --allow tcp:5000 \
    --source-ranges 0.0.0.0/0 \
    --description "Allow traffic to Flipkart Recommender App"
```

---

## Step 4: Get VM External IP (1 minute)

### Option A: Console
- Go to **"Compute Engine"** > **"VM instances"**
- Find your VM and copy the **External IP**

### Option B: gcloud CLI
```bash
gcloud compute instances describe flipkart-recommender-vm \
    --zone=us-central1-a \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)'
```

**Save this IP address** - you'll need it later!

---

## Step 5: Transfer Files to VM (5 minutes)

### Option A: Using gcloud compute scp (Recommended)

```bash
# From your local machine, in the project directory
cd /path/to/FLIPKART-PRODUCT-RECOMMENDER-SYSTEM

# Transfer all files (excluding .env for security)
gcloud compute scp --recurse \
    --zone=us-central1-a \
    --exclude=".env" \
    --exclude=".git" \
    --exclude="__pycache__" \
    --exclude="*.pyc" \
    ./ \
    flipkart-recommender-vm:~/flipkart-recommender
```

### Option B: Using Git (If your code is in a repository)

```bash
# SSH into VM first
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a

# Then on the VM:
cd ~
git clone https://github.com/your-username/FLIPKART-PRODUCT-RECOMMENDER-SYSTEM.git flipkart-recommender
cd flipkart-recommender
```

---

## Step 6: SSH into VM and Setup (5 minutes)

```bash
# SSH into the VM
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a
```

Once connected, run:

```bash
# Navigate to project directory
cd ~/flipkart-recommender

# Make scripts executable
chmod +x scripts/*.sh

# Run setup script
./scripts/setup.sh
```

This will:
- Update system packages
- Install Python and dependencies
- Create virtual environment
- Install Python packages

**Wait for it to complete** (takes 3-5 minutes)

---

## Step 7: Configure Environment Variables (3 minutes)

```bash
# Copy example env file
cp env.example .env

# Edit the .env file
nano .env
```

Fill in your actual credentials:

```bash
# Astra DB Configuration (get from https://astra.datastax.com/)
ASTRA_DB_API_ENDPOINT=https://your-actual-endpoint.apps.astra.datastax.com
ASTRA_DB_APPLICATION_TOKEN=AstraCS:your-actual-token-here
ASTRA_DB_KEYSPACE=your_keyspace_name

# Groq API Configuration (get from https://console.groq.com/)
GROQ_API_KEY=your-actual-groq-api-key

# Flask Configuration
FLASK_HOST=0.0.0.0
FLASK_PORT=5000
FLASK_DEBUG=False

# Gunicorn Configuration (1 worker = ~4GB RAM, adjust if you have more RAM)
GUNICORN_WORKERS=1
```

**Save and exit** (Ctrl+X, then Y, then Enter in nano)

---

## Step 8: Deploy Application (2 minutes)

```bash
# Run deployment script
./scripts/deploy.sh
```

This will:
- Verify environment variables
- Install/update dependencies
- Test configuration

If you see "✓ All required environment variables are set", you're good!

---

## Step 9: Start Application (1 minute)

```bash
# Start in background
nohup ./scripts/start.sh > app.log 2>&1 &

# Check if it's running
tail -f app.log
```

Wait for "Booting worker" message. Press Ctrl+C to stop viewing logs.

---

## Step 10: Test Application (1 minute)

```bash
# Get your VM's external IP (if you forgot)
gcloud compute instances describe flipkart-recommender-vm \
    --zone=us-central1-a \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)'

# Test from your local machine
curl http://YOUR_VM_EXTERNAL_IP:5000

# Or open in browser
# http://YOUR_VM_EXTERNAL_IP:5000
```

You should see the homepage HTML!

---

## Step 11: Set Up Auto-Start (Optional but Recommended)

To make the app start automatically on VM reboot:

```bash
# Install systemd service
./scripts/install-systemd.sh

# Start and enable service
sudo systemctl start flipkart-recommender
sudo systemctl enable flipkart-recommender

# Check status
sudo systemctl status flipkart-recommender
```

---

## Quick Reference Commands

### Check Application Status
```bash
# View logs
tail -f app.log

# Check if running
lsof -i :5000

# Check process
ps aux | grep gunicorn
```

### Stop Application
```bash
./scripts/stop.sh
```

### Restart Application
```bash
./scripts/stop.sh
./scripts/start.sh
```

### Update Application
```bash
# Pull latest changes (if using git)
git pull

# Redeploy
./scripts/deploy.sh

# Restart
./scripts/stop.sh && ./scripts/start.sh
```

---

## Recommended VM Sizes

### Development/Testing
- **Machine Type**: `e2-standard-2` (2 vCPU, 8GB RAM)
- **Cost**: ~$50-60/month
- **Workers**: 1
- **Good for**: Testing, low traffic (<100 requests/day)

### Production (Low-Medium Traffic)
- **Machine Type**: `e2-standard-4` (4 vCPU, 16GB RAM)
- **Cost**: ~$100-120/month
- **Workers**: 2
- **Good for**: Up to 1000 requests/day

### Production (High Traffic)
- **Machine Type**: `e2-standard-8` (8 vCPU, 32GB RAM)
- **Cost**: ~$200-240/month
- **Workers**: 4
- **Good for**: 5000+ requests/day

---

## Database Setup

### Astra DB (Vector Database)
- **What it is**: Vector database for storing embeddings
- **How many**: 1 database is enough
- **Cost**: Free tier available (up to 5GB storage)
- **Setup**: 
  1. Go to https://astra.datastax.com/
  2. Create a database (choose region close to your VM)
  3. Get API endpoint, token, and keyspace name
  4. Add to `.env` file

### Groq API (LLM)
- **What it is**: API for LLM inference (no database needed)
- **How many**: Just need 1 API key
- **Cost**: Pay per use (very affordable)
- **Setup**:
  1. Go to https://console.groq.com/
  2. Create account and get API key
  3. Add to `.env` file

---

## Troubleshooting

### Can't connect to VM
```bash
# Check firewall rules
gcloud compute firewall-rules list

# Check VM is running
gcloud compute instances list
```

### Application not starting
```bash
# Check logs
tail -50 app.log

# Check environment variables
cat .env

# Verify Python packages
source venv/bin/activate
pip list | grep langchain
```

### Out of memory errors
```bash
# Reduce workers in .env
echo "GUNICORN_WORKERS=1" >> .env

# Restart
./scripts/stop.sh && ./scripts/start.sh
```

### Can't access from browser
```bash
# Check firewall rule exists
gcloud compute firewall-rules describe allow-flipkart-app

# Check app is listening
lsof -i :5000

# Test from VM itself
curl http://localhost:5000
```

---

## Cost Estimation

### Monthly Costs (Approximate)

**VM (e2-standard-2)**: $50-60/month
- 24/7 running
- Can use preemptible instances to save 80% (but they can be stopped)

**Astra DB**: Free tier available
- Up to 5GB storage free
- Beyond that: ~$0.25/GB/month

**Groq API**: Pay per use
- Very affordable (~$0.0001 per request)
- Free tier available

**Total**: ~$50-70/month for basic setup

### Cost Optimization Tips

1. **Use Preemptible VMs**: Save 80% but can be stopped (not for production)
2. **Stop VM when not in use**: Only pay for running time
3. **Use smaller VM**: Start with e2-standard-2, scale up if needed
4. **Reserve instances**: Save 30-60% with 1-3 year commitments

---

## Next Steps

1. ✅ Application is running
2. Set up domain name (optional)
3. Set up SSL certificate (Let's Encrypt)
4. Set up monitoring (Cloud Monitoring)
5. Set up backups
6. Configure auto-scaling (if needed)

---

## Support

If you encounter issues:
1. Check the logs: `tail -f app.log`
2. Verify environment variables: `cat .env`
3. Check VM status: `gcloud compute instances describe flipkart-recommender-vm --zone=us-central1-a`
4. Review troubleshooting section above

**That's it! Your application should now be running on GCP! 🎉**

