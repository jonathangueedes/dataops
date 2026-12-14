# Compose

Docker Compose stacks for services that do not need Kubernetes.

Planned stacks:

- `aws-emulator`: AWS Emulator with a pinned image and telemetry disabled.
- `lakehouse`: MinIO, PostgreSQL, and Trino.
- `observability`: Prometheus and Grafana.

Each stack will have its own `.env.example`, health checks, and a Make target.
