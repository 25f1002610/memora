import asyncio
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.v1.router import api_router
from app.core.config import settings
from app.core.websocket_manager import redis_listener

app = FastAPI(
    title=settings.PROJECT_NAME,
    version="1.0.0",
    description="Recall Backend API"
)

# Set up CORS
if settings.BACKEND_CORS_ORIGINS:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"] if "*" in [str(o) for o in settings.BACKEND_CORS_ORIGINS] else [str(origin) for origin in settings.BACKEND_CORS_ORIGINS],
        allow_credentials=False if "*" in [str(o) for o in settings.BACKEND_CORS_ORIGINS] else True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

@app.on_event("startup")
async def startup_event():
    asyncio.create_task(redis_listener())

app.include_router(api_router, prefix=settings.API_V1_STR)
