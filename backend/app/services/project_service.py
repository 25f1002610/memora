from typing import List
from app.schemas.project import ProjectCreate, ProjectResponse
from app.repositories.project_repository import ProjectRepository

class ProjectService:
    def __init__(self, project_repo: ProjectRepository):
        self.project_repo = project_repo

    async def get_user_projects(self, user_id: int) -> List[ProjectResponse]:
        return await self.project_repo.get_all_by_owner(user_id)

    async def create_project(self, project_in: ProjectCreate, user_id: int) -> ProjectResponse:
        return await self.project_repo.create(project_in, user_id)
