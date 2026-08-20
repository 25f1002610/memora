import os
from celery import Celery
import app.models.user
import app.models.resource
import app.models.project
import app.models.collection
import app.models.review

REDIS_URL = os.getenv("REDIS_URL", "redis://localhost:6379/0")

celery_app = Celery(
    "recall_worker",
    broker=REDIS_URL,
    backend=REDIS_URL,
    include=["app.tasks.process_resource"]
)

celery_app.conf.update(
    task_serializer="json",
    accept_content=["json"],
    result_serializer="json",
    timezone="UTC",
    enable_utc=True,
)
