# Soteria Arete API Documentation

## Overview

This document provides complete API details for the Soteria Arete application, including both the Python backend API and Supabase integration.

---

## 🔗 API Endpoints

### Base URLs

- **Local Development**: `http://localhost:3000`
- **Frontend**: `http://localhost:5173`
- **Supabase**: `https://tzgpmxbsxcyvbpekponp.supabase.co`

---

## 📡 Python Backend API

### 1. Send Tracker SMS

**Endpoint**: `POST /api/send-tracker`

**Description**: Validates an Aadhaar number and sends a tracker number via SMS (or simulated mode).

**Request Headers**:
```
Content-Type: application/json
```

**Request Body**:
```json
{
  "aadhaar": "123456789012"
}
```

**Success Response** (200 OK):
```json
{
  "success": true,
  "message": "Tracker number sent via SMS (Simulated)",
  "trackerNumber": "SA-882341"
}
```

**Error Response** (400 Bad Request):
```json
{
  "detail": {
    "error": "Invalid Aadhaar number"
  }
}
```

**Error Response** (500 Internal Server Error):
```json
{
  "detail": {
    "error": "SMS service error message"
  }
}
```

**Validation Rules**:
- Aadhaar must be exactly 12 digits
- Aadhaar must contain only numeric characters
- Aadhaar field is required

**Example cURL**:
```bash
curl -X POST http://localhost:3000/api/send-tracker \
  -H "Content-Type: application/json" \
  -d '{"aadhaar": "123456789012"}'
```

**Example PowerShell**:
```powershell
$body = '{"aadhaar": "123456789012"}'
Invoke-WebRequest -Uri http://localhost:3000/api/send-tracker -Method POST -Body $body -ContentType "application/json"
```

---

### 2. API Documentation (Interactive)

**Endpoint**: `GET /docs`

**Description**: FastAPI automatically generates interactive API documentation.

**URL**: http://localhost:3000/docs

**Features**:
- Interactive API testing
- Request/response schemas
- Try out endpoints directly in the browser

---

### 3. Alternative API Documentation

**Endpoint**: `GET /redoc`

**Description**: Alternative documentation format (ReDoc).

**URL**: http://localhost:3000/redoc

---

## 🗄️ Supabase Database API

### Configuration

**Project URL**: `https://tzgpmxbsxcyvbpekponp.supabase.co`

**Anon Key**: 
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR6Z3BteGJzeGN5dmJwZWtwb25wIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIyMTQ1ODAsImV4cCI6MjA4Nzc5MDU4MH0.Oa1ZsiABcV6FWTdIomENtR0O0bXKqOt64btxAx1B2_w
```

---

### Database Tables

#### 1. Soteria_Arete (Policies)

**Table Name**: `Soteria_Arete`

**Description**: Main table for insurance policies.

**Columns**:
- `id` (UUID, Primary Key)
- `user_id` (UUID, Foreign Key to auth.users)
- `policy_number` (TEXT)
- `policy_holder_name` (TEXT, NOT NULL)
- `insurance_provider` (TEXT)
- `policy_type` (TEXT)
- `coverage_amount` (DECIMAL)
- `premium_amount` (DECIMAL)
- `policy_start_date` (DATE)
- `policy_end_date` (DATE)
- `status` (TEXT: 'active', 'expired', 'cancelled', 'pending')
- `created_at` (TIMESTAMP)
- `updated_at` (TIMESTAMP)

**JavaScript Example - Select All**:
```javascript
const { data, error } = await supabase
  .from('Soteria_Arete')
  .select('*');
```

**JavaScript Example - Insert**:
```javascript
const { data, error } = await supabase
  .from('Soteria_Arete')
  .insert([
    {
      policy_holder_name: 'John Doe',
      insurance_provider: 'Star Health',
      policy_type: 'Individual Health',
      coverage_amount: 500000,
      premium_amount: 12000,
      policy_start_date: '2024-01-01',
      policy_end_date: '2025-01-01',
      status: 'active'
    }
  ]);
```

**JavaScript Example - Update**:
```javascript
const { data, error } = await supabase
  .from('Soteria_Arete')
  .update({ status: 'expired' })
  .eq('id', 'policy-uuid-here');
```

**JavaScript Example - Delete**:
```javascript
const { data, error } = await supabase
  .from('Soteria_Arete')
  .delete()
  .eq('id', 'policy-uuid-here');
