"""
AI API endpoints
AI-powered content analysis and processing
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List, Dict, Any
import structlog

from app.core.database import get_db
from app.services.ai_service import AIService

logger = structlog.get_logger()
router = APIRouter()

@router.post("/analyze-text")
async def analyze_text(
    text: str,
    analysis_type: str = "relevance",
    db: AsyncSession = Depends(get_db)
):
    """Analyze text content with AI"""
    try:
        service = AIService()
        result = await service.analyze_text(text, analysis_type)
        return result
    except Exception as e:
        logger.error("Failed to analyze text", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/classify-post")
async def classify_post(
    post_content: str,
    post_metadata: Dict[str, Any] = None,
    db: AsyncSession = Depends(get_db)
):
    """Classify post content"""
    try:
        service = AIService()
        result = await service.classify_post(post_content, post_metadata or {})
        return result
    except Exception as e:
        logger.error("Failed to classify post", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/extract-keywords")
async def extract_keywords(
    text: str,
    max_keywords: int = 10,
    db: AsyncSession = Depends(get_db)
):
    """Extract keywords from text"""
    try:
        service = AIService()
        keywords = await service.extract_keywords(text, max_keywords)
        return {"keywords": keywords}
    except Exception as e:
        logger.error("Failed to extract keywords", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/summarize-text")
async def summarize_text(
    text: str,
    max_length: int = 200,
    db: AsyncSession = Depends(get_db)
):
    """Summarize text content"""
    try:
        service = AIService()
        summary = await service.summarize_text(text, max_length)
        return {"summary": summary}
    except Exception as e:
        logger.error("Failed to summarize text", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/detect-sentiment")
async def detect_sentiment(
    text: str,
    db: AsyncSession = Depends(get_db)
):
    """Detect sentiment of text"""
    try:
        service = AIService()
        sentiment = await service.detect_sentiment(text)
        return {"sentiment": sentiment}
    except Exception as e:
        logger.error("Failed to detect sentiment", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/models")
async def get_available_models():
    """Get available AI models"""
    try:
        service = AIService()
        models = await service.get_available_models()
        return {"models": models}
    except Exception as e:
        logger.error("Failed to get available models", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/train-model")
async def train_model(
    training_data: List[Dict[str, Any]],
    model_name: str = "postopus-classifier",
    db: AsyncSession = Depends(get_db)
):
    """Train custom AI model"""
    try:
        service = AIService()
        result = await service.train_model(training_data, model_name)
        return {"message": "Model training started", "task_id": result}
    except Exception as e:
        logger.error("Failed to train model", error=str(e))
        raise HTTPException(status_code=500, detail="Internal server error")