from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.templating import Jinja2Templates
import os

# Initialize FastAPI app
app = FastAPI()

# Set up templates directory
templates = Jinja2Templates(directory="templates")

@app.get("/", include_in_schema=False)
async def home(request: dict):
    """Renders the home page."""
    return templates.TemplateResponse("index.html", {"request": request, "title": "Welcome Home"})

@app.get("/about", include_in_schema=False)
async def about(request: dict):
    """Renders the about page."""
    return templates.TemplateResponse("about.html", {"request": request, "title": "About Us"})

@app.get("/models", include_in_schema=False)
async def models(request: dict):
    """Renders the models page."""
    return templates.TemplateResponse("models.html", {"request": request, "title": "Our Models"})

if __name__ == "__main__":
    import uvicorn
    # Note: For production, use a proper ASGI server setup.
    # This block is for local testing/running.
    uvicorn.run(app, host="0.0.0.0", port=8000)
