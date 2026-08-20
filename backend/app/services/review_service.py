from datetime import datetime, timedelta, timezone
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from app.models.review import ReviewQueue, ReviewHistory
from app.models.resource import Resource

def calculate_sm2(q: int, ease_factor: float, repetitions: int, interval_days: int) -> tuple[float, int, int]:
    """
    SuperMemo-2 (SM-2) algorithm.
    Returns: (new_ease_factor, new_repetitions, new_interval_days)
    """
    if q < 0 or q > 5:
        raise ValueError("SM-2 score must be between 0 and 5")

    # If score is incorrect (less than 3), reset repetitions
    if q < 3:
        new_repetitions = 0
        new_interval_days = 1
    else:
        new_repetitions = repetitions + 1
        if new_repetitions == 1:
            new_interval_days = 1
        elif new_repetitions == 2:
            new_interval_days = 6
        else:
            new_interval_days = round(interval_days * ease_factor)

    # Adjust ease factor
    # EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))
    new_ease_factor = ease_factor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))
    if new_ease_factor < 1.3:
        new_ease_factor = 1.3

    return new_ease_factor, new_repetitions, new_interval_days

class ReviewService:
    async def add_to_review_queue(self, db: AsyncSession, user_id: int, resource_id: int) -> ReviewQueue:
        # Check if already in queue
        result = await db.execute(
            select(ReviewQueue).where(ReviewQueue.user_id == user_id, ReviewQueue.resource_id == resource_id)
        )
        existing = result.scalars().first()
        if existing:
            return existing

        queue_item = ReviewQueue(
            user_id=user_id,
            resource_id=resource_id,
            ease_factor=2.5,
            interval_days=0,
            repetitions=0,
            next_review_due=datetime.now(timezone.utc)
        )
        db.add(queue_item)
        await db.commit()
        await db.refresh(queue_item)
        return queue_item

    async def get_daily_review_queue(self, db: AsyncSession, user_id: int) -> list[ReviewQueue]:
        # Fetch items where next_review_due <= now
        now = datetime.now(timezone.utc)
        result = await db.execute(
            select(ReviewQueue)
            .where(ReviewQueue.user_id == user_id, ReviewQueue.next_review_due <= now)
            .order_by(ReviewQueue.next_review_due.asc())
        )
        return list(result.scalars().all())

    async def submit_review(self, db: AsyncSession, user_id: int, resource_id: int, score: int) -> ReviewQueue:
        # 1. Add to history
        history_item = ReviewHistory(
            user_id=user_id,
            resource_id=resource_id,
            score=score
        )
        db.add(history_item)

        # 2. Update queue details
        result = await db.execute(
            select(ReviewQueue).where(ReviewQueue.user_id == user_id, ReviewQueue.resource_id == resource_id)
        )
        queue_item = result.scalars().first()
        if not queue_item:
            # If not in queue, create a fresh entry
            queue_item = ReviewQueue(
                user_id=user_id,
                resource_id=resource_id,
                ease_factor=2.5,
                interval_days=0,
                repetitions=0
            )
            db.add(queue_item)

        # Calculate new SM-2 values
        new_ef, new_rep, new_interval = calculate_sm2(
            q=score,
            ease_factor=queue_item.ease_factor,
            repetitions=queue_item.repetitions,
            interval_days=queue_item.interval_days
        )

        queue_item.ease_factor = new_ef
        queue_item.repetitions = new_rep
        queue_item.interval_days = new_interval
        queue_item.last_reviewed_at = datetime.now(timezone.utc)
        queue_item.next_review_due = datetime.now(timezone.utc) + timedelta(days=new_interval)

        await db.commit()
        await db.refresh(queue_item)
        return queue_item

review_service = ReviewService()
