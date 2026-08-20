import json
import httpx
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from typing import List

from app.core.database import get_db
from app.core.config import settings
from app.dependencies.auth import get_current_user
from app.models.user import User
from app.models.resource import Resource
from app.schemas.review import ReviewQueueResponse, ReviewSubmit, FlashcardResponse
from app.services.review_service import review_service

router = APIRouter()

GROQ_URL = "https://api.groq.com/openai/v1/chat/completions"

@router.get("/daily", response_model=List[ReviewQueueResponse])
async def get_daily_review(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Get the active review queue for today."""
    return await review_service.get_daily_review_queue(db, current_user.id)

@router.post("/submit", response_model=ReviewQueueResponse)
async def submit_review(
    review_in: ReviewSubmit,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Submit a spaced repetition rating for a reviewed resource."""
    return await review_service.submit_review(
        db=db,
        user_id=current_user.id,
        resource_id=review_in.resource_id,
        score=review_in.score
    )

@router.get("/generate-questions/{resource_id}", response_model=FlashcardResponse)
async def generate_questions(
    resource_id: int,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Generate 3 active recall questions based on the resource summary using Groq LLM."""
    result = await db.execute(
        select(Resource).where(Resource.id == resource_id, Resource.user_id == current_user.id)
    )
    resource = result.scalars().first()
    if not resource:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Resource not found or unauthorized"
        )
        
    summary_text = resource.summary or resource.content or "No summary available."
    
    prompt = (
        "You are an expert tutor. Based on the following summary of a resource, generate exactly 3 active recall flashcard questions "
        "that will help the user test their long-term memory of this material. Make the questions clear, direct, and focused on key facts or concepts. "
        "Do NOT provide the answers. Format the output strictly as a JSON array of 3 strings, for example:\n"
        "[\"Question 1?\", \"Question 2?\", \"Question 3?\"]\n\n"
        f"Resource Summary:\n{summary_text}"
    )

    try:
        async with httpx.AsyncClient() as client:
            headers = {
                "Authorization": f"Bearer {settings.GROQ_API_KEY}",
                "Content-Type": "application/json"
            }
            payload = {
                "model": "llama-3.1-8b-instant",
                "messages": [
                    {"role": "user", "content": prompt}
                ],
                "temperature": 0.3
            }
            response = await client.post(GROQ_URL, headers=headers, json=payload, timeout=20.0)
            if response.status_code == 200:
                resp_json = response.json()
                llm_response = resp_json["choices"][0]["message"]["content"].strip()
                
                # Strip out markdown block indicators if LLM wrapped it in ```json ... ```
                if llm_response.startswith("```"):
                    lines = llm_response.split("\n")
                    if lines[0].startswith("```"):
                        lines = lines[1:]
                    if lines[-1].strip() == "```":
                        lines = lines[:-1]
                    llm_response = "\n".join(lines).strip()
                
                try:
                    questions = json.loads(llm_response)
                    if isinstance(questions, list) and len(questions) > 0:
                        return FlashcardResponse(resource_id=resource_id, questions=questions[:3])
                except Exception as parse_error:
                    print(f"Error parsing Groq response as JSON: {parse_error}. Raw: {llm_response}")
            else:
                print(f"Groq API error: {response.status_code} - {response.text}")
    except Exception as e:
        print(f"Error generating questions via Groq: {e}")
        
    # Fallback questions if Groq fails or returns invalid format
    fallback_questions = [
        f"What are the main key takeaways discussed in '{resource.title}'?",
        f"How can the concepts from '{resource.title}' be applied practically?",
        f"What was the most interesting part or core message of '{resource.title}'?"
    ]
    return FlashcardResponse(resource_id=resource_id, questions=fallback_questions)
