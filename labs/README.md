# Labs

Each lab is independently runnable and builds on the previous one.

| Lab | Theme | Implementation repo | Depends on | Status |
|---|---|---|---|---|
| [01 — AWS API local](01-aws-api/) | AWS Emulator, S3, SQS, SNS, DynamoDB, Lambda, Step Functions | [dataops-lab-01-aws-api](https://github.com/jonathangueedes/dataops-lab-01-aws-api) | Foundation | Planned |
| [02 — Lakehouse](02-lakehouse/) | MinIO + Iceberg + Trino + dbt | [dataops-lab-02-lakehouse](https://github.com/jonathangueedes/dataops-lab-02-lakehouse) | 01 | Planned |
| [03 — Spark / EMR local](03-spark-emr/) | Spark on Kubernetes + EMR API emulation | [dataops-lab-03-spark-emr](https://github.com/jonathangueedes/dataops-lab-03-spark-emr) | 02 | Planned |
| [04 — Airflow](04-airflow/) | End-to-end orchestration and quality gates | [dataops-lab-04-airflow](https://github.com/jonathangueedes/dataops-lab-04-airflow) | 02, 03 | Planned |
| [05 — MCP agents](05-mcp-agents/) | MCP servers and multi-agent DataOps | [dataops-lab-05-mcp-agents](https://github.com/jonathangueedes/dataops-lab-05-mcp-agents) | 01–04 | Planned |

## Prerequisites

- Docker with Compose v2
- minikube and kubectl
- Helm 3
- Python 3.12+
- make

## Suggested order

1. Finish lab 01 and its smoke tests.
2. Build the lakehouse in lab 02.
3. Add real Spark compute in lab 03.
4. Orchestrate everything in lab 04.
5. Add agents only after the platform is observable and testable.

## Conventions

- Each lab has its own `README.md`, `Makefile`, and smoke test.
- Labs must not require real AWS credentials.
- Labs must clean up their resources.
- Version pins belong in the lab or platform manifests.
