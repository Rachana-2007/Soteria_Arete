<div align="center">
<img width="1200" height="475" alt="GHBanner" src="https://github.com/user-attachments/assets/0aa67016-6eaf-458a-adb2-6e31a0763ed6" />
</div>

# Run and deploy your AI Studio app

This contains everything you need to run your app locally.

View your app in AI Studio: https://ai.studio/apps/add66f3e-1a48-4aba-b080-c8aa0a94f19f

## Run Locally

**Prerequisites:**  
- Python 3.10 or higher
- Node.js (for frontend build)

### Setup

1. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```

2. Install Node.js dependencies (for frontend):
   ```bash
   npm install
   ```

3. Configure environment variables:
   - Copy `.env.example` to `.env` (or create `.env.local`)
   - Set the `GEMINI_API_KEY` to your Gemini API key
   - Optionally set Twilio credentials for SMS functionality:
     - `TWILIO_ACCOUNT_SID`
     - `TWILIO_AUTH_TOKEN`
     - `TWILIO_PHONE_NUMBER`
   - If Twilio credentials are not set, the app will run in simulated SMS mode

### Development Mode

Run the app in development mode with hot-reload:

```bash
npm run dev
```

This starts the Python backend on port 3000. The Vite dev server will run separately and proxy API requests to the backend.

### Production Mode

1. Build the frontend:
   ```bash
   npm run build
   ```

2. Start the production server:
   ```bash
   npm start
   ```

The Python backend will serve both the API and the built frontend files from the `dist` directory.

### Environment Variables

- `GEMINI_API_KEY` (required): Your Gemini API key
- `TWILIO_ACCOUNT_SID` (optional): Twilio account SID for SMS
- `TWILIO_AUTH_TOKEN` (optional): Twilio auth token for SMS
- `TWILIO_PHONE_NUMBER` (optional): Twilio phone number for SMS
- `NODE_ENV` (optional): Set to "production" for production mode
- `PORT` (optional): Server port (default: 3000)

### Testing

Run the test suite:

```bash
pytest
```

Run tests with coverage:

```bash
pytest --cov=. --cov-report=html
```
