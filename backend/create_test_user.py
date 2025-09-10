#!/usr/bin/env python
"""
Create test user for Flutter app testing
"""
import os
import sys
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'core.settings')
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
django.setup()

from django.contrib.auth import get_user_model
from journal.models import DailyReflection
from habits.models import Habit, UserHabitProgress

User = get_user_model()

def create_test_user():
    """Create a test user for Flutter app"""
    username = 'testuser'
    email = 'test@example.com'
    password = 'test123'
    
    user, created = User.objects.get_or_create(
        username=username,
        defaults={
            'email': email,
            'first_name': 'Test',
            'last_name': 'User'
        }
    )
    
    if created:
        user.set_password(password)
        user.save()
        print(f"Test user created: {username} / {password}")
    else:
        print(f"Test user already exists: {username}")
    
    # Create habit progress for test user
    habits = Habit.objects.all()
    for habit in habits:
        progress, created = UserHabitProgress.objects.get_or_create(
            user=user,
            habit=habit,
            defaults={
                'level': 1,
                'total_reflections': 0
            }
        )
        if created:
            print(f"Created progress for habit: {habit.name}")
    
    return user

if __name__ == '__main__':
    print("Creating test user for Flutter app...\n")
    user = create_test_user()
    print(f"\nTest user ready!")
    print(f"- Username: testuser")
    print(f"- Password: test123")
    print(f"- Use these credentials in Flutter app")
