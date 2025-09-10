# 7Habits+ - Complete Flutter & Django Application

A comprehensive personal development application based on Stephen R. Covey's "The 7 Habits of Highly Effective People".

## 🚀 Project Overview

**7Habits+** helps users implement and track their progress in developing the transformative habits from Stephen Covey's groundbreaking book. The app includes daily reflection journaling, progress tracking, gamification, and motivational features.

## 🏗️ Architecture

### Backend
- **Framework**: Django 5.2.6 + Django REST Framework
- **Database**: SQLite (Development) / PostgreSQL (Production)
- **Authentication**: JWT (JSON Web Tokens)
- **API**: RESTful API with CORS support

### Frontend
- **Framework**: Flutter 3.0+ (Cross-platform iOS/Android)
- **State Management**: GetX
- **HTTP Client**: HTTP package
- **UI**: Material Design with custom theming

## 📋 Features

### ✅ Authentication & User Management
- User registration and login
- JWT-based authentication
- User profile management
- Password reset functionality

### ✅ The 7 Habits System
- Complete implementation of all 7 habits:
  1. **Be Proactive** - Take responsibility for your life
  2. **Begin with the End in Mind** - Define your mission and goals
  3. **Put First Things First** - Prioritize and execute
  4. **Think Win-Win** - Create mutually beneficial agreements
  5. **Seek First to Understand, Then to Be Understood** - Listen before speaking
  6. **Synergize** - Combine strengths through teamwork
  7. **Sharpen the Saw** - Renew yourself regularly

### ✅ Daily Reflection Journal
- Create daily reflections for each habit
- Mood tracking (1-5 scale with emojis)
- Goals achievement tracking
- Challenges and lessons learned
- View reflections by date or habit

### ✅ Progress Tracking & Gamification
- User level progression (1-5 for each habit)
- Streak counter for consecutive days
- Points and badges system
- Progress visualization with charts

### ✅ Dashboard & Analytics
- Personal dashboard with key metrics
- Habit recommendation engine
- Motivational messages
- Weekly and monthly progress summaries

## 📁 Project Structure

```
7HABITS/
├── backend/                    # Django Backend
│   ├── core/                  # Django project settings
│   ├── users/                 # User management app
│   ├── habits/                # Habits management app
│   ├── journal/               # Daily reflections app
│   ├── db.sqlite3            # SQLite database
│   ├── manage.py             # Django management script
│   └── requirements.txt      # Python dependencies
│
├── frontend/                  # Flutter Frontend
│   ├── lib/
│   │   ├── controllers/      # GetX controllers
│   │   ├── models/           # Data models
│   │   ├── screens/          # UI screens
│   │   ├── services/         # API services
│   │   ├── utils/            # Constants & helpers
│   │   ├── widgets/          # Reusable widgets
│   │   └── main.dart        # App entry point
│   ├── assets/              # Images and icons
│   └── pubspec.yaml        # Flutter dependencies
│
└── README.md               # This file
```

## 🛠️ Setup & Installation

### Prerequisites
- **Python 3.9+** with pip
- **Flutter 3.0+** with Dart SDK
- **Android Studio** (for Android development)
- **Xcode** (for iOS development - macOS only)
- **Git**

### Backend Setup (Django)

1. **Navigate to backend directory:**
```bash
cd backend
```

2. **Create and activate virtual environment:**
```bash
# Windows
python -m venv venv
.\venv\Scripts\Activate.ps1

# macOS/Linux
python3 -m venv venv
source venv/bin/activate
```

3. **Install dependencies:**
```bash
pip install -r requirements.txt
```

4. **Run database migrations:**
```bash
python manage.py makemigrations
python manage.py migrate
```

5. **Populate database with 7 habits:**
```bash
python manage.py populate_habits
```

6. **Create admin user:**
```bash
python manage.py create_superuser
```

7. **Start development server:**
```bash
python manage.py runserver
```

The backend API will be available at: `http://localhost:8000`
Admin panel: `http://localhost:8000/admin` (admin/admin123)

### Frontend Setup (Flutter)

1. **Navigate to frontend directory:**
```bash
cd frontend
```

2. **Install Flutter dependencies:**
```bash
flutter pub get
```

3. **Run the app:**
```bash
# For Android emulator
flutter run

# For iOS simulator (macOS only)
flutter run -d ios

# For Chrome (web debugging)
flutter run -d chrome
```

**Important**: Make sure the Django backend is running before starting the Flutter app.

## 📱 Testing the Application

### Backend API Testing
The backend includes a test script. With the server running:
```bash
cd backend
python test_reflection_final.py
```

### Flutter App Testing
1. Start an Android emulator or connect a physical device
2. Run `flutter devices` to see available devices
3. Run `flutter run` to launch the app

### Test User Credentials
- **Admin**: admin / admin123
- **Test User**: Create through the registration screen

## 🎯 API Endpoints

### Authentication
- `POST /api/token/` - Get JWT tokens
- `POST /api/token/refresh/` - Refresh access token
- `POST /api/auth/register/` - Register new user
- `GET /api/auth/me/` - Get current user profile
- `GET /api/auth/stats/` - Get user statistics

### Habits
- `GET /api/habits/` - List all habits with user progress
- `GET /api/habits/{id}/` - Get specific habit details
- `GET /api/habits/progress/` - Get user's habit progress
- `POST /api/habits/initialize/` - Initialize user habits

### Journal
- `POST /api/journal/reflections/` - Create daily reflection
- `GET /api/journal/reflections/` - List user reflections
- `GET /api/journal/reflections/by-date/` - Get reflections by date
- `GET /api/journal/reflections/by-habit/{id}/` - Get habit reflections

## 🎨 UI/UX Features

### Design System
- **Material Design** with custom theming
- **Consistent color scheme** for each habit
- **Responsive layouts** for different screen sizes
- **Smooth animations** and transitions

### User Experience
- **Intuitive navigation** with bottom tab bar
- **Smart habit recommendations** based on user progress
- **Motivational messaging** to encourage consistency
- **Visual progress tracking** with charts and indicators

## 🚀 Deployment

### Backend Deployment
**Recommended platforms:**
- **Render.com** (Free tier available)
- **Railway.app** (Easy Django deployment)
- **Heroku** (Popular choice)
- **DigitalOcean** (VPS option)

**For production:**
1. Set `DEBUG = False` in settings.py
2. Configure PostgreSQL database
3. Set up environment variables
4. Configure static files serving
5. Set proper CORS and ALLOWED_HOSTS

### Frontend Deployment
**Mobile Apps:**
- **Google Play Store** (Android)
- **Apple App Store** (iOS)

**Web Version:**
- **Firebase Hosting**
- **Netlify**
- **Vercel**

## 📊 The 7 Habits Explained

### Private Victory (Personal Mastery)
1. **Be Proactive** - Focus on your Circle of Influence
2. **Begin with the End in Mind** - Create a personal mission statement
3. **Put First Things First** - Time management and prioritization

### Public Victory (Relationship Mastery)
4. **Think Win-Win** - Mutual benefit in all relationships
5. **Seek First to Understand, Then to Be Understood** - Empathetic listening
6. **Synergize** - Creative cooperation and teamwork

### Renewal
7. **Sharpen the Saw** - Self-renewal in physical, mental, social, and spiritual dimensions

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Stephen R. Covey** for "The 7 Habits of Highly Effective People"
- **Django** and **Flutter** communities for excellent frameworks
- **Material Design** for UI/UX guidelines

## 📞 Support

For support, email [your-email] or create an issue in this repository.

---

**Made with ❤️ for personal development and effectiveness**
