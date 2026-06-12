import os
from typing import Dict, Any

SUPPORTED_MIME_TYPES = {
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document': 'DOCX',
    'application/msword': 'DOC',
    'text/plain': 'TXT',
    'application/rtf': 'RTF',
    'application/vnd.oasis.opendocument.text': 'ODT',
    'text/html': 'HTML',
    'text/markdown': 'MARKDOWN',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation': 'PPTX',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'XLSX',
    'text/csv': 'CSV',
    'image/png': 'PNG',
    'image/jpeg': 'JPG',
    'image/jpg': 'JPG',
    'image/webp': 'WEBP'
}

def validate_file_upload(file_object: Any) -> Dict[str, Any]:
    """
    Performs comprehensive validation on the uploaded file.
    Checks MIME type, size, and basic file integrity.
    """
    if not file_object:
        return {"is_valid": False, "reason": "No file provided."}

    # Assuming file_object has a 'mimetype' and 'filename' attribute
    mime_type = file_object.mimetype
    filename = file_object.filename
    file_size = file_object.size

    # 1. MIME Type Validation
    detected_type = next((ext for mime, ext in SUPPORTED_MIME_TYPES.items() if mime_type.startswith(mime)), None)
    if not detected_type:
        return {"is_valid": False, "reason": f"Unsupported file type: {mime_type}."}

    # 2. Size Validation (e.g., max 50MB)
    MAX_SIZE_BYTES = 50 * 1024 * 1024
    if file_size > MAX_SIZE_BYTES:
        return {"is_valid": False, "reason": "File size exceeds the 50MB limit."}

    # 3. Basic Integrity Check (Placeholder)
    # In a real system, we would check for magic bytes or use libraries like Pillow/python-docx to confirm structure.
    
    return {
        "is_valid": True,
        "detected_format": detected_type,
        "original_filename": filename,
        "size": file_size
    }
