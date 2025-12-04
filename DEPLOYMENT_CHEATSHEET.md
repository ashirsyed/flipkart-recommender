# GCP Deployment Cheat Sheet
## Copy-Paste Commands

## 1. Create VM (Choose ONE)

### Small (Testing) - $50/month
```bash
gcloud compute instances create flipkart-recommender-vm \
    --zone=us-central1-a \
    --machine-type=e2-standard-2 \
    --image-family=ubuntu-2204-lts \
    --image-project=ubuntu-os-cloud \
    --boot-disk-size=50GB \
    --tags=http-server,https-server
```

### Medium (Production) - $100/month
```bash
gcloud compute instances create flipkart-recommender-vm \
    --zone=us-central1-a \
    --machine-type=e2-standard-4 \
    --image-family=ubuntu-2204-lts \
    --image-project=ubuntu-os-cloud \
    --boot-disk-size=50GB \
    --tags=http-server,https-server
```

## 2. Allow Port 5000
```bash
gcloud compute firewall-rules create allow-flipkart-app \
    --allow tcp:5000 \
    --source-ranges 0.0.0.0/0
```

## 3. Transfer Files
```bash
gcloud compute scp --recurse \
    --zone=us-central1-a \
    --exclude=".env" \
    --exclude=".git" \
    ./ \
    flipkart-recommender-vm:~/flipkart-recommender
```

## 4. SSH and Setup
```bash
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a
```

Then on VM:
```bash
cd ~/flipkart-recommender
chmod +x scripts/*.sh
./scripts/setup.sh
```

## 5. Configure Environment
```bash
cp env.example .env
nano .env
# Fill in your credentials, save (Ctrl+X, Y, Enter)
```

## 6. Deploy and Start
```bash
./scripts/deploy.sh
nohup ./scripts/start.sh > app.log 2>&1 &
```

## 7. Get IP and Test
```bash
# Get IP
gcloud compute instances describe flipkart-recommender-vm \
    --zone=us-central1-a \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)'

# Test
curl http://YOUR_IP:5000
```

## Quick Commands

### Stop App
```bash
./scripts/stop.sh
```

### Start App
```bash
./scripts/start.sh
```

### View Logs
```bash
tail -f app.log
```

### Check Status
```bash
lsof -i :5000
```

---

## Instance Types Summary

| Type | vCPU | RAM | Cost/Month | Use Case |
|------|------|-----|------------|----------|
| e2-standard-2 | 2 | 8GB | $50-60 | Testing, Low traffic |
| e2-standard-4 | 4 | 16GB | $100-120 | Production, Medium traffic |
| e2-standard-8 | 8 | 32GB | $200-240 | High traffic |

## Database Summary

- **Astra DB**: 1 database needed (vector store)
- **Groq API**: 1 API key needed (LLM)
- **No other databases required**

