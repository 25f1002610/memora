from typing import List
from app.schemas.resource import ResourceCreate, ResourceResponse
from app.repositories.resource_repository import ResourceRepository
from app.tasks.process_resource import process_resource_task

class ResourceService:
    def __init__(self, resource_repo: ResourceRepository):
        self.resource_repo = resource_repo

    async def get_user_resources(self, user_id: int) -> List[ResourceResponse]:
        return await self.resource_repo.get_all_by_user(user_id)

    async def get_resource(self, resource_id: int, user_id: int) -> ResourceResponse | None:
        return await self.resource_repo.get_by_id(resource_id, user_id)

    async def create_resource(self, resource_in: ResourceCreate, user_id: int) -> ResourceResponse:
        # Save to DB with 'processing' status
        resource_in.status = "processing"
        db_resource = await self.resource_repo.create(resource_in, user_id)
        
        # Trigger background Celery task
        process_resource_task.delay(db_resource.id)
        
        return db_resource
