# Handoff — current state

Last updated: **2026-12-17**.

This document is the detailed handoff for the next human or LLM harness. It records what exists, what was decided, what was cleaned up, and what to do next.

## 1. Current state in one paragraph

The account was cleaned up and a new professional structure was created. The umbrella repository `dataops` contains the architecture, roadmap, ADRs, platform, and documentation. All five lab repositories are implemented with READMEs, Mermaid diagrams, runnable stacks/scripts, tests, and documentation. Lab 01 now also includes an event-driven reference ETL pipeline (S3 landing → SQS → Lambda → Step Functions → DynamoDB catalog + S3 bronze Parquet + SNS notifications) and the StackPort web console at `http://127.0.0.1:8088` (Compose and minikube), covered by 13 passing tests. CI/Lint/Security pass on every repository with workflows.

## Documentation map

- Current review status and pending Lab 04 fixes: [`docs/next-steps.md`](next-steps.md).

## 2. Repository inventory

| Repository | Visibility | Purpose | Local path |
|---|---|---|---|
| `dataops` | Public | Umbrella, architecture, ADRs, platform, CI | `/home/jonathan/workspace/github_pesoal/dataops` |
| `dataops-lab-01-aws-api` | Public | AWS Emulator shell | `/home/jonathan/workspace/github_pesoal/labs/dataops-lab-01-aws-api` |
| `dataops-lab-02-lakehouse` | Public | MinIO + Iceberg + Trino + dbt shell | `/home/jonathan/workspace/github_pesoal/labs/dataops-lab-02-lakehouse` |
| `dataops-lab-03-spark-emr` | Public | Spark on K8s + EMR API shell | `/home/jonathan/workspace/github_pesoal/labs/dataops-lab-03-spark-emr` |
| `dataops-lab-04-airflow` | Public | Airflow orchestration shell | `/home/jonathan/workspace/github_pesoal/labs/dataops-lab-04-airflow` |
| `dataops-lab-05-mcp-agents` | Public | MCP + multi-agent shell | `/home/jonathan/workspace/github_pesoal/labs/dataops-lab-05-mcp-agents` |
| `personal` | Private | Personal/work repository; may contain client and IaC data | `/home/jonathan/workspace/github_pesoal/repos/personal` |
| `mackenzie-dashboard` | Public | Active dashboard project, unrelated to DataOps | `/home/jonathan/workspace/github_pesoal/repos/mackenzie-dashboard` |

The old college repositories were deleted. Local clones may still exist under `repos/`, but they are not part of the new structure. Backups from the cleanup are in `/tmp/opencode/backups/final/` (temporary; may be lost on reboot).

## 3. What exists in the umbrella

- `README.md` — project overview, Mermaid architecture, lab index, principles.
- `AGENTS.md` — agent entry point and rules.
- `docs/architecture.md` — logical architecture, components, ports, security model.
- `docs/roadmap.md` — phased plan from foundation to observability.
- `docs/aws-emulator.md` — detailed evaluation of the official AWS Emulator.
- `docs/security-history.md` — cleanup and pending credential actions.
- `docs/decisions/` — ADRs:
  - `0001-monorepo.md`
  - `0002-aws-emulator.md`
  - `0003-control-data-plane.md`
- `docs/runbooks/README.md` — runbook index and template.
- `labs/` — five lab charters with links to the implementation repositories.
- `platform/` — Compose, minikube, Helm, and scripts placeholders.
- `shared/` — dbt, Python, and schema placeholders.
- `scripts/` — structure, lint, and YAML validation.
- `.github/workflows/` — CI, Lint, and Security (gitleaks full history).
- `Makefile` — `help`, `test`, `lint`, `yaml`, `fmt`, `up`, `down`.

## 4. What exists in each lab repository

Every lab repository contains:

- `README.md` with a lab-specific Mermaid architecture diagram, scope, layout, acceptance criteria, out-of-scope list, and links back to the umbrella.
- `AGENTS.md` with local agent instructions and links to the umbrella context.
- `SPEC.md` with the implementation specification: file layout, runtime contract, tasks, tests, and definition of done.
- `LICENSE` (Apache-2.0).
- `.gitignore`.
- `Makefile` with `up`, `down`, `test`, and `lint` placeholders.
- `.env.example` with empty or placeholder values.
- Skeleton directories with `.gitkeep`.

No service manifests, DAGs, dbt models, Spark jobs, or MCP servers exist yet.

## 4b. Lab implementation status

| Lab | State | Key adaptation |
|---|---|---|
| 01 — AWS API local | Implemented; 13 tests pass | Compose + minikube; emulator 1.0.1233; event-driven S3→SQS→Lambda→SFN ETL; bronze Parquet; StackPort 0.4.16 console |
| 02 — Lakehouse | Implemented; 6 tests pass | SeaweedFS replaces MinIO (ADR 0004), host networking |
| 03 — Spark / EMR local | Implemented; 2 tests pass | Spark Operator 2.6.1; EMR API emulator; no Trino query of output |
| 04 — Airflow | Implemented; 3 tests pass | Airflow 3.2.2; DuckDB data plane due firewall |
| 05 — MCP agents | Implemented; 11 tests/evals pass | MCP SDK 2.3.0; offline stubs; read-only tools |

See each lab's README and SPEC for details.

## 5. Architecture decision summary

