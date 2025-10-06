"""
Postopus2 Configuration
Environment variables and settings management
"""

from pydantic_settings import BaseSettings
from typing import Optional
import os

class Settings(BaseSettings):
    """Application settings"""
    
    # Database
    DATABASE_URL: str = "postgresql://postopus:postopus_secure_password@localhost:5432/postopus"
    POSTGRES_PASSWORD: str = "postopus_secure_password"
    
    # Redis
    REDIS_URL: str = "redis://:redis_secure_password@localhost:6379/0"
    REDIS_PASSWORD: str = "redis_secure_password"
    
    # Security
    SECRET_KEY: str = "your-super-secret-key-change-this-in-production"
    DEBUG: bool = False
    LOG_LEVEL: str = "INFO"
    
    # VK API
    VK_ACCESS_TOKEN: str = ""
    VK_API_VERSION: str = "5.131"
    
    # Telegram Bot
    TELEGRAM_BOT_TOKEN: str = ""
    TELEGRAM_ADMIN_CHAT_ID: str = ""
    
    # AI Configuration
    OLLAMA_URL: str = "http://localhost:11434"
    OLLAMA_MODEL: str = "qwen2.5:7b"
    AI_CONFIDENCE_THRESHOLD: float = 0.7
    
    # WordPress Integration
    WORDPRESS_API_URL: str = ""
    WORDPRESS_USERNAME: str = ""
    WORDPRESS_PASSWORD: str = ""
    
    # Application Settings
    MAX_POSTS_PER_REGION: int = 20
    POSTS_CHECK_INTERVAL: int = 300  # seconds
    REGIONS_COUNT: int = 50
    TELEGRAM_CHANNELS_COUNT: int = 10
    WORDPRESS_SITES_COUNT: int = 10
    
    # Monitoring
    PROMETHEUS_ENABLED: bool = True
    GRAFANA_ENABLED: bool = True
    
    class Config:
        env_file = ".env"
        case_sensitive = True

# Create settings instance
settings = Settings()

# Validate required settings
def validate_settings():
    """Validate that all required settings are provided"""
    required_settings = [
        "VK_ACCESS_TOKEN",
        "TELEGRAM_BOT_TOKEN",
        "TELEGRAM_ADMIN_CHAT_ID"
    ]
    
    missing_settings = []
    for setting in required_settings:
        if not getattr(settings, setting):
            missing_settings.append(setting)
    
    if missing_settings:
        raise ValueError(f"Missing required settings: {', '.join(missing_settings)}")

# Validate settings on import
if not settings.DEBUG:
    validate_settings()