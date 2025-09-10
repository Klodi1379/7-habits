#!/usr/bin/env python
"""
Test the 7Habits+ API endpoints
"""
import requests
import json

BASE_URL = "http://127.0.0.1:8000"

def get_auth_token(username="admin", password="admin123"):
    """Get authentication token"""
    url = f"{BASE_URL}/api/token/"
    data = {
        "username": username,
        "password": password
    }
    
    response = requests.post(url, json=data)
    
    if response.status_code == 200:
        token_data = response.json()
        print(f"Auth successful! Token received.")
        return token_data['access']
    else:
        print(f"Auth failed: {response.status_code} - {response.text}")
        return None

def test_habits_endpoint(token):
    """Test the habits API endpoint"""
    url = f"{BASE_URL}/api/habits/"
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    response = requests.get(url, headers=headers)
    
    if response.status_code == 200:
        habits = response.json()
        print(f"\nHabits API successful! Found {len(habits)} habits:")
        for habit in habits:
            print(f"  {habit['order']}. {habit['name']}")
        return habits
    else:
        print(f"Habits API failed: {response.status_code} - {response.text}")
        return None

def main():
    print("Testing 7Habits+ API...\n")
    
    # Get auth token
    token = get_auth_token()
    if not token:
        print("Cannot proceed without authentication token")
        return
    
    # Test habits endpoint
    habits = test_habits_endpoint(token)
    
    if habits:
        print(f"\nAPI Test Summary:")
        print(f"- Authentication: SUCCESS")
        print(f"- Habits endpoint: SUCCESS")
        print(f"- Total habits available: {len(habits)}")
        print(f"\nBackend is ready for Flutter app!")
    else:
        print(f"\nAPI Test failed - check backend setup")

if __name__ == "__main__":
    main()
