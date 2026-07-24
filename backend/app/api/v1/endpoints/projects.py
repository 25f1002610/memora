from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List

from app.core.database import get_db
from app.schemas.project import ProjectCreate, ProjectResponse
from app.models.user import User
from app.dependencies.auth import get_current_user
from app.repositories.project_repository import ProjectRepository
from app.services.project_service import ProjectService

router = APIRouter()

def get_project_service(db: AsyncSession = Depends(get_db)) -> ProjectService:
    repo = ProjectRepository(db)
    return ProjectService(repo)

@router.get("/", response_model=List[ProjectResponse])
async def list_projects(
    current_user: User = Depends(get_current_user),
    project_service: ProjectService = Depends(get_project_service)
):
    """Get all projects for the authenticated user."""
    return await project_service.get_user_projects(current_user.id)

@router.post("/", response_model=ProjectResponse)
async def create_project(
    project_in: ProjectCreate,
    current_user: User = Depends(get_current_user),
    project_service: ProjectService = Depends(get_project_service)
):
    """Create a new project."""
    return await project_service.create_project(project_in, current_user.id)
