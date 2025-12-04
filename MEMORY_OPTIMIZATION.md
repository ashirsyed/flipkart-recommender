# Memory Optimization Guide

## Issue: Out of Memory Errors

If you're seeing `Worker (pid:XXX) was sent SIGKILL! Perhaps out of memory?` errors, this is because each Gunicorn worker loads the embedding model separately, which is memory-intensive.

## Solution: Reduce Number of Workers

### Quick Fix

1. **Stop the application:**
   ```bash
   ./scripts/stop.sh
   ```

2. **Set GUNICORN_WORKERS in your .env file:**
   ```bash
   echo "GUNICORN_WORKERS=1" >> .env
   ```

3. **Restart the application:**
   ```bash
   ./scripts/start.sh
   ```

### Memory Requirements

- **1 worker**: ~2-4GB RAM (recommended for most systems)
- **2 workers**: ~4-8GB RAM
- **4 workers**: ~8-16GB RAM (original default - too high for most systems)

### Why This Happens

Each Gunicorn worker process:
1. Loads the Flask application
2. Loads the embedding model (`BAAI/bge-base-en-v1.5`) - **~2-4GB RAM**
3. Loads the vector store connection
4. Loads the RAG chain

With 4 workers, you need **8-16GB of available RAM**, which is why workers are being killed.

### Recommended Settings

**For Development/Testing:**
```bash
GUNICORN_WORKERS=1
```

**For Production (if you have 8GB+ RAM):**
```bash
GUNICORN_WORKERS=2
```

**For Production (if you have 16GB+ RAM):**
```bash
GUNICORN_WORKERS=2-4
```

### Alternative: Use Lighter Embedding Model

If you need more workers, consider using a lighter embedding model:

1. Update `flipkart/config.py`:
   ```python
   EMBEDDING_MODEL = "sentence-transformers/all-MiniLM-L6-v2"  # Lighter model
   ```

2. This model uses ~200MB RAM instead of ~2GB, allowing more workers.

### Monitoring Memory Usage

Check memory usage:
```bash
# On Linux
free -h

# On macOS
vm_stat

# Check process memory
ps aux | grep gunicorn
```

### Systemd Service

If using systemd, update the service file to use 1 worker (already updated in template):
```ini
ExecStart=.../gunicorn -w 1 ...
```

### Performance Considerations

- **1 worker** handles ~50-100 requests/second (sufficient for most use cases)
- **2 workers** handle ~100-200 requests/second
- More workers = more concurrent requests but require more RAM

For most applications, **1 worker is sufficient** unless you're expecting very high traffic.

