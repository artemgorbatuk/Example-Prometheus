# Monitoring Stack

Централизованный стек мониторинга для всех приложений компании.

## 🏗️ Архитектура

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Your App 1    │    │   Your App 2    │    │   Your App 3    │
│   Port: 5000    │    │   Port: 5001    │    │   Port: 5002    │
└─────────┬───────┘    └─────────┬───────┘    └─────────┬───────┘
          │                      │                      │
          └──────────────────────┼──────────────────────┘
                                 │
                    ┌─────────────▼─────────────┐
                    │      Prometheus           │
                    │      Port: 9090           │
                    │   (Separate deployment)   │
                    └───────────────────────────┘
```

## 🚀 Быстрый старт

### Предварительные требования
- Docker
- Docker Compose
- Git

### Запуск мониторинга

#### Windows (PowerShell)
```powershell
.\scripts\deploy.ps1
```

#### Linux/macOS (Bash)
```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

#### Ручной запуск
```bash
docker-compose -f docker-compose.monitoring.yml up -d
```

## 📊 Доступные сервисы

| Сервис | Порт | Описание |
|--------|------|----------|
| **Prometheus** | 9090 | Сбор и хранение метрик |
| **Grafana** | 3000 | Визуализация метрик (admin/admin) |
| **AlertManager** | 9093 | Управление алертами |
| **Node Exporter** | 9100 | Системные метрики |

## ⚙️ Конфигурация

### Настройка приложений для мониторинга

**ВАЖНО!** Для получения статистики по приложениям необходимо выполнить следующие шаги:

#### 1. Настройка метрик в приложении

Ваше приложение должно экспортировать метрики в формате Prometheus:

**Для .NET приложений:**
```csharp
// Установите пакет: dotnet add package prometheus-net.AspNetCore
// В Program.cs или Startup.cs:
using Prometheus;

// Добавьте middleware для сбора HTTP метрик
app.UseHttpMetrics();

// Добавьте endpoint для метрик
app.MapMetrics("/metrics");
```

**Для Node.js приложений:**
```javascript
// Установите пакет: npm install prom-client
const client = require('prom-client');
const register = new client.Registry();

// Создайте метрики
const httpRequestDuration = new client.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code']
});

// Добавьте endpoint
app.get('/metrics', (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(register.metrics());
});
```

**Для других языков:**
- **Python**: `prometheus_client` библиотека
- **Java**: `micrometer-registry-prometheus`
- **Go**: `prometheus/client_golang`

#### 2. Добавление нового приложения в мониторинг

1. Отредактируйте `prometheus/targets/app-targets.yml`
2. Добавьте новый target:
```yaml
- targets:
  - 'new-app.company.com:8080'
  labels:
    job: 'new-app'
    environment: 'production'
    team: 'backend'
```

3. Commit и push изменения
4. Автоматический деплой через GitHub Actions

#### 3. Проверка работы метрик

После настройки проверьте доступность метрик:
```bash
# Проверьте endpoint метрик
curl http://your-app:port/metrics

# Проверьте в Prometheus UI
# Откройте http://localhost:9090/targets
```

### Настройка алертов

Алерты настраиваются в файлах:
- `prometheus/rules/app-alerts.yml` - для приложений
- `prometheus/rules/system-alerts.yml` - для системы

### Настройка дашбордов

Дашборды Grafana находятся в `grafana/dashboards/`

## 🔄 Автоматический деплой

### GitHub Actions

- **`deploy-monitoring.yml`** - деплой при изменении конфигурации
- **`update-targets.yml`** - обновление targets каждые 15 минут

### Настройка Secrets

В настройках репозитория добавьте:
- `MONITORING_HOST` - IP сервера мониторинга
- `MONITORING_USER` - пользователь сервера
- `SSH_KEY` - приватный SSH ключ

## 📁 Структура проекта

```
├── docker-compose.monitoring.yml  # Основной compose файл
├── prometheus/                    # Конфигурация Prometheus
│   ├── prometheus.yml            # Основная конфигурация
│   ├── targets/                  # Targets для приложений
│   └── rules/                    # Правила алертов
├── grafana/                       # Конфигурация Grafana
│   ├── dashboards/               # Дашборды
│   └── provisioning/             # Автоматическая настройка
├── alertmanager/                  # Конфигурация AlertManager
├── scripts/                       # Скрипты деплоя
└── .github/workflows/            # GitHub Actions
```

## 🧪 Тестирование

### Проверка Prometheus
```bash
curl http://localhost:9090/-/healthy
```

### Проверка targets
```bash
curl http://localhost:9090/api/v1/targets
```

### Проверка алертов
```bash
curl http://localhost:9090/api/v1/alerts
```

## 🔧 Обслуживание

### Обновление конфигурации
```bash
# Перезагрузка Prometheus
curl -X POST http://localhost:9090/-/reload

# Перезагрузка AlertManager
curl -X POST http://localhost:9093/-/reload
```

### Логи
```bash
# Просмотр логов всех сервисов
docker-compose -f docker-compose.monitoring.yml logs

# Логи конкретного сервиса
docker-compose -f docker-compose.monitoring.yml logs prometheus
```

### Резервное копирование
```bash
# Prometheus данные
docker run --rm -v prometheus_data:/data -v $(pwd):/backup alpine tar czf /backup/prometheus-backup.tar.gz -C /data .

# Grafana данные
docker run --rm -v grafana_data:/data -v $(pwd):/backup alpine tar czf /backup/grafana-backup.tar.gz -C /data .
```

## 📚 Полезные ссылки

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [Prometheus Query Language](https://prometheus.io/docs/prometheus/latest/querying/basics/)
- [AlertManager Configuration](https://prometheus.io/docs/alerting/latest/configuration/)

## 🤝 Вклад в проект

1. Fork репозитория
2. Создайте feature branch
3. Commit изменения
4. Push в branch
5. Создайте Pull Request

## 📄 Лицензия

MIT License