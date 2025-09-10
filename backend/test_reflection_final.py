import requests
import json
from datetime import datetime, timedelta

# Test creating a daily reflection with dynamic date
BASE_URL = "http://localhost:8000"

# Login first
login_data = {
    "username": "testuser",
    "password": "test123456"
}

print("Getting JWT token...")
response = requests.post(f"{BASE_URL}/api/token/", json=login_data)
if response.status_code == 200:
    token_data = response.json()
    access_token = token_data['access']
    print("SUCCESS: Got access token")
else:
    print(f"ERROR: Login failed with status {response.status_code}")
    exit()

# Set authorization header
headers = {
    "Authorization": f"Bearer {access_token}",
    "Content-Type": "application/json"
}

# Use today's date + 1 day to avoid conflicts
tomorrow = (datetime.now() + timedelta(days=1)).strftime('%Y-%m-%d')

# Test creating daily reflection
print(f"\nTesting Daily Reflection Creation for {tomorrow}...")
reflection_data = {
    "habit_id": 2,  # Different habit
    "date": tomorrow,
    "reflection": "Tomorrow I will practice beginning with the end in mind by setting clear goals.",
    "mood": 4,
    "goals_achieved": True,
    "challenges_faced": "Need to visualize my goals better",
    "lessons_learned": "Vision board might help"
}

response = requests.post(f"{BASE_URL}/api/journal/reflections/", 
                       json=reflection_data, headers=headers)

print(f"Response status: {response.status_code}")
if response.status_code == 201:
    print("SUCCESS: Daily reflection created!")
    data = response.json()
    print(f"Response keys: {list(data.keys())}")
    print(f"Habit: {data.get('habit', {}).get('name', 'Unknown')}")
    print(f"Date: {data.get('date', 'Unknown')}")
    print(f"Mood: {data.get('mood', 'Unknown')}")
else:
    print("ERROR: Failed to create reflection")
    print(f"Status: {response.status_code}")
    try:
        error_data = response.json()
        print(f"Error details: {error_data}")
    except:
        print("Could not parse error response as JSON")

# Test getting reflections by date
print(f"\nTesting Get Reflections by Date ({tomorrow})...")
response = requests.get(f"{BASE_URL}/api/journal/reflections/by-date/?date={tomorrow}", 
                       headers=headers)
if response.status_code == 200:
    data = response.json()
    print(f"SUCCESS: Retrieved {data['count']} reflections for {data['date']}")
    for reflection in data['reflections']:
        print(f"  - Habit: {reflection['habit']['name']}")
        print(f"    Mood: {reflection['mood_emoji']}")
        print(f"    Reflection: {reflection['reflection'][:50]}...")
else:
    print(f"ERROR: Failed to get reflections - Status: {response.status_code}")
