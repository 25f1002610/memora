from typing import List
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.dependencies.auth import get_current_user
from app.models.user import User
from app.schemas.resource import ResourceCreate, ResourceResponse, ChatRequest, ChatResponse
from app.services.resource_service import ResourceService
from app.repositories.resource_repository import ResourceRepository

router = APIRouter()

def get_resource_service(db: AsyncSession = Depends(get_db)) -> ResourceService:
    repo = ResourceRepository(db)
    return ResourceService(repo)

@router.get("/", response_model=List[ResourceResponse])
async def list_resources(
    current_user: User = Depends(get_current_user),
    resource_service: ResourceService = Depends(get_resource_service)
):
    """Get all resources for the authenticated user."""
    return await resource_service.get_user_resources(current_user.id)

@router.get("/search", response_model=List[ResourceResponse])
async def search_resources(
    query: str,
    current_user: User = Depends(get_current_user),
    resource_service: ResourceService = Depends(get_resource_service)
):
    """Semantically search resources."""
    return await resource_service.semantic_search(query, current_user.id)

@router.get("/{resource_id}", response_model=ResourceResponse)
async def get_resource(
    resource_id: int,
    current_user: User = Depends(get_current_user),
    resource_service: ResourceService = Depends(get_resource_service)
):
    """Get a specific resource by ID."""
    resource = await resource_service.get_resource(resource_id, current_user.id)
    if not resource:
        raise HTTPException(status_code=404, detail="Resource not found")
    return resource

@router.post("/", response_model=ResourceResponse)
async def create_resource(
    resource_in: ResourceCreate,
    current_user: User = Depends(get_current_user),
    resource_service: ResourceService = Depends(get_resource_service)
):
    """Create a new resource and trigger background processing."""
    return await resource_service.create_resource(resource_in, current_user.id)

@router.post("/{resource_id}/chat", response_model=ChatResponse)
async def chat_with_resource(
    resource_id: int,
    chat_req: ChatRequest,
    current_user: User = Depends(get_current_user),
    resource_service: ResourceService = Depends(get_resource_service)
):
    """Chat with a specific resource."""
    reply = await resource_service.chat_with_resource(resource_id, current_user.id, chat_req.message)
    return ChatResponse(reply=reply)
