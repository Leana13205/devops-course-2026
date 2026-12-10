# Мониторинг Ubuntu

Compose запускает Prometheus, Grafana, Node Exporter, cAdvisor и демонстрационный контейнер.
Интерфейсы Grafana и Prometheus доступны только на loopback. Перед первым запуском создайте
локальный файл grafana.password со случайным паролем и доступом на чтение для UID 472.
Импортируйте dashboard.json, выбрав источник Prometheus.
