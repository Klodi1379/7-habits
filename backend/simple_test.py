import requests

# Simple test to check what's being returned
BASE_URL = "http://localhost:8000"

# Login
login_data = {"username": "testuser", "password": "test123456"}
response = requests.post(f"{BASE_URL}/api/token/", json=login_data)
access_token = response.json()['access']

headers = {"Authorization": f"Bearer {access_token}", "Content-Type": "application/json"}

# Test reflection creation
reflection_data = {
    "habit_id": 1,
    "date": "2025-09-10",
    "reflection": "Simple test reflection",
    "mood": 5
}

response = requests.post(f"{BASE_URL}/api/journal/reflections/", 
                       json=reflection_data, headers=headers)

print(f"Status: {response.status_code}")
if response.status_code == 201:
    print("SUCCESS: Reflection created!")
    data = response.json()
    print(f"Response keys: {list(data.keys())}")
    print(f"Response data: {data}")
else:
    print("Error creating reflection")
