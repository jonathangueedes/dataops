# Architecture

## Goals

- Reproduce a realistic DataOps stack on a laptop.
- Keep the AWS API surface and the data plane separate.
- Make each lab independently runnable and disposable.
- Use the same code path locally and, later, on AWS where practical.

## Principles

1. **Local-first.** Every lab starts with Docker Compose or minikube and no cloud account.
2. **Control plane != data plane.** The AWS Emulator emulates APIs. Spark, Trino, and MinIO do the real compute and storage.
3. **Everything as code.** Infrastructure, DAGs, dbt models, and policies live in Git.
4. **Reproducibility.** Pin image tags, package versions, and emulator releases.
5. **Security by default.** No real credentials, no production data, no secrets in Git.
6. **Observability is a deliverable.** Metrics, logs, lineage, and quality checks are part of every lab.

## Logical architecture

```mermaid
flowchart LR
  subgraph Control["Control plane (AWS API)"]
    E[AWS Emulator]
  end
  subgraph Data["Data plane"]
    M[MinIO]
    T[Trino]
    I[Iceberg]
    S[Spark on K8s]
  end
  subgraph Orchestration["Orchestration"]
    A[Airflow]
    D[dbt]
  end
  subgraph Agents["Agents"]
    G[MCP Gateway]
    AG[Multi-agent]
  end
  A --> E
  A --> S
  A --> D
  D --> T
  T --> I
  I --> M
  S --> M
  G --> E
  G --> A
  G --> T
  AG --> G
```

## Components

| Component | Responsibility | Notes |
|---|---|---|
| AWS Emulator | AWS API control plane | Official, in-memory, one account/region. Not for IAM/security tests. |
| MinIO | S3-compatible object storage | Data plane for Iceberg, Parquet, Spark, dbt. |
| Trino | SQL engine over Iceberg | Plays the role of Athena without the emulator's SQLite dialect gaps. |
| Iceberg | Open table format | Tables, snapshots, schema evolution. |
| Spark on Kubernetes | Real distributed compute | Spark Operator; the "EMR local" for real jobs. |
| dbt | Transformations and tests | Primary adapter: `dbt-trino`. `dbt-duckdb` for fast iteration. |
| Airflow | Orchestration | KubernetesExecutor; DAGs for ingestion, Spark, dbt, quality gates. |
| MCP Gateway | Tool access for agents | Scoped, auditable, read-only by default. |
| OpenLineage / Prometheus / Grafana | Observability | Lineage, metrics, logs, dashboards. |

## Control plane vs. data plane

This is the central design decision.

- The **control plane** is the AWS API: S3 metadata, SQS, SNS, DynamoDB, Lambda, Step Functions, Glue catalog, Athena, EMR API.
- The **data plane** is where bytes and compute actually live: MinIO for objects, Trino for SQL, Iceberg for tables, Spark for distributed jobs.

The AWS Emulator is excellent for the control plane. Its Spark engine is an in-process Python engine, not a distributed Spark cluster. Therefore:

- EMR API tests run against the AWS Emulator.
- Real Spark jobs run on Kubernetes.
- S3 API tests run against the AWS Emulator.
- Real lakehouse data lives in MinIO.

## Environment matrix

| Environment | Purpose | Status |
|---|---|---|
| Docker Compose | Fast local services and integration tests | Planned |
| minikube | Kubernetes, Airflow, Spark Operator, networking | Planned |
| AWS sandbox | Security, IAM, and final parity checks | Optional / later |

## Planned ports

| Service | Port | Protocol |
|---|---:|---|
| AWS Emulator | 9297 | HTTPS |
| MinIO API | 9000 | HTTP |
| MinIO console | 9001 | HTTP |
| Trino | 8080 | HTTP |
| Airflow | 8081 | HTTP |
| PostgreSQL | 5432 | TCP |
| Prometheus | 9090 | HTTP |
| Grafana | 3000 | HTTP |
| MCP gateway | 8000 | HTTP |

Ports are illustrative until the platform manifests are added.

## Data flow

1. A source lands raw files in MinIO.
2. Spark (or a Python ingestion job) writes Parquet/Iceberg tables.
3. dbt builds staging and mart models on Trino.
4. dbt tests and quality gates validate the output.
5. Airflow orchestrates the sequence and records lineage.
6. MCP agents read metadata, logs, and lineage to assist with operations.

## Security model

- No real AWS credentials inside the labs.
- The AWS Emulator generates ephemeral credentials and a CA per run.
- Secrets are provided by environment variables or a secret manager.
- MCP tools are read-only by default; writes require explicit approval.
- The emulator is not a security test environment. IAM and policy tests belong in a real AWS sandbox.

## Implementation notes

- The S3-compatible data plane uses SeaweedFS because MinIO images are no longer distributed (ADR 0004).
- Lab 02 uses host networking due firewall restrictions; lab 03 verifies in-cluster output via port-forward.
- Lab 04 uses a local DuckDB/Parquet data plane until pod-to-host traffic is permitted.
- Labs are independent repositories linked from the umbrella README.

## Decision records

- [0001 — Monorepo](decisions/0001-monorepo.md)
- [0002 — AWS Emulator and local data plane](decisions/0002-aws-emulator.md)
- [0003 — Control plane and data plane split](decisions/0003-control-data-plane.md)
