# Spring Boot Micrometer + Prometheus + Grafana

Небольшое демо-приложение на Spring Boot 3 с Micrometer, откуда метрики собирает Prometheus и визуализирует Grafana.

## Что показывает
- HTTP Requests Rate и 95-й перцентиль латентности
- JVM Memory Used (heap)
- JVM Live Threads

## Технологии
- Java 17, Spring Boot 3, Micrometer
- Prometheus
- Grafana
- Docker (опционально, для удобного запуска всего стека)

---

## Быстрый старт (без Docker, из IntelliJ IDEA)
1. Запустить Spring Boot-приложение (модуль `demo/demo`).
2. Убедиться, что метрики доступны:
   - `http://localhost:8080/actuator/health`
   - `http://localhost:8080/actuator/prometheus`
3. Конфиг Prometheus (`prometheus.yml`) должен содержать:
   ```yaml
   global:
     scrape_interval: 15s
   scrape_configs:
     - job_name: 'spring-boot-app'
       metrics_path: /actuator/prometheus
       static_configs:
         - targets: ['localhost:8080']
   ```
   Перезапустите Prometheus и откройте UI: `http://localhost:9090`.
4. В Grafana добавьте datasource Prometheus (URL: `http://localhost:9090`) и импортируйте/откройте дашборд
   “Spring Boot / Micrometer”. В переменной `Application` выберите `my-monitoring-app`.
5. Сделайте пару запросов к приложению (например, откройте `/actuator/health`), чтобы появились HTTP‑метрики.

## Запуск всего в Docker (опционально)
В корне проекта есть `docker-compose.yml` и `Dockerfile` (multi-stage, сам собирает JAR).

```bash
docker compose up -d --build
```
Сервисы:
- Приложение: `http://localhost:8080`
- Prometheus: `http://localhost:9090`
- Grafana: `http://localhost:3000` (логин: admin / admin)

Если запускаете в Docker, в `prometheus.yml` таргет уже указывает на сервис `app:8080`.

## Конфигурация приложения
Файл `demo/demo/src/main/resources/application.yml` уже содержит необходимые настройки:
```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  metrics:
    tags:
      application: my-monitoring-app
    distribution:
      percentiles-histogram:
        http:
          server:
            requests: true
```

## Проверка работоспособности
- Prometheus UI: выполните запросы `jvm_threads_live_threads`, `http_server_requests_seconds_count` — должны быть серии с
  `application="my-monitoring-app"`.
- Grafana: на дашборде видны графики, `Application = my-monitoring-app`.

## Частые проблемы и решения
- В панели Grafana “No data”:
  - Проверьте, что в запросе нет жесткого `application="demo"` — используйте `application="$application"`.
  - Сгенерируйте трафик (откройте несколько раз REST‑эндпоинты), иначе HTTP‑метрики могут быть пустыми.
- Метрики не видны по `/actuator/prometheus`:
  - Проверьте `management.endpoints.web.exposure.include` и профиль запуска.
- Конфликт порта 8080:
  - Замените порт приложения или освободите его (Windows: `netstat -ano | findstr :8080`).

## Лицензия
MIT


