import requests

def test_api():
    response = requests.get("http://127.0.0.1:5000/time")
    assert response.status_code == 200
    assert "current_time" in response.json()