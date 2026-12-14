# 0003 — Separate control plane from data plane

- Status: accepted
- Date: 2026-12-14

## Context

API emulators are good at control-plane behavior: creating, listing, and describing resources. They are not distributed compute engines. Treating an emulator's Spark or SQL behavior as production-like leads to false confidence and fragile labs.

## Decision

Design every lab with two explicit layers:

- **Control plane:** AWS Emulator for AWS APIs.
- **Data plane:** MinIO for storage, Trino for SQL, Iceberg for tables, Spark on Kubernetes for distributed compute.

Airflow and dbt sit above both layers. MCP agents access both through scoped tools.

## Alternatives

- **Single emulator for everything.** Simpler to start, but misleading for Spark and lakehouse workloads.
- **Real AWS for everything.** Not local-first and not free.

## Consequences

The architecture is more realistic and teaches the boundary explicitly. It requires more components and more local resources, so labs use separate minikube profiles or Compose stacks.

Revisit if a single tool provides high-fidelity control plane and real distributed data plane locally.
