# 0001 — Monorepo for the DataOps platform

- Status: accepted
- Date: 2026-12-14

## Context

The platform is starting from scratch. The labs share infrastructure, conventions, and tooling: Docker, minikube, dbt, Airflow, Spark, and MCP. Splitting them into separate repositories now would duplicate setup and make cross-lab changes harder.

## Decision

Use a single public monorepo, `jonathangueedes/dataops`, with clear top-level boundaries:

- `platform/` for shared infrastructure.
- `labs/` for independent, runnable labs.
- `shared/` for reusable dbt packages, Python utilities, and schemas.
- `docs/` for architecture, ADRs, and runbooks.

## Alternatives

- **One repository per lab.** Better isolation, but duplicated CI and platform code at a stage where the design is still moving.
- **One infrastructure repository and one labs repository.** Reasonable later, but premature now.

## Consequences

Easier cross-lab refactoring and a single portfolio entry point. The repository can be split later if a lab grows into a product or needs a separate release cadence.

Revisit when a lab needs independent versioning, access control, or deployment cadence.
