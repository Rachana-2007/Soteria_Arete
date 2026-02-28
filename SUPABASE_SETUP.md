# Supabase Integration Guide

This document explains how to use Supabase in your Soteria Arete application.

## Setup Instructions

### 1. Get Your Supabase Credentials

1. Go to [Supabase Dashboard](https://app.supabase.com/)
2. Create a new project or select an existing one
3. Navigate to **Settings** → **API**
4. Copy your:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **Anon/Public Key** (starts with `eyJ...`)

### 2. Configure Environment Variables

Update your `.env` file with your Supabase credentials:

```env
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key-here
```

### 3. Restart the Development Server

After updating the `.env` file, restart your Vite dev server:

```bash
# Stop the current server (Ctrl+C)
# Then restart:
npx vite
```

## Usage Examples

### Basic Usage - Direct Client Access

```typescript
import { supabase } from './lib/supabase';

// Query data
const { data, error } = await supabase
  .from('your_table')
  .select('*');

// Insert data
const { data, error } = await supabase
  .from('your_table')
  .insert({ column: 'value' });

// Update data
const { data, error } = await supabase
  .from('your_table')
  .update({ column: 'new_value' })
  .eq('id', 123);

// Delete data
const { data, error } = await supabase
  .from('your_table')
  .delete()
  .eq('id', 123);
```

### Using the Custom Hook

```typescript
import { useSupabase } from './hooks/useSupabase';

function MyComponent() {
  const { user, session, loading, supabase } = useSupabase();

  if (loading) {
    return <div>Loading...</div>;
  }

  if (!user) {
    return <div>Please log in</div>;
  }

  return (
    <div>
      <h1>Welcome, {user.email}</h1>
      {/* Your component content */}
    </div>
  );
}
```

### Authentication Examples

```typescript
import { authHelpers } from './hooks/useSupabase';

// Sign up a new user
const handleSignUp = async () => {
  const { data, error } = await authHelpers.signUp(
    'user@example.com',
    'password123'
  );
  
  if (error) {
    console.error('Sign up error:', error.message);
  } else {
    console.log('User created:', data.user);
  }
};

// Sign in an existing user
const handleSignIn = async () => {
  const { data, error } = await authHelpers.signIn(
    'user@example.com',
    'password123'
  );
  
  if (error) {
    console.error('Sign in error:', error.message);
  } else {
    console.log('Signed in:', data.user);
  }
};

// Sign out
const handleSignOut = async () => {
  const { error } = await authHelpers.signOut();
  
  if (error) {
    console.error('Sign out error:', error.message);
  } else {
    console.log('Signed out successfully');
  }
};

// Reset password
const handleResetPassword = async () => {
  const { data, error } = await authHelpers.resetPassword('user@example.com');
  
  if (error) {
    console.error('Reset password error:', error.message);
  } else {
    console.log('Password reset email sent');
  }
};
```

### Real-time Subscriptions

```typescript
import { supabase } from './lib/supabase';
import { useEffect } from 'react';

function RealtimeComponent() {
  useEffect(() => {
    // Subscribe to changes in a table
    const channel = supabase
      .channel('table-changes')
      .on(
        'postgres_changes',
        {
          event: '*', // Listen to all events (INSERT, UPDATE, DELETE)
          schema: 'public',
          table: 'your_table',
        },
        (payload) => {
          console.log('Change received!', payload);
        }
      )
      .subscribe();

    // Cleanup subscription on unmount
    return () => {
      supabase.removeChannel(channel);
    };
  }, []);

  return <div>Listening for real-time updates...</div>;
}
```

### Storage (File Upload/Download)

```typescript
import { supabase } from './lib/supabase';

// Upload a file
const uploadFile = async (file: File) => {
  const { data, error } = await supabase.storage
    .from('your-bucket')
    .upload(`folder/${file.name}`, file);

  if (error) {
    console.error('Upload error:', error.message);
  } else {
    console.log('File uploaded:', data);
  }
};

// Get public URL for a file
const getFileUrl = (filePath: string) => {
  const { data } = supabase.storage
    .from('your-bucket')
    .getPublicUrl(filePath);

  return data.publicUrl;
};

// Download a file
const downloadFile = async (filePath: string) => {
  const { data, error } = await supabase.storage
    .from('your-bucket')
    .download(filePath);

  if (error) {
    console.error('Download error:', error.message);
  } else {
    // Create a download link
    const url = URL.createObjectURL(data);
    const a = document.createElement('a');
    a.href = url;
    a.download = filePath.split('/').pop() || 'download';
    a.click();
  }
};
```

## Integration with Existing Authentication

If you want to replace the current localStorage-based authentication with Supabase:

### Update Login Component

```typescript
import { authHelpers } from '../hooks/useSupabase';

const handleLogin = async (email: string, password: string) => {
  const { data, error } = await authHelpers.signIn(email, password);
  
  if (error) {
    setError(error.message);
  } else {
    // User is automatically stored in Supabase session
    navigate('/');
  }
};
```

### Update ProtectedRoute Component

```typescript
import { useSupabase } from '../hooks/useSupabase';

const ProtectedRoute = ({ children }: { children: React.ReactNode }) => {
  const { user, loading } = useSupabase();
  
  if (loading) {
    return <div>Loading...</div>;
  }
  
  if (!user) {
    return <Navigate to="/login" />;
  }
  
  return <>{children}</>;
};
```

## Database Schema Example

Here's an example schema for a claims tracking system:

```sql
-- Create claims table
create table claims (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users not null,
  aadhaar text not null,
  tracker_number text not null,
  status text default 'pending',
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable Row Level Security
alter table claims enable row level security;

-- Create policy: Users can only see their own claims
create policy "Users can view their own claims"
  on claims for select
  using (auth.uid() = user_id);

-- Create policy: Users can insert their own claims
create policy "Users can insert their own claims"
  on claims for insert
  with check (auth.uid() = user_id);
```

## Troubleshooting

### Environment Variables Not Loading

- Make sure your `.env` file is in the root directory
- Restart the Vite dev server after changing `.env`
- Environment variables must start with `VITE_` to be exposed to the client

### CORS Errors

- Check that your Supabase project allows requests from `http://localhost:5173`
- Go to **Authentication** → **URL Configuration** in Supabase dashboard
- Add `http://localhost:5173` to the allowed redirect URLs

### Authentication Not Persisting

- Supabase automatically handles session persistence in localStorage
- Make sure you're not clearing localStorage elsewhere in your app
- Check browser console for any Supabase errors

## Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase JavaScript Client](https://supabase.com/docs/reference/javascript/introduction)
- [Supabase Auth](https://supabase.com/docs/guides/auth)
- [Supabase Database](https://supabase.com/docs/guides/database)
- [Supabase Storage](https://supabase.com/docs/guides/storage)
