import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'core.settings')
django.setup()

from users.models import CustomUser
from habits.models import Habit, UserHabitProgress
from journal.models import DailyReflection

# Check if user exists
try:
    user = CustomUser.objects.get(username='testuser')
    print(f"User found: {user.username}")
except CustomUser.DoesNotExist:
    print("User not found")
    exit()

# Check habits
habits = Habit.objects.all()
print(f"Total habits: {habits.count()}")

# Check user habit progress
progress = UserHabitProgress.objects.filter(user=user)
print(f"User progress entries: {progress.count()}")

# Check if reflection already exists
from datetime import date
today = date(2025, 9, 10)
existing_reflections = DailyReflection.objects.filter(
    user=user, 
    date=today
)
print(f"Existing reflections for {today}: {existing_reflections.count()}")

# Try to create a reflection manually
try:
    habit1 = Habit.objects.get(order=1)
    reflection = DailyReflection.objects.create(
        user=user,
        habit=habit1,
        date=today,
        reflection="Manual test reflection",
        mood=3
    )
    print(f"SUCCESS: Created reflection with ID {reflection.id}")
except Exception as e:
    print(f"ERROR creating reflection: {e}")