- **Control plane:** official AWS Emulator for AWS APIs.
- **Data plane:** MinIO for S3-compatible storage, Trino for SQL, Iceberg for tables, Spark on Kubernetes for distributed compute.
- **Orchestration:** Airflow on minikube with KubernetesExecutor.
- **Transformations:** dbt-trino as the primary adapter; dbt-duckdb for fast local iteration; dbt-athena only as an experimental compatibility lab.
- **Agents:** MCP gateway with read-only tools first and human approval for writes.
- **Observability:** OpenLineage, Prometheus, and Grafana as later-phase deliverables.
- **LocalStack:** optional secondary tool for IaC, IAM, persistence, or services where the emulator is insufficient. It is not the primary data plane.

See `docs/architecture.md` and the ADRs for the reasoning.

## 6. AWS Emulator evaluation summary

The official AWS Emulator is a strong, free control-plane emulator, but it is not a drop-in replacement for LocalStack in every dimension and not a real Spark/EMR cluster.

Key facts:

- Official AWS project, Rust, CC0, launched 2026-09-11, 10.9k stars, 746 open issues, multiple updates per day.
- 462 service crates, including S3, Glue, Athena, EMR, EMR Serverless, Lambda, Step Functions, SQS, SNS, DynamoDB, Kinesis, Firehose, Redshift, MWAA.
- In-memory; one account and one region; no persistence; resources disappear on stop.
- Does **not** enforce IAM, bucket, or KMS policies. Do not use it for security testing.
- HTTPS with SigV4; credentials and CA are generated on every start.
- No official prebuilt Docker image; build from the pinned RPM.
- Telemetry is on by default; disable it.

Fidelity from release `v1.0.1230` (approximate, computed from `scores.json`):

| Service | Pass rate |
|---|---:|
| Athena | 96% |
| Glue | 85% |
| EMR | 89% |
| S3 | 90% |
| Lambda | 86% |
| Step Functions | 95% |
| SQS | 92% |
| SNS | 94% |
| DynamoDB | 95% |
| Kinesis | 93% |
| Firehose | 96% |
| KMS | 95% |
| MWAA | 97% |
| Redshift | 86% |
| **CloudFormation** | **36%** |
| IAM | 88% (not enforced) |

Compute reality:

- Athena is a real SQLite/rusqlite engine with Trino function emulation. Basic dbt-athena works; Iceberg, table swap, and several functions have open gaps.
- Glue jobs run Python scripts from S3 in an embedded Python interpreter. No Scala/JAR or real Spark.
- EMR runs Python Spark applications from S3 in an in-process PySpark-like engine. It is not distributed Spark and does not run JAR/Scala, streaming, or MLlib.
- S3 data-plane issue #491 can break Hadoop S3A; use MinIO for real Spark.

See `docs/aws-emulator.md` for the full evaluation, operational rules, and open issues.

## 7. Security history and pending actions

The account cleanup and secret rotation are documented in `docs/security-history.md`. The critical points for the next harness:

- Do not reuse any credential from the old repositories.
- The old AWS access key is invalid (verified).
- The old MongoDB cluster does not resolve (considered dead).
- The **NewsAPI key was still active** at cleanup time. The owner must revoke it in the NewsAPI dashboard.
- The Redshift, Graylog, and SQL Server credentials require rotation if those environments still exist.
- History was rewritten and force-pushed on the old repositories; deleted repositories may be restorable on GitHub for about 90 days.
- The local `gh` token has the `delete_repo` scope from the cleanup. Treat it as powerful.

## 8. Open questions

- **Hardware:** CPU/RAM available for minikube were not confirmed. Validate before starting Lab 03 (Spark) or Lab 04 (Airflow).
- **LocalStack:** Community vs. Pro was not decided. The current plan does not require it.
- **MCP framework:** LangGraph is the leading candidate, but not confirmed.
- **Airflow version:** not pinned yet; decide when Lab 04 starts.
- **AWS Emulator version:** `v1.0.1230` was the latest evaluated release. Pin a specific release when Lab 01 starts.
- **Ports:** the planned ports are illustrative; adjust when the manifests are written.

## 9. Next task — resume Lab 04

Review findings, blockers, and pending fixes are documented in
[`docs/next-steps.md`](next-steps.md). Lab 04 fixes are WIP locally (not committed):
the scheduler crashes with `DetachedInstanceError` in `adopt_or_reset_orphaned_tasks`,
and the backfill/trigger and quality-gate tests need to pass before committing.

Lab 01 is complete, including the event-driven ETL reference flow
(`scripts/bootstrap_etl.py`, `lambdas/`, `tests/test_etl_flow.py`) and the StackPort
web console (`http://127.0.0.1:8088`, `tests/test_console.py`, rationale in
`labs/dataops-lab-01-aws-api/docs/console.md`).

## 10. Verification commands

```bash
# Umbrella
cd /home/jonathan/workspace/github_pesoal/dataops
make test
make lint
/usr/bin/env python3 scripts/validate-yaml.py

# Lab shell
cd /home/jonathan/workspace/github_pesoal/labs/dataops-lab-01-aws-api
make test
git status
```

GitHub state:

```bash
gh repo view jonathangueedes/dataops
gh repo list jonathangueedes --limit 20
gh run list -R jonathangueedes/dataops --limit 5
```

## 11. Do-not-do list

- Do not add real AWS credentials or call real AWS from labs.
- Do not make `personal` public.
- Do not delete `mackenzie-dashboard`.
- Do not use the emulator's EMR/Glue as a real Spark cluster.
- Do not rely on the emulator for IAM or CloudFormation tests.
- Do not commit `.env`, `*.pem`, `*.key`, Terraform state, or generated credentials.
- Do not change the control-plane/data-plane split without a new ADR.
