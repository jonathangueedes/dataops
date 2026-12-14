# Lab 04 — Airflow

> **Implementation repository:** [dataops-lab-04-airflow](https://github.com/jonathangueedes/dataops-lab-04-airflow)

**Status:** planned

## Goal

Orchestrate the full local pipeline with Airflow: ingest, Spark, dbt, and a quality gate.

## Scope

- Airflow on minikube with KubernetesExecutor.
- DAGs for ingestion, Spark, dbt, and quality checks.
- Backfill, retries, SLA, and alerting.
- OpenLineage integration.
- Runbook for failed DAG triage.

## Deliverables

- Airflow Helm values and manifests.
- A DAG that runs the end-to-end pipeline.
- A backfill example.
- A quality gate that blocks downstream models.
- A runbook and an incident simulation.

## Acceptance criteria

- The DAG succeeds end to end.
- A backfill produces the expected partitions.
- A failed dbt test blocks downstream tasks.
- Lineage is visible for the pipeline.
- The runbook can be followed by someone new to the lab.

## Out of scope

- Managed Airflow (MWAA).
- Multi-team Airflow security and RBAC.
- Production-scale scheduling.

## Notes

Keep the control plane (AWS Emulator) and data plane (Spark/MinIO/Trino) separate. Airflow orchestrates both but does not replace either.
