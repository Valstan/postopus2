"""
Postopus2 Monitoring Configuration
Настройка метрик для Prometheus
"""

from prometheus_client import Counter, Histogram, Gauge, Info, generate_latest
import time
from functools import wraps

# Метрики для API
api_requests_total = Counter(
    'api_requests_total',
    'Total number of API requests',
    ['method', 'endpoint', 'status']
)

api_request_duration = Histogram(
    'api_request_duration_seconds',
    'API request duration in seconds',
    ['method', 'endpoint']
)

# Метрики для VK API
vk_api_requests_total = Counter(
    'vk_api_requests_total',
    'Total number of VK API requests',
    ['method', 'status']
)

vk_api_request_duration = Histogram(
    'vk_api_request_duration_seconds',
    'VK API request duration in seconds',
    ['method']
)

# Метрики для постов
posts_scanned_total = Counter(
    'posts_scanned_total',
    'Total number of posts scanned',
    ['region', 'community']
)

posts_approved_total = Counter(
    'posts_approved_total',
    'Total number of posts approved by AI',
    ['region']
)

posts_published_total = Counter(
    'posts_published_total',
    'Total number of posts published',
    ['region', 'platform']
)

# Метрики для ИИ
ai_requests_total = Counter(
    'ai_requests_total',
    'Total number of AI requests',
    ['model', 'status']
)

ai_request_duration = Histogram(
    'ai_request_duration_seconds',
    'AI request duration in seconds',
    ['model']
)

# Метрики для системы
active_regions = Gauge(
    'active_regions_total',
    'Number of active regions'
)

active_communities = Gauge(
    'active_communities_total',
    'Number of active communities'
)

queue_size_metric = Gauge(
    'queue_size',
    'Size of processing queue',
    ['queue_name']
)

# Информация о приложении
app_info = Info(
    'app_info',
    'Application information'
)

app_info.info({
    'version': '1.0.0',
    'name': 'Postopus2'
})


def setup_monitoring():
    """Настройка мониторинга"""
    print("📊 Мониторинг настроен")


def track_api_request(func):
    """Декоратор для отслеживания API запросов"""
    @wraps(func)
    async def wrapper(*args, **kwargs):
        start_time = time.time()
        
        try:
            result = await func(*args, **kwargs)
            status = "success"
            return result
        except Exception as e:
            status = "error"
            raise
        finally:
            duration = time.time() - start_time
            
            # Получаем информацию о запросе
            method = getattr(args[0], 'method', 'UNKNOWN') if args else 'UNKNOWN'
            endpoint = getattr(args[0], 'url', 'UNKNOWN') if args else 'UNKNOWN'
            
            # Обновляем метрики
            api_requests_total.labels(
                method=method,
                endpoint=endpoint.path if hasattr(endpoint, 'path') else str(endpoint),
                status=status
            ).inc()
            
            api_request_duration.labels(
                method=method,
                endpoint=endpoint.path if hasattr(endpoint, 'path') else str(endpoint)
            ).observe(duration)
    
    return wrapper


def track_vk_api_request(method: str):
    """Декоратор для отслеживания VK API запросов"""
    def decorator(func):
        @wraps(func)
        async def wrapper(*args, **kwargs):
            start_time = time.time()
            
            try:
                result = await func(*args, **kwargs)
                status = "success"
                return result
            except Exception as e:
                status = "error"
                raise
            finally:
                duration = time.time() - start_time
                
                vk_api_requests_total.labels(
                    method=method,
                    status=status
                ).inc()
                
                vk_api_request_duration.labels(
                    method=method
                ).observe(duration)
        
        return wrapper
    return decorator


def track_ai_request(model: str):
    """Декоратор для отслеживания AI запросов"""
    def decorator(func):
        @wraps(func)
        async def wrapper(*args, **kwargs):
            start_time = time.time()
            
            try:
                result = await func(*args, **kwargs)
                status = "success"
                return result
            except Exception as e:
                status = "error"
                raise
            finally:
                duration = time.time() - start_time
                
                ai_requests_total.labels(
                    model=model,
                    status=status
                ).inc()
                
                ai_request_duration.labels(
                    model=model
                ).observe(duration)
        
        return wrapper
    return decorator


def update_region_metrics(region_count: int):
    """Обновление метрик регионов"""
    active_regions.set(region_count)


def update_community_metrics(community_count: int):
    """Обновление метрик сообществ"""
    active_communities.set(community_count)


def update_queue_metrics(queue_name: str, size: int):
    """Обновление метрик очередей"""
    queue_size_metric.labels(queue_name=queue_name).set(size)
