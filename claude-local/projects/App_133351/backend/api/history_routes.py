from fastapi import APIRouter
from typing import List
from backend.models.conversion_job import ConversionJob
import datetime

router = APIRouter()

@router.get("/history")
async def get_conversion_history(limit: int = 10):
    """
    Retrieves the conversion history dashboard data.
    """
    # Mocking database retrieval
    history_data: List[ConversionJob] = [
        ConversionJob(
            job_id="job_123",
            user_id="user_a",
            input_files=["doc1.docx", "img1.png"],
            input_formats=["DOCX", "PNG"],
            status="COMPLETED",
            created_at=datetime.datetime.utcnow() - datetime.timedelta(hours=2),
            started_at=datetime.datetime.utcnow() - datetime.timedelta(hours=2, minutes=10),
            completed_at=datetime.datetime.utcnow() - datetime.timedelta(hours=2),
            output_files=["final_doc.pdf"],
            progress=100
        ),
        ConversionJob(
            job_id="job_124",
            user_id="user_b",
            input_files=["report.xlsx"],
            input_formats=["XLSX"],
            status="FAILED",
            created_at=datetime.datetime.utcnow() - datetime.timedelta(minutes=30),
            started_at=datetime.datetime.utcnow() - datetime.timedelta(minutes=30),
            completed_at=None,
            error_message="Unsupported file type or processing error."
        )
    ]
    
    return {
        "total_conversions": 2,
        "recent_jobs": history_data[:limit]
    }
