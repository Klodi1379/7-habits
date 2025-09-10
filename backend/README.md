# 7Habits+ Backend API

## 🚀 Quick Start

### Prerequisites
- Python 3.9+
- pip (Python package manager)

### Installation

1. **Create and activate virtual environment:**
```bash
cd backend
python -m venv venv

# On Windows
.\venv\Scripts\Activate.ps1

# On macOS/Linux
source venv/bin/activate
```

2. **Install dependencies:**
```bash
pip install -r requirements.txt
```

3. **Run migrations:**
```bash
python manage.py makemigrations
python manage.py migrate
```

4. **Populate database with habits:**
```bash
python manage.py populate_habits
```

5. **Create superuser:**
```bash
python manage.py create_superuser
```

6. **Start development server:**
```bash
python manage.py runserver
```

The API will be available at: `http://localhost:8000`
Admin panel: `http://localhost:8000/admin`

## 📚 API Documentation

### Authentication Endpoints

#### Register User
```http
POST /api/auth/register/
Content-Type: application/json

{
    "username": "johndoe",
    "email": "john@example.com",
    "password": "secure123",
    "password_confirm": "secure123",
    "first_name": "John",
    "last_name": "Doe"
}
```

#### Login (Get JWT Token)
```http
POST /api/token/
Content-Type: application/json

{
    "username": "johndoe",
    "password": "secure123"
}

Response:
{
    "access": "eyJ0eXAiOiJKV1QiLCJhbGci...",
    "refresh": "eyJ0eXAiOiJKV1QiLCJhbGci..."
}
```

#### Get User Profile
```http
GET /api/auth/me/
Authorization: Bearer <access_token>
```

### Habits Endpoints

#### List All Habits with User Progress
```http
GET /api/habits/
Authorization: Bearer <access_token>
```

#### Get Specific Habit
```http
GET /api/habits/1/
Authorization: Bearer <access_token>
```

#### Get User's Habit Progress
```http
GET /api/habits/progress/
Authorization: Bearer <access_token>
```

### Journal Endpoints

#### Create Daily Reflection
```http
POST /api/journal/reflections/
Authorization: Bearer <access_token>
Content-Type: application/json

{
    "habit_id": 1,
    "date": "2025-09-10",
    "reflection": "Today I focused on being proactive...",
    "mood": 4,
    "goals_achieved": true,
    "challenges_faced": "Had difficulty staying focused",
    "lessons_learned": "Need to eliminate distractions"
}
```

#### Get Reflections by Date
```http
GET /api/journal/reflections/by-date/?date=2025-09-10
Authorization: Bearer <access_token>
```

#### Get Reflections for Specific Habit
```http
GET /api/journal/reflections/by-habit/1/
Authorization: Bearer <access_token>
```

## 🏗️ Project Structure

```
backend/
├── core/                    # Django project settings
│   ├── settings.py         # Main configuration
│   ├── urls.py            # URL routing
│   └── wsgi.py            # WSGI config
├── users/                  # User management app
│   ├── models.py          # CustomUser model
│   ├── views.py           # Authentication views
│   ├── serializers.py     # User serializers
│   └── admin.py           # Admin configuration
├── habits/                 # Habits management app
│   ├── models.py          # Habit, UserHabitProgress models
│   ├── views.py           # Habit views
│   ├── serializers.py     # Habit serializers
│   └── management/        # Management commands
│       └── commands/
│           ├── populate_habits.py
│           └── create_superuser.py
├── journal/               # Journaling app
│   ├── models.py         # DailyReflection, WeeklyReview models
│   ├── views.py          # Journal views
│   └── serializers.py    # Journal serializers
├── media/                # User uploaded files
├── db.sqlite3           # SQLite database
├── manage.py            # Django management script
└── requirements.txt     # Python dependencies
```

## 🔧 Configuration

### Environment Variables (Optional)
Create a `.env` file in the backend directory:

```env
SECRET_KEY=your-secret-key-here
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1
```

### Database
- **Development**: SQLite (default)
- **Production**: PostgreSQL (recommended)

## 🧪 Testing the API

### Using curl:

1. **Register a user:**
```bash
curl -X POST http://localhost:8000/api/auth/register/ \
-H "Content-Type: application/json" \
-d '{"username":"testuser","email":"test@example.com","password":"test123","password_confirm":"test123"}'
```

2. **Get JWT token:**
```bash
curl -X POST http://localhost:8000/api/token/ \
-H "Content-Type: application/json" \
-d '{"username":"testuser","password":"test123"}'
```

3. **Get habits (replace TOKEN with actual token):**
```bash
curl -X GET http://localhost:8000/api/habits/ \
-H "Authorization: Bearer TOKEN"
```

### Admin Panel
- URL: `http://localhost:8000/admin`
- Username: `admin`
- Password: `admin123`

## 📊 Database Models

### CustomUser
- Extends Django's AbstractUser
- Additional fields: bio, avatar, streak_days, points, badges

### Habit
- The 7 habits with descriptions, tips, and visual design
- Fields: name, description, order, icon, color, quote, tips

### UserHabitProgress
- Tracks user's progress for each habit
- Fields: user, habit, level (1-5), total_reflections

### DailyReflection
- Daily journal entries for specific habits
- Fields: user, habit, date, reflection, mood, goals_achieved

### WeeklyReview
- Weekly reviews and goal setting
- Fields: user, week_start_date, overall_reflection, achievements

## 🚀 Deployment

For production deployment:

1. **Set environment variables**
2. **Use PostgreSQL database**
3. **Configure static files**
4. **Set DEBUG=False**
5. **Use proper CORS settings**
6. **Deploy to Render, Railway, or similar platform**

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## 📝 License

This project is licensed under the MIT License.
