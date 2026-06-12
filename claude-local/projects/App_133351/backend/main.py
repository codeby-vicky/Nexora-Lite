from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from api.upload_routes import router as upload_router
from api.conversion_routes import router as conversion_router
from api.history_routes import router as history_router
from services.storage_manager import setup_directories

# Initialize FastAPI application
app = FastAPI(
    title="Intelligent Document Converter API",
    description="Enterprise-grade API for high-quality document conversion to PDF.",
    version="1.0.0"
)

# Configure CORS for frontend communication
origins = [
    "http://localhost:8000",  # Assuming frontend runs on this port
    "http://localhost:3000",  # Common React/SPA port
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Setup necessary directories
setup_directories()

# Include API routers
app.include_router(upload_router, prefix="/api/v1/upload")
app.include_router(conversion_router, prefix="/api/v1/convert")
app.include_router(history_router, prefix="/api/v1/history")

# Serve static files (e.g., if we put some static assets here)
app.mount("/static", StaticFiles(directory="frontend/static"), name="static")

@app.get("/")
async def root():
    return {"message": "Welcome to the Intelligent Document Converter API. Use /api/v1/..."}

if __name__ == "__main__":
    import uvicorn
    # Running on port 8000 for the backend API
    uvicorn.run(app, host="0.0.0.0", port=8000)
