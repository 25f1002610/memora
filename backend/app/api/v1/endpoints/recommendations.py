from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy.sql.expression import func
from typing import List

from app.core.database import get_db
from app.dependencies.auth import get_current_user
from app.models.user import User
from app.models.resource import Resource
from app.schemas.resource import ResourceResponse

router = APIRouter()

@router.get("", response_model=List[ResourceResponse])
async def get_recommendations(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """
    Generate personalized recommendations of resources to resurface.
    Currently selects a random sample of 5 'ready' resources to encourage serendipitous review.
    """
    result = await db.execute(
        select(Resource)
        .where(Resource.user_id == current_user.id, Resource.status == "ready")
        .order_by(func.random())
        .limit(5)
    )
    return result.scalars().all()
