# Roadmap

The order is intentional: each lab adds one layer and reuses the previous one.

> **Current focus:** all five labs are implemented. Next: observability and CI/CD (phase 6), plus replacing the DuckDB stand-in in lab 04 with the in-cluster Trino/Spark stack when firewall rules allow.

| Phase | Lab | Outcome | Status |
|---|---|---|---|
| 0 | Foundation | Repository structure, checks, ADRs, CI | ✅ |
| 1 | [01 — AWS API local](../labs/01-aws-api/) | AWS Emulator running with smoke tests for core APIs | Implemented |
| 2 | [02 — Lakehouse](../labs/02-lakehouse/) | MinIO + Iceberg + Trino + dbt with tests and docs | Implemented (SeaweedFS, ADR 0004) |
| 3 | [03 — Spark / EMR local](../labs/03-spark-emr/) | Spark on Kubernetes + EMR API lifecycle tests | Implemented |
| 4 | [04 — Airflow](../labs/04-airflow/) | End-to-end DAG with backfill and quality gates | Implemented (DuckDB data plane) |
| 5 | [05 — MCP agents](../labs/05-mcp-agents/) | MCP servers and a read-first multi-agent workflow | Implemented |
| 6 | Observability and CI/CD | Lineage, metrics, dashboards, image scans, SBOM | Planned / partial |

## Phase details

### Phase 0 — Foundation

- Repository layout, Makefile, structure checks.
- Architecture and ADRs.
- Security policy and contribution guide.
- CI and secret scanning.

### Phase 1 — AWS API local

- Pin an AWS Emulator release and build a reproducible image.
- Run S3, SQS, SNS, DynamoDB, Lambda, and Step Functions smoke tests.
- Document generated credentials, CA handling, and in-memory state.
- Explicitly mark IAM/policy testing as out of scope.

### Phase 2 — Lakehouse

- MinIO buckets and an Iceberg REST catalog.
- Trino catalog and query validation.
- dbt project with staging and marts, tests, and docs.
- Decide `dbt-trino` as primary; keep `dbt-duckdb` for fast local runs.

### Phase 3 — Spark / EMR local

- Spark Operator and a PySpark job writing Iceberg/Parquet to MinIO.
- Airflow integration in phase 4.
- EMR API lifecycle tests against the AWS Emulator.
- Document that the emulator's Spark is not distributed.

### Phase 4 — Airflow

- Airflow on minikube with KubernetesExecutor.
- DAG: ingest → Spark → dbt → quality gate.
- Backfill, retries, SLA, and lineage.
- Runbook for failed DAG triage.

### Phase 5 — MCP agents

- MCP servers for S3/emulator, dbt, Airflow, Kubernetes, and Git.
- Read-only tools first; write actions require approval.
- Agent use cases: pipeline copilot, incident triage, dbt model review.
- Evaluation harness for tool selection and safety.

### Phase 6 — Observability and CI/CD

- OpenLineage/Marquez or an equivalent lineage backend.
- Prometheus and Grafana dashboards.
- CI: lint, tests, image build, Trivy/SBOM, secret scanning.
- Environment promotion: local → minikube → AWS sandbox.
