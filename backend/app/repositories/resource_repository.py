from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from typing import List
from app.models.resource import Resource
from app.schemas.resource import ResourceCreate

class ResourceRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def get_all_by_user(self, user_id: int) -> List[Resource]:
        result = await self.session.execute(
            select(Resource).where(Resource.user_id == user_id).order_by(Resource.created_at.desc())
        )
        return list(result.scalars().all())

    async def get_by_id(self, resource_id: int, user_id: int) -> Resource | None:
        result = await self.session.execute(
            select(Resource).where(Resource.id == resource_id, Resource.user_id == user_id)
        )
        return result.scalars().first()

    async def create(self, resource_in: ResourceCreate, user_id: int) -> Resource:
        db_resource = Resource(**resource_in.model_dump(), user_id=user_id)
        self.session.add(db_resource)
        await self.session.commit()
        await self.session.refresh(db_resource)
        return db_resource

    async def semantic_search(self, embedding: list[float], user_id: int, limit: int = 5) -> List[Resource]:
        # Perform cosine similarity search (<=>)
        result = await self.session.execute(
            select(Resource)
            .where(Resource.user_id == user_id)
            .where(Resource.embedding.isnot(None))
            .order_by(Resource.embedding.cosine_distance(embedding))
            .limit(limit)
        )
        return list(result.scalars().all())
