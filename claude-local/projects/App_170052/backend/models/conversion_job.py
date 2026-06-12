from pydantic import BaseModel
from datetime import datetime
from typing import List, Optional

class ConversionJob(BaseModel):
    job_id: str
    user_id: Optional[str] = None
    input_files: List[str]
    input_formats: List[str]
    status: str = "PENDING"  # PENDING, PROCESSING, COMPLETED, FAILED
    created_at: datetime = datetime.utcnow()
    started_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None
    output_files: List[str] = []
    error_message: Optional[str] = None
    progress: int = 0
