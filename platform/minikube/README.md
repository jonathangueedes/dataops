# minikube

Kubernetes profiles and platform addons.

## Planned profiles

| Profile | Purpose | Suggested resources |
|---|---|---|
| `dataops-aws` | AWS Emulator and API tests | 4 CPU, 6 GB RAM |
| `dataops-lakehouse` | MinIO, Trino, PostgreSQL | 4 CPU, 8 GB RAM |
| `dataops-spark` | Spark Operator and jobs | 6 CPU, 12 GB RAM |
| `dataops-airflow` | Airflow | 4 CPU, 8 GB RAM |

Start one profile at a time unless the machine has enough memory.

## Addons

- `ingress`
- `metrics-server`
- `local-path-provisioner` (default)
- `registry` (optional, for local images)
