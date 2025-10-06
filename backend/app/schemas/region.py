"""
Region Pydantic schemas
"""

from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime

class RegionBase(BaseModel):
    """Base region schema"""
    name: str = Field(..., min_length=1, max_length=100)
    description: Optional[str] = None
    vk_group_id: Optional[str] = Field(None, max_length=50)
    telegram_channel_id: Optional[str] = Field(None, max_length=50)
    wordpress_site_url: Optional[str] = Field(None, max_length=255)
    is_active: bool = True

class RegionCreate(RegionBase):
    """Schema for creating a region"""
    pass

class RegionUpdate(BaseModel):
    """Schema for updating a region"""
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    description: Optional[str] = None
    vk_group_id: Optional[str] = Field(None, max_length=50)
    telegram_channel_id: Optional[str] = Field(None, max_length=50)
    wordpress_site_url: Optional[str] = Field(None, max_length=255)
    is_active: Optional[bool] = None

class RegionResponse(RegionBase):
    """Schema for region response"""
    id: int
    created_at: datetime
    updated_at: Optional[datetime] = None
    
    class Config:
        from_attributes = True