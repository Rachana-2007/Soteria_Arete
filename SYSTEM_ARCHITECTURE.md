# Soteria Arete - System Architecture

## Document Information

**Version**: 1.0  
**Last Updated**: February 2026  
**Author**: Development Team  
**Status**: Active

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [System Overview](#system-overview)
3. [Architecture Layers](#architecture-layers)
4. [Component Architecture](#component-architecture)
5. [Data Architecture](#data-architecture)
6. [Security Architecture](#security-architecture)
7. [Integration Architecture](#integration-architecture)
8. [Deployment Architecture](#deployment-architecture)
9. [Technology Stack](#technology-stack)
10. [Scalability & Performance](#scalability--performance)

---

## Executive Summary

Soteria Arete is a modern health insurance claim tracking and policy management system built with a microservices-inspired architecture. The system leverages cloud-native technologies, serverless components, and modern web frameworks to provide a scalable, secure, and user-friendly platform for managing health insurance policies and claims.

### Key Architectural Principles

- **Separation of Concerns**: Clear separation between frontend, backend, and data layers
- **API-First Design**: RESTful APIs for all system interactions
- **Cloud-Native**: Leveraging Supabase for database, authentication, and storage
- **Security by Default**: Row-level security, encrypted communications, secure authentication
- **Scalability**: Horizontal scaling capabilities for all components
- **Maintainability**: Modular design with clear interfaces and documentation

---

## System Overview

### High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                           End Users                                  │
│                    (Web Browsers / Mobile)                           │
└────────────────────────────┬────────────────────────────────────────┘
                             │ HTTPS
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      Presentation Layer                              │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  React Frontend (Vite)                                       │   │
│  │  - Dashboard, Policies, Claims, Profile                      │   │
│  │  - Real-time Updates, Responsive UI                          │   │
│  └──────────────────────────────────────────────────────────────┘   │
└────────────────────────────┬────────────────────────────────────────┘
                             │ REST API / WebSocket
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      Application Layer                               │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Python Backend (FastAPI)                                    │   │
│  │  - API Routes, Business Logic                                │   │
│  │  - Validation, Authentication                                │   │
│  └──────────────────────────────────────────────────────────────┘   │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                ┌────────────┼────────────┐
                │            │            │
                ▼            ▼            ▼
┌──────────────────┐ ┌──────────────┐ ┌──────────────────┐
│  Supabase        │ │  Twilio      │ │  Google Gemini   │
│  - PostgreSQL    │ │  - SMS API   │ │  - AI Analysis   │
│  - Auth          │ │              │ │                  │
│  - Storage       │ │              │ │                  │
│  - Real-time     │ │              │ │                  │
└──────────────────┘ └──────────────┘ └──────────────────┘
```

### System Components

1. **Frontend Application**: React-based SPA with Vite
2. **Backend API**: Python FastAPI server
3. **Database**: Supabase PostgreSQL
4. **Authentication**: Supabase Auth
5. **Storage**: Supabase Storage
6. **SMS Service**: Twilio API
7. **AI Service**: Google Gemini API

---

## Architecture Layers

### 1. Presentation Layer

**Technology**: React 19, TypeScript, Tailwind CSS, Motion (Framer Motion)

**Responsibilities**:
- User interface rendering
- Client-side routing
- State management
- Real-time updates
- Form validation
- Responsive design

**Key Components**:
```
src/
├── pages/
│   ├── Dashboard.tsx       # Policy analysis & overview
│   ├── Policies.tsx        # Policy management
│   ├── ClaimTracker.tsx    # Claim tracking
│   ├── Profile.tsx         # User profile
│   ├── Login.tsx           # Authentication
│   └── Signup.tsx          # User registration
├── components/
│   ├── Layout.tsx          # Main layout wrapper
│   ├── PolicyManager.tsx   # CRUD for policies
│   ├── SoteriaAreteData.tsx # Data display
│   └── StepsWidget.tsx     # Fitness tracking
├── services/
│   └── gemini.ts           # AI service integration
├── hooks/
│   └── useSupabase.ts      # Supabase hooks
└── context/
    └── ThemeContext.tsx    # Theme management
```

**Communication**:
- REST API calls to backend
- WebSocket connections for real-time updates
- Direct Supabase client for database operations

---

### 2. Application Layer

**Technology**: Python 3.10+, FastAPI, Uvicorn

**Responsibilities**:
- Business logic execution
- API endpoint management
- Request validation
- Authentication & authorization
- SMS integration
- Error handling

**Architecture Pattern**: Layered Architecture

```
server.py (Entry Point)
    ├── routes/
    │   └── tracker.py          # API endpoints
    ├── services/
    │   └── sms_service.py      # SMS business logic
    ├── models.py               # Data models (Pydantic)
    ├── validation.py           # Input validation
    └── config.py               # Configuration management
```

**API Design**:
- RESTful principles
- JSON request/response
- HTTP status codes
- CORS enabled
- OpenAPI documentation

---

### 3. Data Layer

**Technology**: Supabase (PostgreSQL 14+)

**Database Schema**:

```sql
┌─────────────────────┐
│   auth.users        │  (Supabase managed)
│  - id (UUID)        │
│  - email            │
│  - encrypted_pwd    │
└──────────┬──────────┘
           │
           │ 1:1
           ▼
┌─────────────────────┐
│  user_profiles      │
│  - id (FK)          │
│  - full_name        │
│  - aadhaar_number   │
│  - phone_number     │
└──────────┬──────────┘
           │
           │ 1:N
           ▼
┌─────────────────────┐      ┌─────────────────────┐
│  Soteria_Arete      │      │  claims             │
│  - id               │◄─────┤  - id               │
│  - user_id (FK)     │ 1:N  │  - policy_id (FK)   │
│  - policy_number    │      │  - tracker_number   │
│  - coverage_amount  │      │  - claim_status     │
└─────────────────────┘      └──────────┬──────────┘
                                        │
                                        │ 1:N
                                        ▼
                             ┌─────────────────────┐
                             │  claim_documents    │
                             │  - id               │
                             │  - claim_id (FK)    │
                             │  - document_url     │
                             └─────────────────────┘
```

**Data Access Patterns**:
- Row Level Security (RLS) for all tables
- Indexed queries for performance
- Real-time subscriptions for live updates
- Automatic timestamps (created_at, updated_at)

---

## Component Architecture

### Frontend Components

#### 1. Authentication Flow
```
┌─────────┐     ┌──────────┐     ┌──────────────┐
│  Login  │────▶│ Supabase │────▶│ Protected    │
│  Page   │     │   Auth   │     │   Routes     │
└─────────┘     └──────────┘     └──────────────┘
```

#### 2. Policy Management Flow
```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│ PolicyManager│────▶│   Supabase   │────▶│  Database    │
│  Component   │     │    Client    │     │  (RLS)       │
└──────────────┘     └──────────────┘     └──────────────┘
```

#### 3. Claim Tracking Flow
```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│ ClaimTracker │────▶│ Python API   │────▶│   Twilio     │
│  Component   │     │  /send-track │     │   SMS API    │
└──────────────┘     └──────────────┘     └──────────────┘
```

### Backend Components

#### 1. Request Processing Pipeline
```
HTTP Request
    │
    ▼
┌─────────────────┐
│  CORS Middleware│
└────────┬────────┘
         ▼
┌─────────────────┐
│  FastAPI Router │
└────────┬────────┘
         ▼
┌─────────────────┐
│  Validation     │
└────────┬────────┘
         ▼
┌─────────────────┐
│  Business Logic │
└────────┬────────┘
         ▼
┌─────────────────┐
│  External APIs  │
└────────┬────────┘
         ▼
HTTP Response
```

#### 2. SMS Service Architecture
```
┌─────────────────────────────────────┐
│         SMSService Class            │
├─────────────────────────────────────┤
│  + __init__(config: SMSConfig)      │
│  + is_configured() -> bool          │
│  + send_tracker_sms() -> SMSResult  │
└─────────────────────────────────────┘
         │
         ├──▶ Real Mode: Twilio API
         └──▶ Simulated Mode: Mock Response
```

---

## Data Architecture

### Data Flow Diagram

```
┌──────────────┐
│   User       │
└──────┬───────┘
       │
       ▼
┌──────────────────────────────────────┐
│  Frontend (React)                    │
│  - Form Input                        │
│  - Client-side Validation            │
└──────┬───────────────────────────────┘
       │
       ├──▶ Direct to Supabase (Policies, Claims)
       │    └──▶ PostgreSQL with RLS
       │
       └──▶ Via Python API (SMS, Validation)
            └──▶ External Services
```

### Data Storage Strategy

**1. Structured Data (PostgreSQL)**
- User profiles
- Policies
- Claims
- Activity logs

**2. Unstructured Data (Supabase Storage)**
- Policy documents (PDF)
- Claim documents
- Medical reports
- Receipts

**3. Cache Layer (Future)**
- Redis for session management
- Frequently accessed policies
- User preferences

---

## Security Architecture

### Security Layers

```
┌─────────────────────────────────────────────┐
│  Layer 1: Network Security                  │
│  - HTTPS/TLS 1.3                            │
│  - CORS policies                            │
└─────────────────────────────────────────────┘
┌─────────────────────────────────────────────┐
│  Layer 2: Authentication                    │
│  - Supabase Auth (JWT)                      │
│  - Email/Password                           │
│  - Session management                       │
└─────────────────────────────────────────────┘
┌─────────────────────────────────────────────┐
│  Layer 3: Authorization                     │
│  - Row Level Security (RLS)                 │
│  - User-based access control                │
└─────────────────────────────────────────────┘
┌─────────────────────────────────────────────┐
│  Layer 4: Data Security                     │
│  - Encrypted at rest                        │
│  - Encrypted in transit                     │
│  - PII masking in logs                      │
└─────────────────────────────────────────────┘
```

### Authentication Flow

```
1. User Login
   └──▶ Supabase Auth
        └──▶ JWT Token Generated
             └──▶ Token stored in localStorage
                  └──▶ Token sent with each request
                       └──▶ Backend validates token
                            └──▶ RLS enforces data access
```

### Data Protection

- **Aadhaar Numbers**: Masked in logs (1234****5678)
- **Passwords**: Hashed with bcrypt
- **API Keys**: Environment variables only
- **Session Tokens**: HTTP-only cookies (future)

---

## Integration Architecture

### External Service Integrations

#### 1. Twilio SMS Integration
```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  Backend API │────▶│ SMS Service  │────▶│   Twilio     │
│              │     │   Layer      │     │   REST API   │
└──────────────┘     └──────────────┘     └──────────────┘
                            │
                            └──▶ Fallback: Simulated Mode
```

**Configuration**:
- Account SID
- Auth Token
- Phone Number
- Fallback to simulation if not configured

#### 2. Google Gemini AI Integration
```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  Frontend    │────▶│ Gemini       │────▶│  Google AI   │
│  Dashboard   │     │  Service     │     │   Platform   │
└──────────────┘     └──────────────┘     └──────────────┘
```

**Use Cases**:
- Policy document analysis
- Coverage explanation
- Key terms extraction
- Exclusions identification

#### 3. Supabase Integration
```
┌──────────────┐     ┌──────────────┐
│  Frontend    │────▶│  Supabase    │
│  Components  │     │  Client SDK  │
└──────────────┘     └──────┬───────┘
                            │
                ┌───────────┼───────────┐
                ▼           ▼           ▼
         ┌──────────┐ ┌─────────┐ ┌─────────┐
         │PostgreSQL│ │  Auth   │ │ Storage │
         └──────────┘ └─────────┘ └─────────┘
```

---

## Deployment Architecture

### Development Environment

```
┌─────────────────────────────────────────────┐
│  Developer Machine                          │
│  ┌─────────────┐      ┌─────────────┐      │
│  │  Vite Dev   │      │  Python     │      │
│  │  Server     │      │  Backend    │      │
│  │  :5173      │      │  :3000      │      │
│  └─────────────┘      └─────────────┘      │
└─────────────────────────────────────────────┘
         │                      │
         └──────────┬───────────┘
                    ▼
         ┌─────────────────────┐
         │  Supabase Cloud     │
         │  (Development)      │
         └─────────────────────┘
```

### Production Environment (Recommended)

```
┌─────────────────────────────────────────────┐
│  CDN (Cloudflare / Vercel)                  │
│  - Static Assets                            │
│  - Frontend Build                           │
└────────────────┬────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────┐
│  Application Server (Railway / Render)      │
│  - Python Backend                           │
│  - FastAPI                                  │
│  - Uvicorn                                  │
└────────────────┬────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────┐
│  Supabase Cloud (Production)                │
│  - PostgreSQL Database                      │
│  - Authentication                           │
│  - Storage                                  │
│  - Real-time                                │
└─────────────────────────────────────────────┘
```

### Deployment Strategy

**Frontend**:
- Build: `npm run build`
- Deploy to: Vercel / Netlify / Cloudflare Pages
- CDN distribution
- Automatic HTTPS

**Backend**:
- Container: Docker (optional)
- Deploy to: Railway / Render / Heroku
- Auto-scaling enabled
- Health checks configured

**Database**:
- Managed by Supabase
- Automatic backups
- Point-in-time recovery
- Connection pooling

---

## Technology Stack

### Frontend Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| React | 19.0 | UI Framework |
| TypeScript | 5.8 | Type Safety |
| Vite | 6.2 | Build Tool |
| Tailwind CSS | 4.1 | Styling |
| Motion | 12.23 | Animations |
| React Router | 7.13 | Routing |
| Supabase JS | Latest | Database Client |

### Backend Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| Python | 3.10+ | Programming Language |
| FastAPI | Latest | Web Framework |
| Uvicorn | Latest | ASGI Server |
| Pydantic | Latest | Data Validation |
| Python-dotenv | Latest | Config Management |
| Twilio | 9.10+ | SMS Service |

### Database & Services

| Service | Purpose |
|---------|---------|
| Supabase | Database, Auth, Storage |
| PostgreSQL | Relational Database |
| Twilio | SMS Notifications |
| Google Gemini | AI Analysis |

### Development Tools

| Tool | Purpose |
|------|---------|
| Pytest | Testing Framework |
| Hypothesis | Property-based Testing |
| Git | Version Control |
| VS Code | IDE |

---

## Scalability & Performance

### Horizontal Scaling

**Frontend**:
- Static files served via CDN
- Infinite scalability
- Global distribution

**Backend**:
- Stateless API design
- Multiple instances behind load balancer
- Auto-scaling based on CPU/memory

**Database**:
- Supabase handles scaling
- Connection pooling
- Read replicas (if needed)

### Performance Optimization

**Frontend**:
- Code splitting
- Lazy loading
- Image optimization
- Caching strategies

**Backend**:
- Async/await for I/O operations
- Database query optimization
- Response caching
- Connection pooling

**Database**:
- Indexed columns
- Query optimization
- Materialized views (future)

### Monitoring & Observability

**Metrics to Track**:
- API response times
- Error rates
- Database query performance
- User session duration
- SMS delivery rates

**Tools** (Future):
- Application Performance Monitoring (APM)
- Log aggregation
- Error tracking (Sentry)
- Uptime monitoring

---

## Disaster Recovery

### Backup Strategy

**Database**:
- Automatic daily backups (Supabase)
- Point-in-time recovery
- 30-day retention

**Code**:
- Git version control
- GitHub repository
- Branch protection

### Recovery Procedures

1. **Database Failure**: Restore from Supabase backup
2. **API Failure**: Redeploy from Git
3. **Frontend Failure**: Redeploy from CDN
4. **Complete Outage**: Follow runbook (to be created)

---

## Future Enhancements

### Planned Improvements

1. **Microservices Architecture**
   - Separate services for claims, policies, notifications
   - Service mesh (Istio)
   - API Gateway

2. **Advanced Features**
   - Real-time notifications
   - Mobile applications (React Native)
   - Offline support
   - Advanced analytics

3. **Infrastructure**
   - Kubernetes deployment
   - Redis caching layer
   - Message queue (RabbitMQ/Kafka)
   - Elasticsearch for search

4. **Security**
   - Two-factor authentication
   - Biometric authentication
   - Advanced fraud detection
   - Security audit logging

---

## Conclusion

The Soteria Arete system architecture is designed for scalability, security, and maintainability. The modular design allows for easy updates and feature additions while maintaining system stability. The cloud-native approach ensures high availability and performance.

---

## Appendix

### Glossary

- **RLS**: Row Level Security
- **JWT**: JSON Web Token
- **CORS**: Cross-Origin Resource Sharing
- **CDN**: Content Delivery Network
- **API**: Application Programming Interface
- **SPA**: Single Page Application

### References

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Supabase Documentation](https://supabase.com/docs)
- [React Documentation](https://react.dev/)
- [Twilio API Documentation](https://www.twilio.com/docs)

---

**Document End**
