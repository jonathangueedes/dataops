# Implementation specifications

These specs describe **what to build**, not code. They are intended for an implementation harness or another LLM.

## Read first

1. `AGENTS.md`
2. `docs/handoff.md`
3. `docs/architecture.md`
4. `docs/aws-emulator.md`
5. The lab's `SPEC.md`

Do not implement before reading these documents.

## Cross-cutting rules

- **No real AWS credentials, production data, or secrets.**
- **Control plane vs data plane:** AWS Emulator for APIs; MinIO/Trino/Iceberg/Spark for real storage and compute.
- **Pin everything:** release, image digest, chart version, Python lockfile. Do not use `latest`.
- **Reproducible lifecycle:** every lab must support `make up`, `make test`, `make down`, and a teardown/rebuild verification.
- **Small PRs:** one lab or one platform concern per change. Use Conventional Commits.
- **ADRs:** record any decision that changes architecture or tool choice.
- **Update docs:** after implementation, update the lab README status and `docs/handoff.md`.

## Shared acceptance pattern

Each lab must prove:

1. `make up` creates the environment.
2. `make test` passes smoke tests.
3. `make down` removes resources.
4. A rebuild from scratch reproduces the expected result.
5. A documented negative case fails as expected.
6. No secrets are committed.

## Lab specs

| Lab | Spec |
|---|---|
| 01 — AWS API local | [`dataops-lab-01-aws-api/SPEC.md`](https://github.com/jonathangueedes/dataops-lab-01-aws-api/blob/main/SPEC.md) |
| 02 — Lakehouse | [`dataops-lab-02-lakehouse/SPEC.md`](https://github.com/jonathangueedes/dataops-lab-02-lakehouse/blob/main/SPEC.md) |
| 03 — Spark / EMR local | [`dataops-lab-03-spark-emr/SPEC.md`](https://github.com/jonathangueedes/dataops-lab-03-spark-emr/blob/main/SPEC.md) |
| 04 — Airflow | [`dataops-lab-04-airflow/SPEC.md`](https://github.com/jonathangueedes/dataops-lab-04-airflow/blob/main/SPEC.md) |
| 05 — MCP agents | [`dataops-lab-05-mcp-agents/SPEC.md`](https://github.com/jonathangueedes/dataops-lab-05-mcp-agents/blob/main/SPEC.md) |

## Versioning

See [`versions.md`](versions.md) for pinning rules and starting versions.
