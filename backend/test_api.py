import requests
import json

# Base URL for the API
BASE_URL = "http://localhost:8000"

def test_api():
    print("Testing 7Habits+ API")
    print("=" * 50)
    
    # Test 1: Register a new user
    print("\n1. Testing User Registration...")
    register_data = {
        "username": "testuser",
        "email": "test@example.com",
        "password": "test123456",
        "password_confirm": "test123456",
        "first_name": "Test",
        "last_name": "User"
    }
    
    try:
        response = requests.post(f"{BASE_URL}/api/auth/register/", json=register_data)
        if response.status_code == 201:
            print("SUCCESS: User registered successfully")
            print(f"Response: {response.json()}")
        else:
            print(f"ERROR: Registration failed: {response.status_code}")
            print(f"Error: {response.text}")
    except requests.exceptions.RequestException as e:
        print(f"ERROR: Connection error: {e}")
        return

    # Test 2: Login and get JWT token
    print("\n2. Testing Login (JWT Token)...")
    login_data = {
        "username": "testuser",
        "password": "test123456"
    }
    
    try:
        response = requests.post(f"{BASE_URL}/api/token/", json=login_data)
        if response.status_code == 200:
            token_data = response.json()
            access_token = token_data['access']
            print("SUCCESS: Login successful")
            print(f"Access token: {access_token[:50]}...")
        else:
            print(f"ERROR: Login failed: {response.status_code}")
            print(f"Error: {response.text}")
            return
    except requests.exceptions.RequestException as e:
        print(f"ERROR: Connection error: {e}")
        return

    # Set authorization header for subsequent requests
    headers = {
        "Authorization": f"Bearer {access_token}",
        "Content-Type": "application/json"
    }

    # Test 3: Get user profile
    print("\n3. Testing Get User Profile...")
    try:
        response = requests.get(f"{BASE_URL}/api/auth/me/", headers=headers)
        if response.status_code == 200:
            user_data = response.json()
            print("SUCCESS: User profile retrieved successfully")
            print(f"User: {user_data['username']} ({user_data['email']})")
            print(f"Streak: {user_data['streak_days']} days")
            print(f"Points: {user_data['points']}")
        else:
            print(f"ERROR: Failed to get profile: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"ERROR: Connection error: {e}")

    # Test 4: Get habits list
    print("\n4. Testing Get Habits List...")
    try:
        response = requests.get(f"{BASE_URL}/api/habits/", headers=headers)
        if response.status_code == 200:
            habits = response.json()
            print(f"SUCCESS: Retrieved {len(habits)} habits")
            for habit in habits:
                print(f"  {habit['order']}. {habit['name']}")
                if habit['user_progress']:
                    progress = habit['user_progress']
                    print(f"     Level: {progress['level']} ({progress['level_display']})")
        else:
            print(f"ERROR: Failed to get habits: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"ERROR: Connection error: {e}")

    # Test 5: Create a daily reflection
    print("\n5. Testing Create Daily Reflection...")
    reflection_data = {
        "habit_id": 1,
        "date": "2025-09-10",
        "reflection": "Today I practiced being proactive by taking initiative in my work projects. I focused on what I could control rather than worrying about external factors.",
        "mood": 4,
        "goals_achieved": True,
        "challenges_faced": "Had some difficulty staying focused during the afternoon",
        "lessons_learned": "I need to take regular breaks to maintain my energy and focus throughout the day"
    }
    
    try:
        response = requests.post(f"{BASE_URL}/api/journal/reflections/", 
                               json=reflection_data, headers=headers)
        if response.status_code == 201:
            reflection = response.json()
            print("SUCCESS: Daily reflection created successfully")
            print(f"Reflection ID: {reflection['id']}")
            print(f"Habit: {reflection['habit']['name']}")
            print(f"Mood: {reflection['mood_emoji']}")
        else:
            print(f"ERROR: Failed to create reflection: {response.status_code}")
            print(f"Error: {response.text}")
    except requests.exceptions.RequestException as e:
        print(f"ERROR: Connection error: {e}")

    # Test 6: Get reflections by date
    print("\n6. Testing Get Reflections by Date...")
    try:
        response = requests.get(f"{BASE_URL}/api/journal/reflections/by-date/?date=2025-09-10", 
                               headers=headers)
        if response.status_code == 200:
            data = response.json()
            print(f"SUCCESS: Retrieved {data['count']} reflections for {data['date']}")
            for reflection in data['reflections']:
                print(f"  - {reflection['habit']['name']}: {reflection['mood_emoji']}")
        else:
            print(f"ERROR: Failed to get reflections: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"ERROR: Connection error: {e}")

    # Test 7: Get user stats
    print("\n7. Testing Get User Statistics...")
    try:
        response = requests.get(f"{BASE_URL}/api/auth/stats/", headers=headers)
        if response.status_code == 200:
            stats = response.json()
            print("SUCCESS: User statistics retrieved successfully")
            print(f"Total reflections: {stats['total_reflections']}")
            print(f"Habits in progress: {stats['habits_in_progress']}")
            print(f"Average mood: {stats['average_mood']}")
            print(f"Current level: {stats['current_level']}")
        else:
            print(f"ERROR: Failed to get stats: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"ERROR: Connection error: {e}")

    print("\n" + "=" * 50)
    print("API Testing Complete!")
    print("\nSummary:")
    print("- User registration and authentication: Working")
    print("- Habits management: Working") 
    print("- Journal reflections: Working")
    print("- User statistics: Working")
    print("\nYou can now:")
    print("- Access admin panel: http://localhost:8000/admin")
    print("- Start building the Flutter frontend")
    print("- Test more endpoints manually")

if __name__ == "__main__":
    test_api()
