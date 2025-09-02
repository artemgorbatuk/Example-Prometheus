#!/bin/bash

# Скрипт для деплоя стека мониторинга
# Запускает все сервисы мониторинга: Prometheus, Grafana, AlertManager, Node Exporter
# Для получения статистики приложений настройте экспорт метрик в ваших приложениях
set -e

echo "🚀 Starting monitoring stack deployment..."

# Проверяем наличие Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed"
    exit 1
fi

# Останавливаем существующий стек
echo "🛑 Stopping existing monitoring stack..."
docker-compose -f docker-compose.monitoring.yml down

# Запускаем новый стек
echo "🔄 Starting new monitoring stack..."
docker-compose -f docker-compose.monitoring.yml up -d

# Ждем запуска сервисов
echo "⏳ Waiting for services to start..."
sleep 15

# Проверяем статус сервисов
echo "🔍 Checking service status..."
docker-compose -f docker-compose.monitoring.yml ps

# Перезагружаем конфигурацию Prometheus
echo "🔄 Reloading Prometheus configuration..."
curl -X POST http://localhost:9090/-/reload || echo "⚠️  Prometheus reload failed (this is normal on first run)"

echo "✅ Monitoring stack deployment completed!"
echo ""
echo "📊 Services available at:"
echo "   Prometheus: http://localhost:9090"
echo "   Grafana:    http://localhost:3000 (admin/admin)"
echo "   AlertManager: http://localhost:9093"
echo "   Node Exporter: http://localhost:9100"
