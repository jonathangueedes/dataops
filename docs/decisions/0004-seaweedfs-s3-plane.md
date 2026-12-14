# 0004 — SeaweedFS replaces MinIO as the S3 data plane

- Status: accepted
- Date: 2026-12-14

## Context

Lab 02's specification chose MinIO as the S3-compatible data plane. During implementation,
MinIO's official Docker images and download endpoints were unavailable (Docker Hub/Quay 404,
`dl.min.io` 410). Additionally, the workstation's firewalld blocks Docker user-defined bridges
for container-to-container traffic and pod-to-host traffic.

## Decision

- Use **SeaweedFS** as the S3-compatible store in labs 02 and 03.
- Keep **Nessie + PostgreSQL** as the Iceberg REST catalog in lab 02.
- Use `network_mode: host` for lab 02's Compose stack and localhost endpoints.
- Use an in-cluster SeaweedFS Service plus host verification through `kubectl port-forward` in lab 03.
- Use a local DuckDB/Parquet data plane in lab 04 because pod-to-host traffic is blocked.

## Consequences

- The S3 API contract and lab architecture remain unchanged; only the S3 vendor differs.
- Lab 04 does not orchestrate the Trino/Spark stack from labs 02/03; that is a documented follow-up.
- Host networking is a local-only constraint; on a workstation without firewalld restrictions,
  service names can be used.
- MinIO can be restored if official images become available again.

## Revisit

When MinIO images are published again or the firewall is configured to allow Docker bridges.
