from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy import delete
from sqlalchemy.orm import selectinload
from typing import List
from app.models.collection import Collection
from app.schemas.collection import CollectionCreate

class CollectionRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def get_all_by_owner(self, owner_id: int) -> List[Collection]:
        result = await self.session.execute(
            select(Collection)
            .options(selectinload(Collection.resources))
            .where(Collection.owner_id == owner_id)
            .order_by(Collection.created_at.desc())
        )
        return result.scalars().all()

    async def create(self, collection_in: CollectionCreate, owner_id: int, resources: list = None) -> Collection:
        db_collection = Collection(**collection_in.model_dump(), owner_id=owner_id)
        if resources is not None:
            db_collection.resources = resources
        self.session.add(db_collection)
        await self.session.commit()
        await self.session.refresh(db_collection)
        return db_collection

    async def add_resource_to_collection(self, collection: Collection, resource) -> Collection:
        collection.resources.append(resource)
        await self.session.commit()
        return collection

    async def delete_smart_collections(self, owner_id: int):
        await self.session.execute(delete(Collection).where(Collection.owner_id == owner_id, Collection.is_smart == True))
        await self.session.commit()
