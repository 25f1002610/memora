from pydantic import BaseModel, Field
from datetime import datetime
from typing import Optional, List
from app.schemas.resource import ResourceResponse

class ReviewSubmit(BaseModel):
    resource_id: int
    score: int = Field(..., ge=0, le=5, description="Response quality rating from 0 to 5")

class ReviewQueueResponse(BaseModel):
    id: int
    user_id: int
    resource_id: int
    ease_factor: float
    interval_days: int
    repetitions: int
    next_review_due: datetime
    last_reviewed_at: Optional[datetime] = None
    created_at: datetime
    resource: ResourceResponse

    class Config:
        from_attributes = True

class FlashcardResponse(BaseModel):
    resource_id: int
    questions: List[str]
