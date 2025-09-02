# PowerShell скрипт для деплоя стека мониторинга
# Запускает все сервисы мониторинга: Prometheus, Grafana, AlertManager, Node Exporter
# Для получения статистики приложений настройте экспорт метрик в ваших приложениях

Write-Host "🚀 Starting monitoring stack deployment..." -ForegroundColor Green

# Проверяем наличие Docker
try {
    docker --version | Out-Null
    Write-Host "✅ Docker is installed" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker is not installed" -ForegroundColor Red
    exit 1
}

try {
    docker-compose --version | Out-Null
    Write-Host "✅ Docker Compose is installed" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker Compose is not installed" -ForegroundColor Red
    exit 1
}

# Останавливаем существующий стек
Write-Host "🛑 Stopping existing monitoring stack..." -ForegroundColor Yellow
docker-compose -f docker-compose.monitoring.yml down

# Запускаем новый стек
Write-Host "🔄 Starting new monitoring stack..." -ForegroundColor Yellow
docker-compose -f docker-compose.monitoring.yml up -d

# Ждем запуска сервисов
Write-Host "⏳ Waiting for services to start..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Проверяем статус сервисов
Write-Host "🔍 Checking service status..." -ForegroundColor Yellow
docker-compose -f docker-compose.monitoring.yml ps

# Перезагружаем конфигурацию Prometheus
Write-Host "🔄 Reloading Prometheus configuration..." -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "http://localhost:9090/-/reload" -Method POST
    Write-Host "✅ Prometheus configuration reloaded" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Prometheus reload failed (this is normal on first run)" -ForegroundColor Yellow
}

Write-Host "✅ Monitoring stack deployment completed!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Services available at:" -ForegroundColor Cyan
Write-Host "   Prometheus: http://localhost:9090" -ForegroundColor White
Write-Host "   Grafana:    http://localhost:3000 (admin/admin)" -ForegroundColor White
Write-Host "   AlertManager: http://localhost:9093" -ForegroundColor White
Write-Host "   Node Exporter: http://localhost:9100" -ForegroundColor White
