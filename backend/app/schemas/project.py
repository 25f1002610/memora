from pydantic import BaseModel
from datetime import datetime
from typing import Optional, List
from app.schemas.resource import ResourceResponse

class ProjectBase(BaseModel):
    title: str
    description: Optional[str] = None
    status: str = "active"
    progress: float = 0.0

class ProjectCreate(ProjectBase):
    pass

class ProjectResponse(ProjectBase):
    id: int
    owner_id: int
    created_at: datetime

    class Config:
        from_attributes = True

class ProjectWithResources(ProjectResponse):
    resources: List[ResourceResponse] = []
