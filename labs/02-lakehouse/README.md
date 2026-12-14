# Lab 02 — Lakehouse

> **Implementation repository:** [dataops-lab-02-lakehouse](https://github.com/jonathangueedes/dataops-lab-02-lakehouse)

**Status:** planned

## Goal

Build a local lakehouse with MinIO, Iceberg, Trino, and dbt, including tests and documentation.

## Scope

- MinIO buckets for raw, staging, and curated data.
- Iceberg catalog backed by MinIO.
- Trino catalog and query validation.
- dbt project with staging and marts.
- dbt tests, sources, docs, and lineage.
- `dbt-trino` as the primary adapter.
- `dbt-duckdb` for fast local iteration.

## Deliverables

- MinIO and Iceberg/Trino manifests.
- A seed dataset in Parquet.
- A dbt project with models, tests, and docs.
- Make targets for `up`, `build`, `test`, and `docs`.
- A short design note on the table format and catalog choices.

## Acceptance criteria

- `dbt build` passes.
- `dbt docs generate` produces the documentation site.
- Trino can query the resulting Iceberg tables.
- A deliberate data quality failure is caught by a dbt test.
- The lab can be torn down and rebuilt from scratch.

## Out of scope

- Real AWS Athena or Glue.
- Production-scale data.
- Multi-user security and fine-grained access control.

## Notes

`dbt-athena` against the AWS Emulator is a separate compatibility experiment. It should not replace the Trino path for the main lakehouse lab.
