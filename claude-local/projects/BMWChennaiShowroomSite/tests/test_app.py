import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_home_page():
    """Tests if the home page loads correctly."""
    response = client.get("/")
    assert response.status_code == 200
    assert "BMW India" in response.text
    assert "Chennai" in response.text

def test_about_page():
    """Tests if the about page loads correctly."""
    response = client.get("/about")
    assert response.status_code == 200
    assert "About Us" in response.text
    assert "Chennai" in response.text

def test_models_page():
    """Tests if the models page loads correctly."""
    response = client.get("/models")
    assert response.status_code == 200
    assert "Our Models" in response.text
    assert "BMW 3 Series" in response.text
