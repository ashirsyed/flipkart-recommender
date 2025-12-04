# GCP Deployment Checklist

Use this checklist to ensure a smooth deployment process.

## Pre-Deployment

### GCP Setup
- [ ] GCP account created and billing enabled
- [ ] GCP project created
- [ ] Compute Engine API enabled
- [ ] gcloud CLI installed and configured (optional but recommended)

### API Keys & Credentials
- [ ] Astra DB account created
- [ ] Astra DB API endpoint obtained
- [ ] Astra DB application token generated
- [ ] Astra DB keyspace name noted
- [ ] Groq API account created
- [ ] Groq API key generated

### Local Preparation
- [ ] Code reviewed and tested locally
- [ ] All dependencies in `requirements.txt` are correct
- [ ] `.env` file created locally (for testing, not committed)
- [ ] Environment variables verified

## VM Creation

- [ ] VM instance created on GCP
- [ ] Appropriate machine type selected (e2-medium minimum)
- [ ] Ubuntu 22.04 LTS selected as OS
- [ ] At least 20GB disk space allocated
- [ ] HTTP/HTTPS firewall tags added
- [ ] External IP assigned (or static IP reserved)
- [ ] SSH access verified

## File Transfer

- [ ] All project files ready for transfer
- [ ] `.env` file prepared (but not transferred - create on VM)
- [ ] Files transferred to VM (via gcloud scp, scp, or git)

## VM Setup

- [ ] SSH connection to VM successful
- [ ] `setup.sh` script executed
- [ ] Virtual environment created successfully
- [ ] All dependencies installed without errors
- [ ] Python version verified (3.10+)

## Configuration

- [ ] `env.example` copied to `.env` on VM
- [ ] `ASTRA_DB_API_ENDPOINT` configured
- [ ] `ASTRA_DB_APPLICATION_TOKEN` configured
- [ ] `ASTRA_DB_KEYSPACE` configured
- [ ] `GROQ_API_KEY` configured
- [ ] Optional variables set (FLASK_HOST, FLASK_PORT, etc.)
- [ ] Environment variables validated (run `deploy.sh`)

## Deployment

- [ ] `deploy.sh` script executed successfully
- [ ] Configuration test passed
- [ ] No errors in deployment output
- [ ] Application files in correct location

## Firewall Configuration

- [ ] Firewall rule created for port 5000
- [ ] Source IP ranges configured (0.0.0.0/0 for public, or restricted)
- [ ] Firewall rule applied to VM
- [ ] External IP noted

## Application Start

- [ ] Application started successfully
- [ ] No errors in startup logs
- [ ] Application listening on correct port
- [ ] Process running (check with `lsof -i :5000` or `ps aux | grep gunicorn`)

## Testing

- [ ] Homepage accessible: `http://EXTERNAL_IP:5000`
- [ ] API endpoint responding: `http://EXTERNAL_IP:5000/get` (POST)
- [ ] Metrics endpoint working: `http://EXTERNAL_IP:5000/metrics`
- [ ] Application functionality tested
- [ ] No errors in application logs

## Production Setup (Optional)

- [ ] Systemd service installed (if using)
- [ ] Service enabled for auto-start on boot
- [ ] Service running successfully
- [ ] Logs directory created
- [ ] Log rotation configured (optional)

## Security

- [ ] `.env` file not committed to version control
- [ ] Firewall rules properly configured
- [ ] SSH keys secured
- [ ] API keys stored securely
- [ ] Consider using GCP Secret Manager for production

## Monitoring

- [ ] Application logs accessible
- [ ] Monitoring setup (Prometheus/Grafana if needed)
- [ ] Health check endpoint tested
- [ ] Resource usage monitored (CPU, memory, disk)

## Documentation

- [ ] Deployment steps documented
- [ ] Environment variables documented
- [ ] Troubleshooting guide reviewed
- [ ] Team members informed of deployment

## Post-Deployment

- [ ] Application running stably
- [ ] Performance acceptable
- [ ] Error rates within acceptable range
- [ ] Backup strategy in place
- [ ] Update/rollback procedure documented

## Troubleshooting Reference

If something goes wrong:

1. **Check logs:**
   ```bash
   tail -f app.log
   # or
   sudo journalctl -u flipkart-recommender -f
   ```

2. **Verify environment:**
   ```bash
   ./scripts/deploy.sh  # Includes validation
   ```

3. **Check process:**
   ```bash
   lsof -i :5000
   ps aux | grep gunicorn
   ```

4. **Test connectivity:**
   ```bash
   curl http://localhost:5000
   curl http://EXTERNAL_IP:5000
   ```

5. **Review firewall:**
   ```bash
   gcloud compute firewall-rules list
   ```

## Quick Commands Reference

```bash
# SSH into VM
gcloud compute ssh flipkart-recommender-vm --zone=us-central1-a

# Transfer files
gcloud compute scp --recurse ./ flipkart-recommender-vm:~/flipkart-recommender --zone=us-central1-a

# Start app
cd ~/flipkart-recommender && ./scripts/start.sh

# Stop app
./scripts/stop.sh

# View logs
tail -f app.log

# Check status (systemd)
sudo systemctl status flipkart-recommender
```

---

**Last Updated:** December 2024

