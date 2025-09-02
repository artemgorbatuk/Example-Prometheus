#!/bin/bash

# Скрипт для обновления конфигураций мониторинга
# Перезагружает конфигурацию Prometheus без перезапуска сервисов
# Используйте после изменения targets или правил алертов
set -e

echo "🔄 Updating monitoring configurations..."

# Проверяем, что Prometheus запущен
if ! curl -s http://localhost:9090/-/healthy > /dev/null; then
    echo "❌ Prometheus is not running"
    exit 1
fi

# Перезагружаем конфигурацию Prometheus
echo "🔄 Reloading Prometheus configuration..."
curl -X POST http://localhost:9090/-/reload

if [ $? -eq 0 ]; then
    echo "✅ Prometheus configuration reloaded successfully"
else
    echo "❌ Failed to reload Prometheus configuration"
    exit 1
fi

# Проверяем статус targets
echo "🔍 Checking Prometheus targets..."
sleep 5
curl -s http://localhost:9090/api/v1/targets | jq '.data.activeTargets[] | {job: .labels.job, instance: .labels.instance, health: .health}' 2>/dev/null || echo "⚠️  jq not installed, skipping target status check"

echo "✅ Configuration update completed!"
