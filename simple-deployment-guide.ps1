# Postopus2 Simple Deployment Script
# Упрощенный скрипт для развертывания проекта

Write-Host "Postopus2 Project Deployment" -ForegroundColor Green
Write-Host "============================" -ForegroundColor Green
Write-Host ""

$VPS_HOST = "217.107.34.231"
$VPS_PORT = 49290
$VPS_USER = "root"
$VPS_PASSWORD = "Nitro@1941"
$PROJECT_DIR = "/opt/projects/postopus2"

Write-Host "Server: $VPS_HOST" -ForegroundColor Yellow
Write-Host "Port: $VPS_PORT" -ForegroundColor Yellow
Write-Host "User: $VPS_USER" -ForegroundColor Yellow
Write-Host "Project Directory: $PROJECT_DIR" -ForegroundColor Yellow
Write-Host ""

Write-Host "Manual deployment steps:" -ForegroundColor Cyan
Write-Host "1. Connect to server: ssh -p $VPS_PORT $VPS_USER@$VPS_HOST" -ForegroundColor White
Write-Host "2. Password: $VPS_PASSWORD" -ForegroundColor White
Write-Host "3. Run server setup: curl -fsSL https://raw.githubusercontent.com/your-repo/complete-server-setup.sh | bash" -ForegroundColor White
Write-Host "4. Create project directory: mkdir -p $PROJECT_DIR" -ForegroundColor White
Write-Host "5. Upload project files to $PROJECT_DIR" -ForegroundColor White
Write-Host "6. Start project: cd $PROJECT_DIR && docker-compose up -d" -ForegroundColor White
Write-Host ""

Write-Host "Project structure on server:" -ForegroundColor Cyan
Write-Host "/opt/projects/" -ForegroundColor White
Write-Host "├── postopus2/          # Postopus2 project" -ForegroundColor White
Write-Host "├── news-sites/         # Future news sites project" -ForegroundColor White
Write-Host "└── interactive-apps/   # Future interactive apps project" -ForegroundColor White
Write-Host ""

Write-Host "Each project will have:" -ForegroundColor Cyan
Write-Host "- Separate Docker containers" -ForegroundColor White
Write-Host "- Separate Docker network" -ForegroundColor White
Write-Host "- Separate ports" -ForegroundColor White
Write-Host "- Separate data directories" -ForegroundColor White
Write-Host ""

Write-Host "Access URLs after deployment:" -ForegroundColor Cyan
Write-Host "- API: http://$VPS_HOST:8000" -ForegroundColor White
Write-Host "- Frontend: http://$VPS_HOST:3000" -ForegroundColor White
Write-Host "- Nginx: http://$VPS_HOST:8080" -ForegroundColor White
Write-Host "- Grafana: http://$VPS_HOST:3001" -ForegroundColor White
Write-Host "- Prometheus: http://$VPS_HOST:9090" -ForegroundColor White
Write-Host ""

Write-Host "For Cursor Remote SSH:" -ForegroundColor Cyan
Write-Host "1. Configure SSH config file" -ForegroundColor White
Write-Host "2. Connect via Cursor Remote SSH" -ForegroundColor White
Write-Host "3. Open folder: $PROJECT_DIR" -ForegroundColor White
Write-Host "4. Work directly on server" -ForegroundColor White
