import asyncio
import httpx
from bs4 import BeautifulSoup
from app.core.database import AsyncSessionLocal
from app.models.resource import Resource
from app.models.user import User
from app.core.config import settings
from sentence_transformers import SentenceTransformer
from app.core.config import settings
from app.worker import celery_app

GROQ_URL = "https://api.groq.com/openai/v1/chat/completions"

@celery_app.task
def process_resource_task(resource_id: int):
    """
    Background task to process a resource using local Ollama (qwen model).
    """
    print(f"Starting to process resource {resource_id} with Ollama (qwen)...")
    
    async def _process_and_update_db():
        async with AsyncSessionLocal() as db:
            try:
                from sqlalchemy import select
                result = await db.execute(select(Resource).filter(Resource.id == resource_id))
                resource = result.scalars().first()
                if not resource:
                    print(f"Resource {resource_id} not found.")
                    return

                # Scrape the URL if content is empty
                text_to_summarize = resource.content
                if not text_to_summarize and resource.source_url:
                    try:
                        print(f"Scraping content from {resource.source_url}...")
                        async with httpx.AsyncClient() as client:
                            page_resp = await client.get(resource.source_url, timeout=15.0, follow_redirects=True)
                            if page_resp.status_code == 200:
                                soup = BeautifulSoup(page_resp.text, 'html.parser')
                                # Remove scripts and styles
                                for script in soup(["script", "style"]):
                                    script.extract()
                                text_to_summarize = soup.get_text(separator=' ', strip=True)
                                # Truncate to avoid massive token limits
                                text_to_summarize = text_to_summarize[:15000]
                    except Exception as e:
                        print(f"Failed to scrape URL: {e}")
                
                if not text_to_summarize:
                    text_to_summarize = resource.title or resource.source_url or "No content available."

                
                prompt = f"""You are a helpful AI assistant. 
Please provide a short 2-3 sentence summary of the following text, and then provide exactly 3 relevant tags (comma separated) on a new line.

Text to analyze:
{text_to_summarize}

Response format:
Summary: [Your summary here]
Tags: [tag1, tag2, tag3]
"""
                print("Sending prompt to Groq API...")
                headers = {
                    "Authorization": f"Bearer {settings.GROQ_API_KEY}",
                    "Content-Type": "application/json"
                }
                
                # Call Groq API
                async with httpx.AsyncClient() as client:
                    response = await client.post(
                        GROQ_URL,
                        headers=headers,
                        json={
                            "model": "llama-3.1-8b-instant",
                            "messages": [{"role": "user", "content": prompt}],
                            "stream": False
                        },
                        timeout=120.0
                    )
                    
                if response.status_code == 200:
                    data = response.json()
                    ai_response = data["choices"][0]["message"]["content"]
                    print("Received response from Groq:")
                    print(ai_response)
                    
                    resource.content = text_to_summarize
                    resource.summary = ai_response.strip()
                    
                    # Generate vector embedding
                    try:
                        print("Generating text embedding...")
                        # In production this should be loaded once globally, but for Phase 3 we load it here
                        model = SentenceTransformer('all-MiniLM-L6-v2')
                        embedding = model.encode(text_to_summarize).tolist()
                        resource.embedding = embedding
                    except Exception as e:
                        print(f"Error generating embedding: {e}")
                    
                    resource.status = "ready"
                    await db.commit()
                    print(f"Successfully processed resource {resource_id}")
                else:
                    print(f"Groq API returned error: {response.status_code} - {response.text}")
                    resource.status = "failed"
                    await db.commit()
            except Exception as e:
                print(f"Failed to process resource {resource_id}: {e}")
                await db.rollback()

    asyncio.run(_process_and_update_db())
