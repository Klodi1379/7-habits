# 7Habits+ - Personal Development App

## 📖 Overview
A comprehensive personal development application based on Stephen R. Covey's "7 Habits of Highly Effective People". This app helps users implement and track their progress in developing these transformative habits.

## 🏗️ Architecture

### Backend (Django)
- **Framework**: Django + Django REST Framework
- **Database**: SQLite (Development), PostgreSQL (Production)
- **Authentication**: JWT (JSON Web Tokens)
- **API**: RESTful API architecture

### Frontend (Flutter)
- **Framework**: Flutter (Cross-platform iOS/Android)
- **State Management**: GetX or Flutter Bloc
- **HTTP Client**: HTTP package for API communication

## 🎯 Core Features

### ✅ Phase 1 (Weeks 1-2): Authentication & Foundation
- User registration and login
- JWT-based authentication
- User profile management
- Basic app structure

### ✅ Phase 2 (Weeks 3-4): Habits & Journaling
- Display 7 habits with descriptions
- Daily reflection journal
- User progress tracking
- Streak counter

### ✅ Phase 3 (Weeks 5-6): Gamification
- Daily challenges for each habit
- Points and badge system
- Progress visualization
- Level progression

### ✅ Phase 4 (Week 7): AI Coach (Optional)
- OpenAI integration for personalized advice
- Context-aware habit coaching
- Interactive Q&A system

### ✅ Phase 8 (Week 8): Deployment & Testing
- Production deployment
- App store preparation
- User testing and feedback

## 📁 Project Structure

```
7HABITS/
├── backend/           # Django backend
│   ├── core/         # Main Django project
│   ├── apps/         # Django applications
│   │   ├── users/    # User management
│   │   ├── habits/   # Habits management
│   │   ├── journal/  # Daily reflections
│   │   └── ai/       # AI coach (optional)
│   ├── requirements.txt
│   └── manage.py
│
├── frontend/         # Flutter application
│   ├── lib/
│   │   ├── screens/  # UI screens
│   │   ├── widgets/  # Reusable widgets
│   │   ├── services/ # API services
│   │   ├── models/   # Data models
│   │   └── utils/    # Utilities
│   ├── pubspec.yaml
│   └── assets/
│
├── docs/            # Documentation
├── design/          # UI/UX designs
└── README.md        # This file
```

## 🛠️ Development Setup

### Prerequisites
- Python 3.9+
- Django 4.2+
- Flutter 3.0+
- Git

### Backend Setup
1. Navigate to backend directory
2. Create virtual environment
3. Install dependencies
4. Run migrations
5. Create superuser
6. Start development server

### Frontend Setup
1. Navigate to frontend directory
2. Install Flutter dependencies
3. Run the app on emulator/device

## 🚀 Getting Started

Follow the detailed setup instructions in each module:
- [Backend Setup](./backend/README.md)
- [Frontend Setup](./frontend/README.md)

## 📊 The 7 Habits

1. **Be Proactive** - Take responsibility for your life
2. **Begin with the End in Mind** - Define your mission and goals
3. **Put First Things First** - Prioritize and execute your top tasks
4. **Think Win-Win** - Create mutually beneficial agreements
5. **Seek First to Understand, Then to Be Understood** - Listen before you speak
6. **Synergize** - Combine strengths through teamwork
7. **Sharpen the Saw** - Renew yourself regularly

## 🔧 Technology Stack

- **Backend**: Django, DRF, SQLite/PostgreSQL, JWT
- **Frontend**: Flutter, Dart, HTTP client
- **AI**: OpenAI API (optional)
- **Deployment**: Render (backend), Google Play/App Store (frontend)

## 📈 Roadmap

- [ ] Week 1-2: Authentication system
- [ ] Week 3-4: Core habits and journaling
- [ ] Week 5-6: Gamification features
- [ ] Week 7: AI coach integration
- [ ] Week 8: Deployment and testing

## 🤝 Contributing

This is a personal development project. Feel free to fork and adapt for your own use.

## 📄 License

This project is licensed under the MIT License.
