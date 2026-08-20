from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List

from app.core.database import get_db
from app.schemas.collection import CollectionResponse, CollectionWithResources
from app.models.user import User
from app.dependencies.auth import get_current_user
from app.repositories.collection_repository import CollectionRepository
from app.repositories.resource_repository import ResourceRepository
from app.services.collection_service import CollectionService

router = APIRouter()

def get_collection_service(db: AsyncSession = Depends(get_db)) -> CollectionService:
    repo = CollectionRepository(db)
    resource_repo = ResourceRepository(db)
    return CollectionService(repo, resource_repo)

@router.get("/", response_model=List[CollectionWithResources])
async def list_collections(
    current_user: User = Depends(get_current_user),
    collection_service: CollectionService = Depends(get_collection_service)
):
    """Get all collections (including smart ones) for the authenticated user."""
    return await collection_service.get_user_collections(current_user.id)

@router.post("/smart", response_model=List[CollectionWithResources])
async def generate_smart_collections(
    current_user: User = Depends(get_current_user),
    collection_service: CollectionService = Depends(get_collection_service)
):
    """Generate smart collections based on vector embeddings."""
    return await collection_service.generate_smart_collections(current_user.id)
