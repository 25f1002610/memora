from pydantic import BaseModel
from datetime import datetime
from typing import Optional, List
from app.schemas.resource import ResourceResponse

class CollectionBase(BaseModel):
    title: str
    description: Optional[str] = None
    is_smart: bool = False

class CollectionCreate(CollectionBase):
    pass

class CollectionResponse(CollectionBase):
    id: int
    owner_id: int
    created_at: datetime

    class Config:
        from_attributes = True

class CollectionWithResources(CollectionResponse):
    resources: List[ResourceResponse] = []
