"""
Monitoring API endpoints
System monitoring and health checks
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from typing import Dict, Any
import structlog
import time
import psutil

from app.core.database import get_db
from app.core.redis import redis_client, test_redis_connection
from app.services.monitoring_service import MonitoringService

logger = structlog.get_logger()
router = APIRouter()

@router.get("/health")
async def health_check():
    """Comprehensive health check"""
    try:
        health_status = {
            "status": "healthy",
            "timestamp": time.time(),
            "version": "1.0.0",
            "services": {}
        }
        
        # Check Redis
        redis_healthy = await test_redis_connection()
        health_status["services"]["redis"] = "connected" if redis_healthy else "disconnected"
        
        # Check system resources
        cpu_percent = psutil.cpu_percent(interval=1)
        memory = psutil.virtual_memory()
        disk = psutil.disk_usage('/')
        
        health_status["system"] = {
            "cpu_percent": cpu_percent,
            "memory_percent": memory.percent,
            "disk_percent": disk.percent,
            "memory_available_gb": round(memory.available / (1024**3), 2),
            "disk_free_gb": round(disk.free / (1024**3), 2)
        }
        
        # Overall health
        if not redis_healthy or cpu_percent > 90 or memory.percent > 90:
            health_status["status"] = "degraded"
        
        return health_status
    except Exception as e:
        logger.error("Health check failed", error=str(e))
        return {
            "status": "unhealthy",
            "timestamp": time.time(),
            "error": str(e)
        }

@router.get("/metrics")
async def get_metrics():
    """Get system metrics"""
    try:
        service = MonitoringService()
        metrics = await service.get_system_metrics()
        return metrics
    except Exception as e:
        logger.error("Failed to get metrics", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/stats")
async def get_stats(db: AsyncSession = Depends(get_db)):
    """Get application statistics"""
    try:
        service = MonitoringService()
        stats = await service.get_application_stats(db)
        return stats
    except Exception as e:
        logger.error("Failed to get stats", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/logs")
async def get_logs(
    level: str = "INFO",
    limit: int = 100,
    service: str = None
):
    """Get application logs"""
    try:
        monitoring_service = MonitoringService()
        logs = await monitoring_service.get_logs(level, limit, service)
        return {"logs": logs}
    except Exception as e:
        logger.error("Failed to get logs", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/alerts/test")
async def test_alert():
    """Test alert system"""
    try:
        service = MonitoringService()
        result = await service.send_test_alert()
        return {"message": "Test alert sent successfully"}
    except Exception as e:
        logger.error("Failed to send test alert", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")