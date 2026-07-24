from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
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
