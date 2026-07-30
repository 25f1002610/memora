from typing import List
from app.schemas.resource import ResourceCreate, ResourceResponse
from app.repositories.resource_repository import ResourceRepository
from app.repositories.resource_repository import ResourceRepository
from app.tasks.process_resource import process_resource_task
from sentence_transformers import SentenceTransformer
import httpx
from app.core.config import settings
from fastapi import HTTPException

# Load the model once globally to avoid blocking event loop on every request
search_model = SentenceTransformer('all-MiniLM-L6-v2')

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

    async def semantic_search(self, query: str, user_id: int) -> List[ResourceResponse]:
        # encode blocks, so we ideally run it in executor, but since it's fast once loaded, we can just call it
        import asyncio
        loop = asyncio.get_event_loop()
        embedding = await loop.run_in_executor(None, lambda: search_model.encode(query).tolist())
        return await self.resource_repo.semantic_search(embedding, user_id)

    async def chat_with_resource(self, resource_id: int, user_id: int, message: str) -> str:
        resource = await self.resource_repo.get_by_id(resource_id, user_id)
        if not resource:
            raise HTTPException(status_code=404, detail="Resource not found")
        
        text_content = resource.content or resource.summary or resource.title
        
        prompt = f"""You are a helpful AI assistant. Answer the user's question based strictly on the provided Resource Content. 
If the answer is not in the content, say "I cannot find the answer to this in the saved resource."

Resource Content:
{text_content}

User Question: {message}
"""
        
        headers = {
            "Authorization": f"Bearer {settings.GROQ_API_KEY}",
            "Content-Type": "application/json"
        }
        
        async with httpx.AsyncClient() as client:
            response = await client.post(
                "https://api.groq.com/openai/v1/chat/completions",
                headers=headers,
                json={
                    "model": "llama-3.1-8b-instant",
                    "messages": [{"role": "user", "content": prompt}],
                    "stream": False
                },
                timeout=30.0
            )
            
            if response.status_code == 200:
                data = response.json()
                return data["choices"][0]["message"]["content"].strip()
            else:
                raise HTTPException(status_code=500, detail="Failed to communicate with AI model")
