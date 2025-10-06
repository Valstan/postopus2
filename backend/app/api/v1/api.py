"""
Main API router for Postopus2
"""

from fastapi import APIRouter
from app.api.v1.endpoints import regions, communities, posts, ai, monitoring

api_router = APIRouter()

# Include all endpoint routers
api_router.include_router(
    regions.router,
    prefix="/regions",
    tags=["regions"]
)

api_router.include_router(
    communities.router,
    prefix="/communities",
    tags=["communities"]
)

api_router.include_router(
    posts.router,
    prefix="/posts",
    tags=["posts"]
)

api_router.include_router(
    ai.router,
    prefix="/ai",
    tags=["ai"]
)

api_router.include_router(
    monitoring.router,
    prefix="/monitoring",
    tags=["monitoring"]
)