```

---

#### 2. Claims

**Table Name**: `claims`

**Description**: Insurance claim records.

**Columns**:
- `id` (UUID, Primary Key)
- `user_id` (UUID, Foreign Key)
- `policy_id` (UUID, Foreign Key to Soteria_Arete)
- `tracker_number` (TEXT, UNIQUE, NOT NULL)
- `aadhaar_number` (TEXT, NOT NULL)
- `claim_amount` (DECIMAL)
- `claim_type` (TEXT)
- `hospital_name` (TEXT)
- `admission_date` (DATE)
- `discharge_date` (DATE)
- `claim_status` (TEXT: 'pending', 'approved', 'rejected', 'under_review', 'processing')
- `claim_description` (TEXT)
- `documents_uploaded` (BOOLEAN)
- `created_at` (TIMESTAMP)
- `updated_at` (TIMESTAMP)

**JavaScript Example - Create Claim**:
```javascript
const { data, error } = await supabase
  .from('claims')
  .insert([
    {
      tracker_number: 'SA-882341',
      aadhaar_number: '123456789012',
      claim_amount: 50000,
      claim_type: 'Hospitalization',
      hospital_name: 'Apollo Hospital',
      claim_status: 'pending'
    }
  ]);
```

**JavaScript Example - Get User Claims**:
```javascript
const { data, error } = await supabase
  .from('claims')
  .select('*')
  .eq('user_id', userId)
  .order('created_at', { ascending: false });
```

---

#### 3. User Profiles

**Table Name**: `user_profiles`

**Description**: Extended user profile information.

**Columns**:
- `id` (UUID, Primary Key, references auth.users)
- `full_name` (TEXT)
- `phone_number` (TEXT)
- `aadhaar_number` (TEXT, UNIQUE)
- `date_of_birth` (DATE)
- `address` (TEXT)
- `city` (TEXT)
- `state` (TEXT)
- `pincode` (TEXT)
- `created_at` (TIMESTAMP)
- `updated_at` (TIMESTAMP)

**JavaScript Example - Get Profile**:
```javascript
const { data, error } = await supabase
  .from('user_profiles')
  .select('*')
  .eq('id', userId)
  .single();
```

---

#### 4. Claim Documents

**Table Name**: `claim_documents`

**Description**: Documents uploaded for claims.

**Columns**:
- `id` (UUID, Primary Key)
- `claim_id` (UUID, Foreign Key)
- `document_type` (TEXT, NOT NULL)
- `document_name` (TEXT, NOT NULL)
- `document_url` (TEXT, NOT NULL)
- `file_size` (INTEGER)
- `uploaded_by` (UUID, Foreign Key)
- `uploaded_at` (TIMESTAMP)

---

#### 5. SMS Notifications

**Table Name**: `sms_notifications`

**Description**: Log of SMS notifications sent.

**Columns**:
- `id` (UUID, Primary Key)
- `user_id` (UUID, Foreign Key)
- `claim_id` (UUID, Foreign Key)
- `phone_number` (TEXT, NOT NULL)
- `message` (TEXT, NOT NULL)
- `tracker_number` (TEXT)
- `status` (TEXT: 'sent', 'failed', 'pending')
- `sent_at` (TIMESTAMP)

---

#### 6. Policy Analysis

**Table Name**: `policy_analysis`

**Description**: AI-analyzed policy data.

**Columns**:
- `id` (UUID, Primary Key)
- `user_id` (UUID, Foreign Key)
- `policy_id` (UUID, Foreign Key)
- `policy_text` (TEXT)
- `summary` (TEXT)
- `coverage_details` (JSONB)
- `key_terms` (JSONB)
- `exclusions` (TEXT[])
- `waiting_periods` (TEXT)
- `verdict` (TEXT)
- `analysis_credits_used` (INTEGER)
- `analyzed_at` (TIMESTAMP)

---

#### 7. Step Tracker

**Table Name**: `step_tracker`

**Description**: Daily step count and rewards.

**Columns**:
- `id` (UUID, Primary Key)
- `user_id` (UUID, Foreign Key)
- `date` (DATE, NOT NULL)
- `steps` (INTEGER)
- `points_earned` (INTEGER)
- `credits_earned` (INTEGER)
- `created_at` (TIMESTAMP)

---

#### 8. User Activity Log

**Table Name**: `user_activity_log`

**Description**: Audit log of user activities.

**Columns**:
- `id` (UUID, Primary Key)
- `user_id` (UUID, Foreign Key)
- `activity_type` (TEXT, NOT NULL)
- `activity_description` (TEXT)
- `ip_address` (TEXT)
- `user_agent` (TEXT)
- `created_at` (TIMESTAMP)

---

## 🔐 Authentication

### Supabase Auth

**Sign Up**:
```javascript
const { data, error } = await supabase.auth.signUp({
  email: 'user@example.com',
  password: 'password123'
});
```

**Sign In**:
```javascript
const { data, error } = await supabase.auth.signInWithPassword({
  email: 'user@example.com',
  password: 'password123'
});
```

**Sign Out**:
```javascript
const { error } = await supabase.auth.signOut();
```

**Get Current User**:
```javascript
const { data: { user } } = await supabase.auth.getUser();
```

**Get Session**:
```javascript
const { data: { session } } = await supabase.auth.getSession();
```

---

## 🔒 Row Level Security (RLS)

All tables have RLS enabled. Users can only access their own data.

**Example Policy**:
```sql
-- Users can only view their own policies
CREATE POLICY "Users can view their own policies"
  ON public.Soteria_Arete FOR SELECT
  USING (auth.uid() = user_id);
