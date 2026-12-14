# AGENTS.md

This file is the entry point for AI coding agents and LLM harnesses working on this project.

## Read order

1. `AGENTS.md` (this file)
2. `docs/handoff.md` — current state, repo inventory, open questions, next task
3. `docs/architecture.md` — system design and boundaries
4. `docs/aws-emulator.md` — detailed evaluation and operational rules for the AWS Emulator
5. `docs/security-history.md` — cleanup history and pending credential actions
6. `docs/decisions/` — accepted ADRs
7. `docs/roadmap.md` — phased plan
8. The relevant `labs/<lab>/README.md` and the matching `dataops-lab-*` repository, including its `SPEC.md`

## Project

`dataops` is the umbrella repository for a local-first DataOps platform and a set of hands-on labs. The platform emulates AWS APIs locally, runs a real lakehouse data plane, orchestrates pipelines with Airflow, and exposes tools to multi-agent systems through MCP.

The current phase is **foundation/shell**. The repositories contain structure, documentation, and lab charters. No lab is implemented yet.

## Repository map

| Repository | Purpose | State |
|---|---|---|
| [`dataops`](https://github.com/jonathangueedes/dataops) | Umbrella: architecture, roadmap, ADRs, platform, docs | Foundation |
| [`dataops-lab-01-aws-api`](https://github.com/jonathangueedes/dataops-lab-01-aws-api) | Local AWS APIs with the official AWS Emulator | Shell |
| [`dataops-lab-02-lakehouse`](https://github.com/jonathangueedes/dataops-lab-02-lakehouse) | MinIO + Iceberg + Trino + dbt | Shell |
| [`dataops-lab-03-spark-emr`](https://github.com/jonathangueedes/dataops-lab-03-spark-emr) | Spark on Kubernetes + EMR API emulation | Shell |
| [`dataops-lab-04-airflow`](https://github.com/jonathangueedes/dataops-lab-04-airflow) | Airflow orchestration and quality gates | Shell |
| [`dataops-lab-05-mcp-agents`](https://github.com/jonathangueedes/dataops-lab-05-mcp-agents) | MCP servers and multi-agent DataOps | Shell |

Unrelated repositories that must not be touched:

- `personal` — private; may contain client and IaC data.
- `mackenzie-dashboard` — public, active dashboard project.

## Non-negotiable rules

- **No real AWS resources.** Labs run locally. Use the AWS Emulator, MinIO, Trino, and Spark on Kubernetes.
- **No secrets, real credentials, customer data, or production data** in commits, issues, or logs.
- **Do not make `personal` public.**
- **Do not delete or rewrite `mackenzie-dashboard`.**
- **Keep the control plane and data plane separate.** The AWS Emulator is not a real Spark/EMR cluster.
- **Pin versions.** Pin the AWS Emulator release, image tags, chart versions, Python dependencies, and dbt packages.
- **Update docs and ADRs** when a decision changes. The handoff file must reflect the current state.
- **Use Conventional Commits** and keep changes scoped to one lab or platform concern.

## Local commands

```bash
make test    # validate repository structure
make lint    # trailing whitespace, structure, YAML
make yaml    # validate YAML files (requires PyYAML)
```

In the umbrella repository, CI runs structure, lint, and a full-history gitleaks scan.

## Current next task

Implement **Lab 01 — AWS API local** in `dataops-lab-01-aws-api`:

1. Build and pin an AWS Emulator image.
2. Add Docker Compose and minikube manifests.
3. Handle the generated CA and credentials volume.
4. Add bootstrap and smoke-test scripts.
5. Document the in-memory state and the IAM/policy limitation.
6. Update the umbrella roadmap and handoff when done.

## Known traps

- The AWS Emulator is in-memory, single-account, single-region, and does not enforce IAM policies.
- It has no official prebuilt Docker image; build one from the pinned RPM.
- It uses HTTPS with a CA and credentials generated on every start.
- Its Spark engine is an in-process Python engine, not distributed Spark. Do not use it for real Spark/EMR work.
- `dbt-athena` has known gaps against the emulator (Iceberg, table swap, missing functions).
- `CloudFormation` fidelity is low; use LocalStack or real AWS for IaC tests.
- `personal` has no GitHub secret scanning (private repo without GHAS). Use local `gitleaks`.

## Source of truth

- Architecture: `docs/architecture.md`
- State and handoff: `docs/handoff.md`
- AWS Emulator: `docs/aws-emulator.md`
- Security history: `docs/security-history.md`
- Decisions: `docs/decisions/`
- Roadmap: `docs/roadmap.md`
