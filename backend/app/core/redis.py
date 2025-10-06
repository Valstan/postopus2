"""
Redis configuration and connection management
"""

import redis.asyncio as redis
from app.core.config import settings
import structlog

logger = structlog.get_logger()

# Create Redis client
redis_client = redis.from_url(
    settings.REDIS_URL,
    encoding="utf-8",
    decode_responses=True,
    socket_connect_timeout=5,
    socket_timeout=5,
    retry_on_timeout=True,
    health_check_interval=30
)

# Redis connection test
async def test_redis_connection():
    """Test Redis connection"""
    try:
        await redis_client.ping()
        logger.info("Redis connection successful")
        return True
    except Exception as e:
        logger.error("Redis connection failed", error=str(e))
        return False

# Redis utility functions
async def set_cache(key: str, value: str, expire: int = 3600):
    """Set cache value with expiration"""
    try:
        await redis_client.setex(key, expire, value)
        return True
    except Exception as e:
        logger.error("Failed to set cache", key=key, error=str(e))
        return False

async def get_cache(key: str):
    """Get cache value"""
    try:
        return await redis_client.get(key)
    except Exception as e:
        logger.error("Failed to get cache", key=key, error=str(e))
        return None

async def delete_cache(key: str):
    """Delete cache value"""
    try:
        await redis_client.delete(key)
        return True
    except Exception as e:
        logger.error("Failed to delete cache", key=key, error=str(e))
        return False