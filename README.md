# Soteria Arete

**Insurance Clarity for Everyone**

Soteria Arete is India's first AI-powered health insurance platform that transforms complex policy documents into simple language while rewarding your healthy lifestyle with free policy analysis credits.

## 🎯 Problem Statement

Insurance policies use complex legal jargon making them difficult to understand. Claim processes are opaque with poor tracking. Users lack motivation for preventive health. We solve this with AI-powered simplification, real-time claim tracking, and fitness-based rewards.

## 🚀 Unique Selling Proposition

India's first platform combining:
- **AI Policy Simplification**: Gemini AI converts complex insurance documents into plain language
- **Real-time Claim Tracking**: Aadhaar-verified tracking with SMS notifications and downloadable summaries
- **Fitness Rewards**: Earn free policy analysis credits by maintaining healthy step counts

## ✨ Key Features

### 🤖 Smart SA (Smart Simplification Assistant)
- Upload policy documents and get AI-powered plain language summaries
- Understand coverage, exclusions, and terms without legal expertise
- Powered by Google Gemini AI

### 📊 Policy Management
- View and manage all your insurance policies in one place
- Track policy details, coverage amounts, and expiry dates
- Modern, intuitive interface with light/dark mode support

### 🔍 Claim Tracker
- Real-time claim status tracking with visual timeline
- Aadhaar-based secure authentication
- Download comprehensive claim summaries with applicant and insurance details
- SMS notifications for claim updates

### 🏃 Timelapse SA (Fitness Rewards)
- Track daily steps and earn rewards
- Convert healthy habits into free policy analysis credits
- Gamified approach to preventive health

### 📱 Dashboard
- Centralized view of all insurance data
- Quick access to policies, claims, and fitness stats
- Real-time data from Supabase

## 🛠️ Technology Stack

### Frontend
- **React** with TypeScript
- **Vite** for fast development
- **TailwindCSS** for modern UI
- **Motion/Framer Motion** for animations
- **Lucide React** for icons

### Backend
- **FastAPI** (Python) for high-performance API
- **Pydantic** for data validation
- **Twilio** for SMS notifications

### Database & Services
- **Supabase** for PostgreSQL database and authentication
- **Google Gemini AI** for policy document analysis
- **Row Level Security** for data protection

## 📋 Prerequisites

- Python 3.10 or higher
- Node.js 16 or higher
- Supabase account
- Google Gemini API key
- Twilio account (optional, for SMS)

## 🚀 Quick Start

### 1. Clone and Install

```bash
# Install Python dependencies
pip install -r requirements.txt

# Install Node.js dependencies
npm install
```

### 2. Configure Environment

Create a `.env` file with:

```env
# Supabase Configuration
VITE_SUPABASE_URL=your_supabase_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key

# Gemini AI
GEMINI_API_KEY=your_gemini_api_key

# Twilio (Optional)
TWILIO_ACCOUNT_SID=your_twilio_sid
TWILIO_AUTH_TOKEN=your_twilio_token
TWILIO_PHONE_NUMBER=your_twilio_phone
```

### 3. Setup Database

Run the SQL schema in your Supabase project:

```bash
# Execute supabase-complete-schema.sql in Supabase SQL Editor
```

### 4. Run Development Servers

```bash
# Terminal 1: Start Python backend
python server.py

# Terminal 2: Start Vite frontend
npx vite
```

Access the application at:
- **Frontend**: http://localhost:5173
- **Backend API**: http://localhost:3000
- **API Docs**: http://localhost:3000/docs

## 📁 Project Structure

```
soteria-arete/
├── src/                      # Frontend React application
│   ├── components/          # Reusable UI components
│   ├── pages/              # Page components
│   ├── lib/                # Supabase client
│   ├── hooks/              # Custom React hooks
│   └── context/            # React context providers
├── routes/                  # FastAPI route handlers
├── services/               # Backend services (SMS, etc.)
├── tests/                  # Python test suite
├── server.py              # FastAPI application
├── models.py              # Pydantic data models
├── validation.py          # Input validation
└── config.py              # Configuration management
```

## 🧪 Testing

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=. --cov-report=html

# Run specific test file
pytest tests/test_api_routes.py
```

## 📚 Documentation

- [System Architecture](SYSTEM_ARCHITECTURE.md) - Technical architecture overview
- [Solution Architecture](SOLUTION_ARCHITECTURE.md) - Business and functional architecture
- [API Documentation](API_DOCUMENTATION.md) - Complete API reference
- [Supabase Setup](SUPABASE_SETUP.md) - Database configuration guide
- [Migration Guide](MIGRATION_GUIDE.md) - Node.js to Python migration details

## 🔒 Security Features

- Aadhaar-based authentication for claim tracking
- Row Level Security (RLS) on all database tables
- Masked sensitive data in logs and UI
- Secure API key management
- HTTPS-only in production

## 🎨 UI/UX Highlights

- Modern gradient-based design
- Responsive layout for all devices
- Light and dark mode support
- Smooth animations and transitions
- Accessible components
- Intuitive navigation

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 📞 Support

For support and queries:
- **24/7 Helpline**: 1800-SOTERIA
- **Email**: support@soteriaarete.com
- **Website**: https://soteriaarete.com

## 🙏 Acknowledgments

- Google Gemini AI for policy analysis
- Supabase for backend infrastructure
- Twilio for SMS notifications
- The open-source community

---

**Soteria Arete** - Making Insurance Simple, Transparent, and Rewarding

© 2024 Soteria Arete • Insurance Clarity for Everyone
