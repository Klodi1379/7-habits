#!/usr/bin/env python
"""
Script to set up initial data for 7Habits+ application
"""
import os
import sys
import django

# Setup Django environment
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'core.settings')
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
django.setup()

from django.contrib.auth import get_user_model
from habits.models import Habit

User = get_user_model()

def create_superuser():
    """Create superuser if doesn't exist"""
    username = 'admin'
    email = 'admin@example.com'
    password = 'admin123'
    
    if not User.objects.filter(username=username).exists():
        User.objects.create_superuser(username=username, email=email, password=password)
        print(f"Superuser created: {username} / {password}")
    else:
        print(f"Superuser already exists: {username}")

def create_habits():
    """Create 7 habits if they don't exist"""
    habits_data = [
        {
            "order": 1,
            "name": "Be Proactive",
            "description": "Take responsibility for your life and focus on what you can control.",
            "icon": "person",
            "color": "#FF6B6B",
            "quote": "I am not a product of my circumstances. I am a product of my decisions."
        },
        {
            "order": 2,
            "name": "Begin with the End in Mind",
            "description": "Define your mission and goals in life.",
            "icon": "target",
            "color": "#4ECDC4",
            "quote": "All things are created twice; first mentally, then physically."
        },
        {
            "order": 3,
            "name": "Put First Things First",
            "description": "Prioritize and execute your most important tasks.",
            "icon": "calendar",
            "color": "#45B7D1",
            "quote": "The key is not to prioritize what's on your schedule, but to schedule your priorities."
        },
        {
            "order": 4,
            "name": "Think Win-Win",
            "description": "Seek mutually beneficial solutions in all relationships.",
            "icon": "handshake",
            "color": "#96CEB4",
            "quote": "Win-Win is a frame of mind that constantly seeks mutual benefit."
        },
        {
            "order": 5,
            "name": "Seek First to Understand, Then to Be Understood",
            "description": "Practice empathetic listening before attempting to be understood.",
            "icon": "ear",
            "color": "#FFEAA7",
            "quote": "Most people do not listen with the intent to understand; they listen with the intent to reply."
        },
        {
            "order": 6,
            "name": "Synergize",
            "description": "Combine individual strengths through teamwork and cooperation.",
            "icon": "users",
            "color": "#DDA0DD",
            "quote": "Synergy is better than my way or your way. It's our way."
        },
        {
            "order": 7,
            "name": "Sharpen the Saw",
            "description": "Renew yourself regularly in four areas: physical, mental, emotional, and spiritual.",
            "icon": "refresh",
            "color": "#FFB6C1",
            "quote": "Sometimes the most productive thing you can do is relax."
        }
    ]
    
    created_count = 0
    for habit_data in habits_data:
        habit, created = Habit.objects.get_or_create(
            order=habit_data['order'],
            defaults=habit_data
        )
        if created:
            created_count += 1
            print(f"Created habit {habit_data['order']}: {habit_data['name']}")
        else:
            print(f"Habit {habit_data['order']} already exists: {habit_data['name']}")
    
    print(f"\nSummary: {created_count} new habits created, {len(habits_data)} total habits available")

if __name__ == '__main__':
    print("Setting up 7Habits+ initial data...\n")
    
    try:
        create_superuser()
        print()
        create_habits()
        print("\nSetup completed successfully!")
        print("You can now:")
        print("   - Login to admin at: http://127.0.0.1:8000/admin/")
        print("   - Username: admin")
        print("   - Password: admin123")
        
    except Exception as e:
        print(f"Error during setup: {e}")
        sys.exit(1)
