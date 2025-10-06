# Postopus2

AI-powered social media content aggregation and distribution system for regional news management.

## 🚀 Features

- **VK Community Monitoring**: Automatically scans VK communities for new posts
- **AI Content Analysis**: Uses Qwen2.5-7B model for content relevance and popularity analysis
- **Multi-Platform Distribution**: Publishes content to VK news feeds, Telegram channels, and WordPress sites
- **Regional Segmentation**: Supports 50 districts with targeted content distribution
- **Web Management Interface**: React-based dashboard for system configuration
- **Real-time Monitoring**: System health monitoring and alerting
- **Scalable Architecture**: Docker-based microservices architecture

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   VK Communities│    │   Telegram      │    │   WordPress     │
│   (Input)       │    │   Channels      │    │   Sites         │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▲                       ▲
┌─────────────────────────────────────────────────────────────────┐
│                    Postopus2 System                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │   Backend   │  │   Frontend  │  │   AI Engine │            │
│  │   (FastAPI) │  │   (React)   │  │   (Ollama)  │            │
│  └─────────────┘  └─────────────┘  └─────────────┘            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │ PostgreSQL  │  │    Redis    │  │   Nginx     │            │
│  │ (Database)  │  │   (Cache)   │  │  (Proxy)    │            │
│  └─────────────┘  └─────────────┘  └─────────────┘            │
└─────────────────────────────────────────────────────────────────┘
```

## 🛠️ Technology Stack

### Backend
- **FastAPI**: Modern Python web framework
- **PostgreSQL**: Primary database
- **Redis**: Caching and message broker
- **SQLAlchemy**: ORM for database operations
- **Celery**: Background task processing

### Frontend
- **React 18**: Modern UI framework
- **TypeScript**: Type-safe JavaScript
- **Tailwind CSS**: Utility-first CSS framework
- **React Query**: Data fetching and caching

### AI/ML
- **Ollama**: Local AI model deployment
- **Qwen2.5-7B**: Large language model for content analysis
- **Sentence Transformers**: Text similarity and classification

### Infrastructure
- **Docker**: Containerization
- **Docker Compose**: Multi-container orchestration
- **Nginx**: Reverse proxy and load balancer
- **Prometheus**: Metrics collection
- **Grafana**: Monitoring dashboards

## 📋 Prerequisites

- Docker and Docker Compose
- 2+ CPU cores
- 1.5+ GB RAM
- 10+ GB SSD storage
- Ubuntu 24.04 (recommended)

## 🚀 Quick Start

### 1. Clone and Setup

```bash
# Navigate to project directory
cd /opt/projects/postopus2

# Make deployment script executable
chmod +x deploy-postopus2.sh
```

### 2. Configure Environment

```bash
# Copy environment template
cp env.example .env

