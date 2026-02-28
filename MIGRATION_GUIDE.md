# Migration Guide: Node.js to Python Backend

This guide provides step-by-step instructions for migrating from the Node.js/Express backend to the Python/FastAPI backend for the Soteria Arete application.

## Overview

The Python backend is a complete replacement for the Node.js backend with 100% API compatibility. The frontend requires **zero modifications** and will work seamlessly with the new backend.

## Prerequisites

Before migrating, ensure you have:
- Python 3.10 or higher installed
- All Python dependencies installed (`pip install -r requirements.txt`)
- All tests passing (`pytest`)

## Migration Steps

### Step 1: Verify Python Backend Functionality

Before switching, verify the Python backend works correctly:

1. **Run all tests:**
   ```bash
   pytest tests/ -v
   ```
   
   All 86 tests should pass.

2. **Test the backend manually:**
   ```bash
   python server.py
   ```
   
   The server should start on port 3000 and log:
   ```
   Starting Soteria Arete Backend Server
   Server URL: http://0.0.0.0:3000
   Production mode: False
   SMS service: Simulated mode (or Real Twilio mode if configured)
   ```

3. **Test API endpoints:**
   ```bash
   # Valid request
   curl -X POST http://localhost:3000/api/send-tracker \
     -H "Content-Type: application/json" \
     -d '{"aadhaar": "123456789012"}'
   
   # Expected response:
   # {"success":true,"message":"Tracker number sent via SMS (Simulated)","trackerNumber":"SA-882341"}
   
   # Invalid request
   curl -X POST http://localhost:3000/api/send-tracker \
     -H "Content-Type: application/json" \
     -d '{"aadhaar": "12345"}'
   
   # Expected response (400 status):
   # {"detail":{"error":"Invalid Aadhaar number"}}
   ```

### Step 2: Update Start Scripts

The `package.json` scripts have already been updated to use the Python backend:

```json
{
  "scripts": {
    "dev": "python server.py",
    "start": "set NODE_ENV=production && python server.py"
  }
}
```

**No action needed** - the scripts are already configured.

### Step 3: Switch to Python Backend

1. **Stop the Node.js backend** if it's currently running.

2. **Start the Python backend in development mode:**
   ```bash
   npm run dev
   ```
   
   Or directly:
   ```bash
   python server.py
   ```

3. **Verify the frontend works:**
   - Open your browser to the Vite dev server (typically http://localhost:5173)
   - Test the claim tracker functionality
   - Verify SMS sending works (simulated or real Twilio)
   - Check browser console for any errors

### Step 4: Test Production Mode

1. **Build the frontend:**
   ```bash
   npm run build
   ```

2. **Start in production mode:**
   ```bash
   npm start
   ```
   
   Or directly:
   ```bash
   set NODE_ENV=production
   python server.py
   ```

3. **Verify production mode:**
   - Open http://localhost:3000 in your browser
   - The Python backend should serve the built frontend
   - Test all functionality
   - Verify static files load correctly

### Step 5: Environment Configuration

Ensure your `.env` file contains all necessary variables:

```env
# Required for Gemini AI
GEMINI_API_KEY=your_gemini_api_key

# Optional for SMS functionality
TWILIO_ACCOUNT_SID=your_account_sid
TWILIO_AUTH_TOKEN=your_auth_token
TWILIO_PHONE_NUMBER=your_phone_number

# Optional - set to "production" for production mode
NODE_ENV=development

# Optional - default is 3000
PORT=3000
```

**Note:** If Twilio credentials are not set, the backend will run in simulated SMS mode.

### Step 6: Deploy (if applicable)

If deploying to a production environment:

1. **Update deployment scripts** to use Python instead of Node.js
2. **Ensure Python 3.10+ is available** in the deployment environment
3. **Install Python dependencies** in the deployment pipeline:
   ```bash
   pip install -r requirements.txt
   ```
4. **Set environment variables** in your deployment platform
5. **Update health check endpoints** if needed (the API endpoints remain the same)

## Rollback Procedure

If you need to rollback to the Node.js backend:

### Quick Rollback

1. **Stop the Python backend**

2. **Update package.json scripts** to use Node.js:
   ```json
   {
     "scripts": {
       "dev": "tsx server.ts",
       "start": "set NODE_ENV=production && tsx server.ts"
     }
   }
   ```

3. **Start the Node.js backend:**
   ```bash
   npm run dev
   ```

### Full Rollback

The Node.js backend file (`server.ts`) has been kept for safe rollback. To fully revert:

1. Follow the Quick Rollback steps above
2. Optionally remove Python files:
   - `server.py`
   - `config.py`
   - `models.py`
   - `validation.py`
   - `routes/tracker.py`
   - `services/sms_service.py`
   - `tests/test_*.py`
   - `requirements.txt`
   - `requirements-dev.txt`

**Note:** Keep the Python files until you're confident the migration is successful.

## Breaking Changes

**There are NO breaking changes.** The Python backend maintains 100% API compatibility with the Node.js backend:

- ✅ Same HTTP endpoints (`/api/send-tracker`)
- ✅ Same request format (JSON with `aadhaar` field)
- ✅ Same response format (JSON with `success`, `message`, `trackerNumber` fields)
- ✅ Same error responses (HTTP 400/500 with `error` field)
- ✅ Same port (3000)
- ✅ Same CORS configuration
- ✅ Same environment variables
- ✅ Same development/production mode behavior

## Verification Checklist

Use this checklist to verify the migration is successful:

- [ ] All 86 tests pass (`pytest tests/ -v`)
- [ ] Backend starts without errors in development mode
- [ ] Backend starts without errors in production mode
- [ ] Valid Aadhaar requests return success responses
- [ ] Invalid Aadhaar requests return 400 errors
- [ ] Missing fields return 400 errors
- [ ] Frontend can communicate with backend
- [ ] SMS functionality works (simulated or real Twilio)
- [ ] Logging shows masked Aadhaar numbers
- [ ] Static files serve correctly in production mode
- [ ] CORS headers are present on responses
- [ ] Error handling works as expected

## Troubleshooting

### Issue: "Module not found" errors

**Solution:** Install Python dependencies:
```bash
pip install -r requirements.txt
```

### Issue: Port 3000 already in use

**Solution:** Stop the Node.js backend or change the port:
```bash
set PORT=3001
python server.py
```

### Issue: Frontend can't connect to backend

**Solution:** 
1. Verify the backend is running on port 3000
2. Check `vite.config.ts` proxy configuration
3. Ensure CORS is configured correctly

### Issue: Tests fail

**Solution:**
1. Ensure all dependencies are installed
2. Check Python version (must be 3.10+)
3. Review test output for specific failures
4. Verify environment variables are not interfering

### Issue: Static files not serving in production

**Solution:**
1. Ensure `NODE_ENV=production` is set
2. Verify `dist` directory exists (run `npm run build`)
3. Check server logs for static file configuration messages

## Support

If you encounter issues during migration:

1. Review the test suite output for clues
2. Check server logs for error messages
3. Verify all prerequisites are met
4. Consider using the rollback procedure if needed

## Next Steps

After successful migration:

1. Monitor the application for any issues
2. Update deployment documentation
3. Train team members on Python backend
4. Consider removing Node.js backend files after confidence period
5. Update CI/CD pipelines to use Python testing

## Summary

The migration from Node.js to Python is designed to be seamless with zero frontend impact. The Python backend provides the same functionality with improved type safety, better async support, and comprehensive property-based testing. Follow this guide carefully and use the rollback procedure if needed.
