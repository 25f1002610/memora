from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy.orm import selectinload
from typing import List
from app.models.project import Project
from app.schemas.project import ProjectCreate

class ProjectRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def get_all_by_owner(self, owner_id: int) -> List[Project]:
        result = await self.session.execute(select(Project).where(Project.owner_id == owner_id))
        return result.scalars().all()

    async def create(self, project_in: ProjectCreate, owner_id: int) -> Project:
        db_project = Project(**project_in.model_dump(), owner_id=owner_id)
        self.session.add(db_project)
        await self.session.commit()
        await self.session.refresh(db_project)
        return db_project

    async def get_by_id_with_resources(self, project_id: int, owner_id: int) -> Project | None:
        result = await self.session.execute(
            select(Project)
            .options(selectinload(Project.resources))
            .where(Project.id == project_id, Project.owner_id == owner_id)
        )
        return result.scalar_one_or_none()
        
    async def get_by_id(self, project_id: int, owner_id: int) -> Project | None:
        result = await self.session.execute(
            select(Project)
            .where(Project.id == project_id, Project.owner_id == owner_id)
        )
        return result.scalar_one_or_none()

    async def add_resource_to_project(self, project: Project, resource) -> Project:
        project.resources.append(resource)
        await self.session.commit()
        return project
