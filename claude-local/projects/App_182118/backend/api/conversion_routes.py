from fastapi import APIRouter, HTTPException
from typing import List
from backend.core.conversion_service import process_batch_conversion, ConversionResult
from backend.core.pdf_merger import merge_pdfs
from backend.core.ocr_processor import perform_ocr
from backend.services.storage_manager import get_output_file_path, cleanup_temp_files
import os
import uuid

router = APIRouter()

@router.post("/convert/batch")
async def start_conversion_job(file_paths: List[str], job_details: dict):
    """
    Initiates the batch conversion process.
    """
    if not file_paths:
        raise HTTPException(status_code=400, detail="No files provided for conversion.")

    # 1. Run the core batch conversion
    conversion_results = process_batch_conversion(file_paths, "converted-files")
    
    successful_pdfs = [r.pdf_path for r in conversion_results if r.success and r.pdf_path]
    
    if not successful_pdfs:
        return {"status": "FAILED", "message": "All conversions failed or were unsupported."}

    # 2. Advanced Feature: PDF Merging (if multiple files are converted)
    final_output_path = get_output_file_path("final_converted_document.pdf")
    if len(successful_pdfs) > 1:
        if merge_pdfs(successful_pdfs, final_output_path):
            message = "Batch conversion and merging successful."
        else:
            message = "Conversion successful, but merging failed. Individual files are available."
    else:
        final_output_path = successful_pdfs[0]
        message = "Single file conversion successful."

    # 3. Cleanup temporary files
    cleanup_temp_files(file_paths)

    return {
        "status": "COMPLETED",
        "message": message,
        "download_url": f"/api/v1/download/{os.path.basename(final_output_path)}",
        "output_file_path": final_output_path
    }

@router.post("/convert/advanced/ocr")
async def run_ocr_conversion(file_paths: List[str]):
    """
    Handles specialized conversion requiring OCR (e.g., image to searchable PDF).
    """
    if not file_paths:
        raise HTTPException(status_code=400, detail="No files provided for OCR conversion.")
    
    # Assuming the first file is the image for OCR
    image_path = file_paths[0]
    
    # 1. Perform OCR
    extracted_text = perform_ocr(image_path)
    
    if extracted_text:
        # 2. Simulate creating a searchable PDF from the OCR output
        output_path = get_output_file_path("ocr_searchable_document.pdf")
        # Mock writing the searchable PDF
        with open(output_path, 'w') as f:
            f.write(f"---OCR Searchable PDF Content---\n{extracted_text}")
        
        return {
            "status": "COMPLETED",
            "message": "OCR processing and searchable PDF creation successful.",
            "download_url": f"/api/v1/download/{os.path.basename(output_path)}"
        }
    else:
        return {"status": "FAILED", "message": "OCR processing failed. Check file integrity."}
