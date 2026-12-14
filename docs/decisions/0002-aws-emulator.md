# 0002 — AWS Emulator as the primary AWS API emulator

- Status: accepted
- Date: 2026-12-14

## Context

The labs need AWS APIs without a cloud account. The main options are LocalStack and the official AWS Emulator.

The AWS Emulator provides broad API coverage, is free and official, and has high control-plane fidelity. It is also new, in-memory, single-account/single-region, does not enforce IAM policies, and its Spark engine is a limited in-process Python engine. LocalStack is more mature and stronger for IaC, persistence, and some data-plane behavior, but advanced services are paid.

## Decision

Use the AWS Emulator as the primary AWS API emulator, pinned to a specific release. Do not use it as a real Spark/EMR cluster, a security test environment, or the primary S3 data plane.

Use MinIO for object storage and Spark on Kubernetes for real compute. Keep LocalStack as an optional secondary tool for IaC, IAM, persistence, or services where the emulator is insufficient.

## Alternatives

- **LocalStack only.** Mature, but the Pro paywall and service gaps limit the labs.
- **AWS Emulator only.** Would force the data plane into an API emulator, which is not its purpose.
- **Real AWS only.** Not local-first and not free.

## Consequences

The platform gets a free, official control plane with broad coverage. It must handle generated credentials/CA per run, in-memory state, and version pinning. Some AWS-specific SQL and Iceberg behavior will be tested against Trino or real AWS instead of the emulator.

Revisit if the emulator adds persistence and stronger data-plane fidelity, or if a lab requires IAM enforcement or IaC parity.

## Detailed evaluation

See [`docs/aws-emulator.md`](../aws-emulator.md) for fidelity scores, compute limitations, operational rules, and open issues.
