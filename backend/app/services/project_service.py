from typing import List
from app.schemas.project import ProjectCreate, ProjectResponse, ProjectWithResources
from app.repositories.project_repository import ProjectRepository
from app.repositories.resource_repository import ResourceRepository
from fastapi import HTTPException

class ProjectService:
    def __init__(self, project_repo: ProjectRepository, resource_repo: ResourceRepository = None):
        self.project_repo = project_repo
        self.resource_repo = resource_repo

    async def get_user_projects(self, user_id: int) -> List[ProjectResponse]:
        return await self.project_repo.get_all_by_owner(user_id)

    async def create_project(self, project_in: ProjectCreate, user_id: int) -> ProjectResponse:
        return await self.project_repo.create(project_in, user_id)

    async def get_project_with_resources(self, project_id: int, user_id: int) -> ProjectWithResources:
        project = await self.project_repo.get_by_id_with_resources(project_id, user_id)
        if not project:
            raise HTTPException(status_code=404, detail="Project not found")
        return project

    async def add_resource_to_project(self, project_id: int, resource_id: int, user_id: int) -> ProjectWithResources:
        project = await self.project_repo.get_by_id_with_resources(project_id, user_id)
        if not project:
            raise HTTPException(status_code=404, detail="Project not found")
            
        resource = await self.resource_repo.get_by_id(resource_id, user_id)
        if not resource:
            raise HTTPException(status_code=404, detail="Resource not found")
            
        if any(r.id == resource_id for r in project.resources):
            return project # Already added
            
        updated_project = await self.project_repo.add_resource_to_project(project, resource)
        return updated_project