# Edit configuration
nano .env
```

Update the following variables:
- `VK_ACCESS_TOKEN`: Your VK API access token
- `TELEGRAM_BOT_TOKEN`: Your Telegram bot token
- `TELEGRAM_ADMIN_CHAT_ID`: Your Telegram chat ID
- `POSTGRES_PASSWORD`: Secure database password
- `REDIS_PASSWORD`: Secure Redis password
- `SECRET_KEY`: Random secret key for JWT

### 3. Deploy

```bash
# Run deployment script
./deploy-postopus2.sh
```

### 4. Access the System

- **Web Interface**: http://your-server-ip
- **API Documentation**: http://your-server-ip:8000/docs
- **Health Check**: http://your-server-ip:8000/health

## 📁 Project Structure

```
postopus2/
├── backend/                 # FastAPI backend
│   ├── app/
│   │   ├── api/            # API endpoints
│   │   ├── core/           # Core configuration
│   │   ├── models/         # Database models
│   │   ├── schemas/        # Pydantic schemas
│   │   └── services/       # Business logic
│   ├── Dockerfile
│   └── requirements.txt
├── frontend/               # React frontend
│   ├── src/
│   │   ├── components/     # React components
│   │   ├── pages/         # Page components
│   │   ├── services/      # API services
│   │   └── styles/        # CSS styles
│   ├── Dockerfile
│   └── package.json
├── configs/                # Configuration files
│   ├── nginx/             # Nginx configuration
│   ├── postgres/          # Database initialization
│   └── ssl/               # SSL certificates
├── docker-compose.yml     # Docker Compose configuration
├── .env                   # Environment variables
└── deploy-postopus2.sh    # Deployment script
```

## 🔧 Configuration

### VK API Setup

1. Create a VK application at https://vk.com/apps?act=manage
2. Get your access token with necessary permissions
3. Add token to `.env` file

### Telegram Bot Setup

1. Create a bot with @BotFather
2. Get bot token and add to `.env`
3. Get your chat ID and add to `.env`

### WordPress Integration

1. Enable REST API on your WordPress sites
2. Create API user accounts
3. Add credentials to `.env`

## 📊 Monitoring

The system includes comprehensive monitoring:

- **Health Checks**: Automatic service health monitoring
- **Metrics**: Prometheus metrics collection
- **Logs**: Structured logging with different levels
- **Alerts**: Telegram notifications for system issues

### Monitoring Endpoints

- `/health`: System health status
- `/metrics`: Prometheus metrics
- `/api/v1/monitoring/stats`: Application statistics

## 🔒 Security

- **HTTPS**: SSL/TLS encryption for all communications
- **Authentication**: JWT-based API authentication
- **Rate Limiting**: API rate limiting to prevent abuse
- **Input Validation**: Comprehensive input validation
- **SQL Injection Protection**: Parameterized queries
- **XSS Protection**: Content Security Policy headers

## 🚀 Deployment

### Production Deployment

1. **SSL Certificates**: Set up Let's Encrypt certificates
2. **Domain Configuration**: Configure your domain
3. **Firewall**: Configure UFW firewall rules
4. **Backups**: Set up automated backups
5. **Monitoring**: Configure monitoring alerts

### Scaling

The system is designed for horizontal scaling:

- **Load Balancer**: Use multiple Nginx instances
- **Database**: PostgreSQL read replicas
- **Cache**: Redis cluster for high availability
- **AI Processing**: Multiple Ollama instances

## 📈 Performance

### Optimization Tips

- **Database Indexing**: Optimized database indexes
- **Caching**: Redis caching for frequent queries
- **CDN**: Use CDN for static assets
- **Compression**: Gzip compression enabled
- **Connection Pooling**: Database connection pooling

### Resource Requirements

- **Minimum**: 2 CPU cores, 1.5GB RAM, 10GB SSD
- **Recommended**: 4 CPU cores, 4GB RAM, 20GB SSD
- **AI Processing**: Additional 2GB RAM for Ollama

## 🐛 Troubleshooting

### Common Issues

1. **Docker Issues**: Check Docker daemon status
2. **Database Connection**: Verify PostgreSQL is running
3. **AI Model**: Ensure Ollama model is downloaded
4. **API Keys**: Verify all API keys are correct
5. **Network**: Check firewall and port configurations

### Logs

```bash
# View all logs
docker-compose logs

# View specific service logs
docker-compose logs backend
docker-compose logs frontend
docker-compose logs postgres
```

### Health Checks

```bash
# Check service status
docker-compose ps

# Check health endpoints
curl http://localhost:8000/health
curl http://localhost:8000/api/v1/monitoring/stats
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:

- **Documentation**: Check this README and API docs
- **Issues**: Create GitHub issues for bugs
- **Discussions**: Use GitHub discussions for questions

## 🔄 Updates

To update the system:

```bash
# Pull latest changes
git pull origin main

# Rebuild and restart
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

---

**Postopus2** - Intelligent regional news management system powered by AI.