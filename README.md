# DataOps

Platform and labs for modern DataOps: local AWS APIs, lakehouse, orchestration, and MCP agents on Kubernetes.

> **Status:** foundation. The repository structure and roadmap are in place; the labs are planned, not implemented yet.

[![CI](https://github.com/jonathangueedes/dataops/actions/workflows/ci.yml/badge.svg)](https://github.com/jonathangueedes/dataops/actions/workflows/ci.yml)
[![Lint](https://github.com/jonathangueedes/dataops/actions/workflows/lint.yml/badge.svg)](https://github.com/jonathangueedes/dataops/actions/workflows/lint.yml)
[![Security](https://github.com/jonathangueedes/dataops/actions/workflows/security.yml/badge.svg)](https://github.com/jonathangueedes/dataops/actions/workflows/security.yml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

## Stack

- Docker Compose and minikube
- AWS Emulator for local AWS APIs
- MinIO for S3-compatible object storage
- Trino + Iceberg for the lakehouse and SQL layer
- Spark on Kubernetes for real compute
- dbt for transformations
- Airflow for orchestration
- MCP servers and multi-agent orchestration
- OpenLineage, Prometheus, and Grafana for observability

## Labs

The implemented labs live in separate repositories:

- [dataops-lab-01-aws-api](https://github.com/jonathangueedes/dataops-lab-01-aws-api)
- [dataops-lab-02-lakehouse](https://github.com/jonathangueedes/dataops-lab-02-lakehouse)
- [dataops-lab-03-spark-emr](https://github.com/jonathangueedes/dataops-lab-03-spark-emr)
- [dataops-lab-04-airflow](https://github.com/jonathangueedes/dataops-lab-04-airflow)
- [dataops-lab-05-mcp-agents](https://github.com/jonathangueedes/dataops-lab-05-mcp-agents)

| Lab | Theme | Implementation repo | Status |
|---|---|---|---|
| [01 — AWS API local](labs/01-aws-api/) | AWS Emulator, S3, SQS, SNS, DynamoDB, Lambda, Step Functions | [dataops-lab-01-aws-api](https://github.com/jonathangueedes/dataops-lab-01-aws-api) | Implemented |
| [02 — Lakehouse](labs/02-lakehouse/) | MinIO + Iceberg + Trino + dbt | [dataops-lab-02-lakehouse](https://github.com/jonathangueedes/dataops-lab-02-lakehouse) | Implemented |
| [03 — Spark / EMR local](labs/03-spark-emr/) | Spark on Kubernetes + EMR API emulation | [dataops-lab-03-spark-emr](https://github.com/jonathangueedes/dataops-lab-03-spark-emr) | Implemented |
| [04 — Airflow](labs/04-airflow/) | Orchestration, backfill, and quality gates | [dataops-lab-04-airflow](https://github.com/jonathangueedes/dataops-lab-04-airflow) | Implemented |
| [05 — MCP agents](labs/05-mcp-agents/) | MCP servers and multi-agent DataOps | [dataops-lab-05-mcp-agents](https://github.com/jonathangueedes/dataops-lab-05-mcp-agents) | Implemented |

## Architecture at a glance

```mermaid
flowchart LR
  subgraph Control["Control plane"]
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

The control plane (AWS APIs) is intentionally separated from the data plane (MinIO, Trino, Iceberg, Spark). This keeps the labs realistic without pretending that an API emulator is a real Spark or EMR cluster.

## Repository layout

```text
dataops/
├── platform/          # Docker, minikube, Helm, and bootstrap scripts
├── labs/              # one directory per lab
├── shared/            # dbt packages, Python utilities, schemas
├── docs/              # architecture, roadmap, ADRs, runbooks
├── scripts/           # repository checks and validation
└── .github/workflows/ # CI and security workflows
```

## Principles

1. **Local-first and reproducible.** Every lab runs from a pinned container image and a single command.
2. **Control plane and data plane are separate.** An AWS API emulator is not a real Spark cluster.
3. **Everything as code.** Infrastructure, pipelines, transformations, and policies live in Git.
4. **Security and secrets by default.** No real credentials, no production data, no secrets in commits.
5. **Observability and quality are part of the pipeline.** Tests, lineage, metrics, and runbooks are deliverables.
6. **Pin versions and document upgrades.** Emulators and platforms change quickly.

## Quickstart

There is no runnable lab yet. The foundation checks are:

```bash
make test   # validates the repository structure
make lint   # whitespace, structure, and YAML checks
```

The first runnable lab will be [`labs/01-aws-api`](labs/01-aws-api/).

## Documentation

- [For AI agents and LLM harnesses](AGENTS.md)
- [Handoff and current state](docs/handoff.md)
- [Architecture](docs/architecture.md)
- [AWS Emulator evaluation](docs/aws-emulator.md)
- [Security history](docs/security-history.md)
- [Roadmap](docs/roadmap.md)
- [Decision records](docs/decisions/)
- [Runbooks](docs/runbooks/)
- [Security](SECURITY.md)
- [Contributing](CONTRIBUTING.md)

## License

Apache-2.0. See [LICENSE](LICENSE).
