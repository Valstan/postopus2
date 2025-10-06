"""
Region service layer
Business logic for region management
"""

from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, update, delete
from sqlalchemy.orm import selectinload
from typing import List, Optional
import structlog

from app.models.region import Region
from app.schemas.region import RegionCreate, RegionUpdate

logger = structlog.get_logger()

class RegionService:
    """Region service class"""
    
    def __init__(self, db: AsyncSession):
        self.db = db
    
    async def get_regions(self, skip: int = 0, limit: int = 100) -> List[Region]:
        """Get all regions with pagination"""
        try:
            query = select(Region).offset(skip).limit(limit)
            result = await self.db.execute(query)
            return result.scalars().all()
        except Exception as e:
            logger.error("Failed to get regions", error=str(e))
            raise
    
    async def get_region_by_id(self, region_id: int) -> Optional[Region]:
        """Get region by ID"""
        try:
            query = select(Region).where(Region.id == region_id)
            result = await self.db.execute(query)
            return result.scalar_one_or_none()
        except Exception as e:
            logger.error("Failed to get region by ID", region_id=region_id, error=str(e))
            raise
    
    async def get_region_by_name(self, name: str) -> Optional[Region]:
        """Get region by name"""
        try:
            query = select(Region).where(Region.name == name)
            result = await self.db.execute(query)
            return result.scalar_one_or_none()
        except Exception as e:
            logger.error("Failed to get region by name", name=name, error=str(e))
            raise
    
    async def create_region(self, region_data: RegionCreate) -> Region:
        """Create new region"""
        try:
            # Check if region with same name exists
            existing_region = await self.get_region_by_name(region_data.name)
            if existing_region:
                raise ValueError(f"Region with name '{region_data.name}' already exists")
            
            # Create new region
            region = Region(**region_data.dict())
            self.db.add(region)
            await self.db.commit()
            await self.db.refresh(region)
            
            logger.info("Region created successfully", region_id=region.id, name=region.name)
            return region
        except Exception as e:
            await self.db.rollback()
            logger.error("Failed to create region", error=str(e))
            raise
    
    async def update_region(self, region_id: int, region_data: RegionUpdate) -> Optional[Region]:
        """Update region"""
        try:
            # Get existing region
            region = await self.get_region_by_id(region_id)
            if not region:
                return None
            
            # Update fields
            update_data = region_data.dict(exclude_unset=True)
            if not update_data:
                return region
            
            # Check name uniqueness if name is being updated
            if "name" in update_data:
                existing_region = await self.get_region_by_name(update_data["name"])
                if existing_region and existing_region.id != region_id:
                    raise ValueError(f"Region with name '{update_data['name']}' already exists")
            
            # Update region
            query = update(Region).where(Region.id == region_id).values(**update_data)
            await self.db.execute(query)
            await self.db.commit()
            
            # Return updated region
            updated_region = await self.get_region_by_id(region_id)
            logger.info("Region updated successfully", region_id=region_id)
            return updated_region
        except Exception as e:
            await self.db.rollback()
            logger.error("Failed to update region", region_id=region_id, error=str(e))
            raise
    
    async def delete_region(self, region_id: int) -> bool:
        """Delete region"""
        try:
            region = await self.get_region_by_id(region_id)
            if not region:
                return False
            
            query = delete(Region).where(Region.id == region_id)
            await self.db.execute(query)
            await self.db.commit()
            
            logger.info("Region deleted successfully", region_id=region_id)
            return True
        except Exception as e:
            await self.db.rollback()
            logger.error("Failed to delete region", region_id=region_id, error=str(e))
            raise
    
    async def get_active_regions(self) -> List[Region]:
        """Get all active regions"""
        try:
            query = select(Region).where(Region.is_active == True)
            result = await self.db.execute(query)
            return result.scalars().all()
        except Exception as e:
            logger.error("Failed to get active regions", error=str(e))
            raise