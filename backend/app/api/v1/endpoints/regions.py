"""
Regions API endpoints
Manage regions for content distribution
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List
import structlog

from app.core.database import get_db
from app.models.region import Region
from app.schemas.region import RegionCreate, RegionUpdate, RegionResponse
from app.services.region_service import RegionService

logger = structlog.get_logger()
router = APIRouter()

@router.get("/", response_model=List[RegionResponse])
async def get_regions(
    skip: int = 0,
    limit: int = 100,
    db: AsyncSession = Depends(get_db)
):
    """Get all regions"""
    try:
        service = RegionService(db)
        regions = await service.get_regions(skip=skip, limit=limit)
        return regions
    except Exception as e:
        logger.error("Failed to get regions", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/{region_id}", response_model=RegionResponse)
async def get_region(
    region_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Get region by ID"""
    try:
        service = RegionService(db)
        region = await service.get_region_by_id(region_id)
        if not region:
            raise HTTPException(status_code=404, detail="Region not found")
        return region
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to get region", region_id=region_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/", response_model=RegionResponse)
async def create_region(
    region: RegionCreate,
    db: AsyncSession = Depends(get_db)
):
    """Create new region"""
    try:
        service = RegionService(db)
        new_region = await service.create_region(region)
        return new_region
    except Exception as e:
        logger.error("Failed to create region", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.put("/{region_id}", response_model=RegionResponse)
async def update_region(
    region_id: int,
    region: RegionUpdate,
    db: AsyncSession = Depends(get_db)
):
    """Update region"""
    try:
        service = RegionService(db)
        updated_region = await service.update_region(region_id, region)
        if not updated_region:
            raise HTTPException(status_code=404, detail="Region not found")
        return updated_region
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to update region", region_id=region_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.delete("/{region_id}")
async def delete_region(
    region_id: int,
    db: AsyncSession = Depends(get_db)
):
    """Delete region"""
    try:
        service = RegionService(db)
        success = await service.delete_region(region_id)
        if not success:
            raise HTTPException(status_code=404, detail="Region not found")
        return {"message": "Region deleted successfully"}
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Failed to delete region", region_id=region_id, error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")