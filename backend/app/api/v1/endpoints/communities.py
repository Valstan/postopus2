"""
Communities API endpoints
Manage VK communities for content monitoring
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List
import structlog

from app.core.database import get_db
from app.models.community import Community
from app.schemas.community import CommunityCreate, CommunityUpdate, CommunityResponse
from app.services.community_service import CommunityService

logger = structlog.get_logger()
router = APIRouter()

@router.get("/", response_model=List[CommunityResponse])
async def get_communities(
    skip: int = 0,
    limit: int = 100,
    region_id: int = None,
    db: AsyncSession = Depends(get_db)
):
    """Get all communities"""
    try:
        service = CommunityService(db)
        communities = await service.get_communities(skip=skip, limit=limit, region_id=region_id)
        return communities
    except Exception as e:
        logger.error("Failed to get communities", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/{community_id}", response_model=CommunityResponse)
async def get_community(
    community_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Get community by ID"""
    try:
        service = CommunityService(db)
        community = await service.get_community_by_id(community_id)
        if not community:
            raise HTTPException(status_code=404, detail="Community not found")
        return community
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to get community", community_id=community_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/", response_model=CommunityResponse)
async def create_community(
    community: CommunityCreate,
    db: AsyncSession = Depends(get_db)
):
    """Create new community"""
    try:
        service = CommunityService(db)
        new_community = await service.create_community(community)
        return new_community
    except Exception as e:
        logger.error("Failed to create community", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.put("/{community_id}", response_model=CommunityResponse)
async def update_community(
    community_id: int,
    community: CommunityUpdate,
    db: AsyncSession = Depends(get_db)
):
    """Update community"""
    try:
        service = CommunityService(db)
        updated_community = await service.update_community(community_id, community)
        if not updated_community:
            raise HTTPException(status_code=404, detail="Community not found")
        return updated_community
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to update community", community_id=community_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.delete("/{community_id}")
async def delete_community(
    community_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Delete community"""
    try:
        service = CommunityService(db)
        success = await service.delete_community(community_id)
        if not success:
            raise HTTPException(status_code=404, detail="Community not found")
        return {"message": "Community deleted successfully"}
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to delete community", community_id=community_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/{community_id}/sync")
async def sync_community_posts(
    community_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Sync posts from VK community"""
    try:
        service = CommunityService(db)
        result = await service.sync_community_posts(community_id)
        return {"message": f"Synced {result} posts from community"}
    except Exception as e:
        logger.error("Failed to sync community posts", community_id=community_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")