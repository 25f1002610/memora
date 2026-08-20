from fastapi import APIRouter
from app.api.v1.endpoints import health, auth, projects, resources, collections, websockets, reviews, recommendations

api_router = APIRouter()
api_router.include_router(health.router, prefix="/health", tags=["health"])
api_router.include_router(auth.router, prefix="/auth", tags=["auth"])
api_router.include_router(projects.router, prefix="/projects", tags=["projects"])
api_router.include_router(resources.router, prefix="/resources", tags=["resources"])
api_router.include_router(collections.router, prefix="/collections", tags=["collections"])
api_router.include_router(websockets.router, tags=["websockets"])
api_router.include_router(reviews.router, prefix="/reviews", tags=["reviews"])
api_router.include_router(recommendations.router, prefix="/recommendations", tags=["recommendations"])
