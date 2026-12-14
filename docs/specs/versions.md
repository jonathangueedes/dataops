# Version pinning policy

Do not use `latest` tags. Every implementation must record exact versions and the date pinned.

## Pinning rules

| Component | Rule | Starting point |
|---|---|---|
| AWS Emulator | Pin release, RPM URL, and image digest | Evaluated `v1.0.1230`; verify current release before pinning |
| Amazon Linux | Pin `amazonlinux:2023-minimal` digest | Record at build |
| Python | `3.12.x` with lockfile | `pyproject.toml` + lock |
| Airflow | `3.x` stable | Pin chart and image at implementation |
| Spark Operator | Stable | Pin chart at implementation |
| Spark | Stable | Pin image at implementation |
| MinIO | Stable | Pin image digest |
| Trino | Stable | Pin image digest |
| Iceberg catalog (Nessie or Lakekeeper) | Stable | Pin image digest |
| dbt-core / dbt-trino | Stable | `pyproject.toml` + lock |
| MCP SDK | Stable | `pyproject.toml` + lock |
| GitHub Actions | Tagged major versions | `actions/checkout@v4`, `actions/setup-python@v5` |

## Required record

After choosing versions, update this file with:

- exact version/tag/digest;
- date pinned;
- source (release page, chart, registry);
- reason if a version was rejected.

Do not let versions drift silently between labs. If a shared component changes version, update all affected labs in the same PR.