```

---

## 📦 Storage API

### Claim Documents Bucket

**Bucket Name**: `claim-documents`

**Upload File**:
```javascript
const { data, error } = await supabase.storage
  .from('claim-documents')
  .upload(`${userId}/${fileName}`, file);
```

**Get Public URL**:
```javascript
const { data } = supabase.storage
  .from('claim-documents')
  .getPublicUrl(`${userId}/${fileName}`);
```

**Download File**:
```javascript
const { data, error } = await supabase.storage
  .from('claim-documents')
  .download(`${userId}/${fileName}`);
```

---

## 🔄 Real-time Subscriptions

**Subscribe to Table Changes**:
```javascript
const channel = supabase
  .channel('table-changes')
  .on(
    'postgres_changes',
    {
      event: '*',
      schema: 'public',
      table: 'claims'
    },
    (payload) => {
      console.log('Change received!', payload);
    }
  )
  .subscribe();
```

**Unsubscribe**:
```javascript
supabase.removeChannel(channel);
```

---

## 🧪 Testing the API

### Using cURL

**Test Send Tracker**:
```bash
curl -X POST http://localhost:3000/api/send-tracker \
  -H "Content-Type: application/json" \
  -d '{"aadhaar": "123456789012"}'
```

### Using PowerShell

**Test Send Tracker**:
```powershell
$body = '{"aadhaar": "123456789012"}'
Invoke-WebRequest -Uri http://localhost:3000/api/send-tracker -Method POST -Body $body -ContentType "application/json"
```

### Using JavaScript (Fetch)

**Test Send Tracker**:
```javascript
fetch('http://localhost:3000/api/send-tracker', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    aadhaar: '123456789012'
  })
})
.then(response => response.json())
.then(data => console.log(data));
```

---

## 📊 Environment Variables

**Required Variables** (in `.env` file):

```env
# Supabase Configuration
VITE_SUPABASE_URL=https://tzgpmxbsxcyvbpekponp.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# Gemini AI (Optional)
GEMINI_API_KEY=your_gemini_api_key

# Twilio SMS (Optional)
TWILIO_ACCOUNT_SID=your_account_sid
TWILIO_AUTH_TOKEN=your_auth_token
TWILIO_PHONE_NUMBER=your_phone_number

# Server Configuration
PORT=3000
NODE_ENV=development
```

---

## 🚀 Quick Start

### Start Backend
```bash
python server.py
```

### Start Frontend
```bash
npx vite
```

### Access Points
- Frontend: http://localhost:5173/
- Backend API: http://localhost:3000/
- API Docs: http://localhost:3000/docs
- Supabase Dashboard: https://app.supabase.com/project/tzgpmxbsxcyvbpekponp

---

## 📚 Additional Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Supabase Documentation](https://supabase.com/docs)
- [Supabase JavaScript Client](https://supabase.com/docs/reference/javascript/introduction)
- [Python Backend Migration Guide](./MIGRATION_GUIDE.md)
- [Supabase Setup Guide](./SUPABASE_SETUP.md)

---

## 🐛 Troubleshooting

### API Not Responding
- Check if Python backend is running: `python server.py`
- Verify port 3000 is not in use
- Check server logs for errors

### Supabase Connection Issues
- Verify environment variables are set correctly
- Check Supabase project is active
- Ensure RLS policies are configured
- Check browser console for errors

### CORS Errors
- Backend CORS is configured for all origins in development
- In production, restrict to specific domains

---

## 📞 Support

For issues or questions:
1. Check the API documentation above
2. Review the SUPABASE_SETUP.md file
3. Check server logs for error messages
4. Verify database schema is applied correctly
