import requests
import json

# Test creating a daily reflection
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

# Test creating daily reflection
print("\nTesting Daily Reflection Creation...")
reflection_data = {
    "habit_id": 1,
    "date": "2025-09-10",
    "reflection": "Today I practiced being proactive by taking initiative in my work projects.",
    "mood": 4,
    "goals_achieved": True,
    "challenges_faced": "Had some difficulty staying focused",
    "lessons_learned": "Need to take regular breaks"
}

response = requests.post(f"{BASE_URL}/api/journal/reflections/", 
                       json=reflection_data, headers=headers)

print(f"Response status: {response.status_code}")
if response.status_code == 201:
    print("SUCCESS: Daily reflection created!")
    data = response.json()
    print(f"Reflection ID: {data['id']}")
    print(f"Habit: {data['habit']['name']}")
    print(f"Mood: {data['mood']}")
else:
    print("ERROR: Failed to create reflection")
    print(f"Status: {response.status_code}")
    try:
        print(f"Response: {response.json()}")
    except:
        print("Could not parse response as JSON")
