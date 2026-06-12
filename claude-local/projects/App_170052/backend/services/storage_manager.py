import os
from typing import List

# Define required directories
DIRECTORIES = [
    "uploads",
    "converted-files",
    "temp",
    "history-logs"
]

def setup_directories():
    """Ensures all necessary directories exist."""
    for directory in DIRECTORIES:
        os.makedirs(directory, exist_ok=True)
        print(f"Directory ensured: {directory}")

def get_temp_file_path(filename: str) -> str:
    """Generates a unique temporary file path."""
    import uuid
    return os.path.join("temp", f"{uuid.uuid4()}_{filename}")

def get_output_file_path(filename: str) -> str:
    """Generates a path for the final converted file."""
    return os.path.join("converted-files", filename)

def cleanup_temp_files(file_paths: List[str]):
    """Removes temporary files to prevent disk overflow."""
    for path in file_paths:
        if os.path.exists(path):
            os.remove(path)
            print(f"Cleaned up temporary file: {path}")
