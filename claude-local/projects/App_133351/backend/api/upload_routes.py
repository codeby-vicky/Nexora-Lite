from fastapi import APIRouter, UploadFile, File, HTTPException
from typing import List
from backend.core.file_validator import validate_file_upload
from backend.services.storage_manager import get_temp_file_path
import shutil
import os

router = APIRouter()

@router.post("/upload/batch")
async def upload_files_batch(files: List[UploadFile] = File(...)):
    """
    Handles batch file uploads, validates them, and saves them temporarily.
    """
    validated_files = []
    temp_file_paths = []
    
    for file in files:
        # Read content into memory/temp file for validation
        contents = await file.read()
        
        # Create a temporary file to pass to the validator (simulating file object)
        temp_file_path = get_temp_file_path(file.filename)
        with open(temp_file_path, "wb") as f:
            f.write(contents)
        
        # Mocking the file object structure for validation
        class MockFile:
            def __init__(self, path, mimetype, size):
                self.filename = os.path.basename(path)
                self.mimetype = mimetype
                self.size = size
        
        mock_file = MockFile(temp_file_path, file.content_type, len(contents))
        
        validation_result = validate_file_upload(mock_file)
        
        if validation_result["is_valid"]:
            validated_files.append({
                "path": temp_file_path,
                "filename": file.filename,
                "format": validation_result["detected_format"]
            })
            temp_file_paths.append(temp_file_path)
        else:
            print(f"Validation failed for {file.filename}: {validation_result['reason']}")

    return {
        "message": "Files uploaded and validated successfully.",
        "files": validated_files
    }
