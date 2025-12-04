# Fix Astra DB Connection Error

## Error Message
```
[Errno 8] nodename nor servname provided, or not known
```

## Cause
The `ASTRA_DB_API_ENDPOINT` in your `.env` file is set to the example placeholder value instead of your actual Astra DB endpoint.

## Solution

### Step 1: Get Your Real Astra DB Endpoint

1. Go to [Astra DB Dashboard](https://astra.datastax.com/)
2. Select your database
3. Click on **"Connect"** tab
4. Under **"API Endpoint"**, copy the full URL (e.g., `https://abc12345-6789-0123-4567-890abcdef123-us-east1.apps.astra.datastax.com`)

### Step 2: Update Your .env File

Edit your `.env` file and replace the placeholder with your actual endpoint:

```bash
# Before (example value - doesn't work):
ASTRA_DB_API_ENDPOINT=https://your-astra-db-endpoint.datastax.com

# After (your actual endpoint):
ASTRA_DB_API_ENDPOINT=https://abc12345-6789-0123-4567-890abcdef123-us-east1.apps.astra.datastax.com
```

### Step 3: Verify Other Credentials

Make sure all these are set correctly in your `.env`:

```bash
ASTRA_DB_API_ENDPOINT=https://YOUR-ACTUAL-ENDPOINT.apps.astra.datastax.com
ASTRA_DB_APPLICATION_TOKEN=AstraCS:YOUR-ACTUAL-TOKEN-HERE
ASTRA_DB_KEYSPACE=your_actual_keyspace_name
GROQ_API_KEY=your_actual_groq_api_key
```

### Step 4: Restart the Application

After updating the `.env` file:

```bash
# Stop the app
./scripts/stop.sh

# Start the app
./scripts/start.sh
```

## Quick Test

To test if your endpoint is correct, try:

```bash
curl -I https://YOUR-ENDPOINT.apps.astra.datastax.com
```

If you get a response (even if it's an authentication error), the endpoint is valid. If you get "nodename nor servname provided", the endpoint is incorrect.

## Common Issues

1. **Missing `https://` prefix**: Make sure the endpoint starts with `https://`
2. **Extra spaces**: Remove any leading/trailing spaces
3. **Wrong region**: Make sure you're using the endpoint for the correct region
4. **Database deleted**: If the database was deleted, you'll need to create a new one

## Need Help?

- Check the [Astra DB Documentation](https://docs.datastax.com/en/astra/)
- Verify your database is active in the Astra DB dashboard
- Ensure your application token has the correct permissions

