"""
Posts API endpoints
Manage posts and content distribution
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List, Optional
import structlog

from app.core.database import get_db
from app.models.post import Post
from app.schemas.post import PostCreate, PostUpdate, PostResponse, PostAnalysis
from app.services.post_service import PostService

logger = structlog.get_logger()
router = APIRouter()

@router.get("/", response_model=List[PostResponse])
async def get_posts(
    skip: int = 0,
    limit: int = 100,
    region_id: Optional[int] = None,
    community_id: Optional[int] = None,
    status: Optional[str] = None,
    db: AsyncSession = Depends(get_db)
):
    """Get all posts with filters"""
    try:
        service = PostService(db)
        posts = await service.get_posts(
            skip=skip,
            limit=limit,
            region_id=region_id,
            community_id=community_id,
            status=status
        )
        return posts
    except Exception as e:
        logger.error("Failed to get posts", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/{post_id}", response_model=PostResponse)
async def get_post(
    post_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Get post by ID"""
    try:
        service = PostService(db)
        post = await service.get_post_by_id(post_id)
        if not post:
            raise HTTPException(status_code=404, detail="Post not found")
        return post
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to get post", post_id=post_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/", response_model=PostResponse)
async def create_post(
    post: PostCreate,
    db: AsyncSession = Depends(get_db)
):
    """Create new post"""
    try:
        service = PostService(db)
        new_post = await service.create_post(post)
        return new_post
    except Exception as e:
        logger.error("Failed to create post", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.put("/{post_id}", response_model=PostResponse)
async def update_post(
    post_id: int,
    post: PostUpdate,
    db: AsyncSession = Depends(get_db)
):
    """Update post"""
    try:
        service = PostService(db)
        updated_post = await service.update_post(post_id, post)
        if not updated_post:
            raise HTTPException(status_code=404, detail="Post not found")
        return updated_post
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to update post", post_id=post_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.delete("/{post_id}")
async def delete_post(
    post_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Delete post"""
    try:
        service = PostService(db)
        success = await service.delete_post(post_id)
        if not success:
            raise HTTPException(status_code=404, detail="Post not found")
        return {"message": "Post deleted successfully"}
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to delete post", post_id=post_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/{post_id}/analyze", response_model=PostAnalysis)
async def analyze_post(
    post_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Analyze post with AI"""
    try:
        service = PostService(db)
        analysis = await service.analyze_post(post_id)
        return analysis
    except Exception as e:
        logger.error("Failed to analyze post", post_id=post_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/{post_id}/publish")
async def publish_post(
    post_id: int,
    platforms: List[str] = Query(["telegram", "wordpress"]),
    db: AsyncSession = Depends(get_db)
):
    """Publish post to specified platforms"""
    try:
        service = PostService(db)
        result = await service.publish_post(post_id, platforms)
        return {"message": f"Post published to {', '.join(result)}"}
    except Exception as e:
        logger.error("Failed to publish post", post_id=post_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/sync-all")
async def sync_all_posts(
    db: AsyncSession = Depends(get_db)
):
    """Sync all posts from all communities"""
    try:
        service = PostService(db)
        result = await service.sync_all_posts()
        return {"message": f"Synced {result} posts from all communities"}
    except Exception as e:
        logger.error("Failed to sync all posts", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")