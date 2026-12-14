# AWS Emulator — evaluation and operational guide

Last updated: **2026-12-14**.

This document records why the project uses the official AWS Emulator, what it can and cannot do, and how to run it without creating false confidence.

## Verdict

Use the AWS Emulator as the **primary AWS API control plane** for the labs. Do **not** use it as a real Spark/EMR cluster, a security test environment, or the primary S3 data plane.

- Control plane: AWS Emulator.
- Data plane: MinIO + Trino + Iceberg + Spark on Kubernetes.
- LocalStack: optional secondary tool for IaC, IAM, persistence, or service gaps.

## What it is

- Official AWS project: <https://github.com/aws/aws-emulator>
- Written in Rust, licensed CC0-1.0.
- Launched 2026-09-11; active development, multiple releases per day.
- 10.9k stars, 611 forks, 746 open issues at evaluation time.
- 462 service crates, one per AWS service, driven by Smithy models.
- Local process or Docker; embedded mode for Rust tests.
- In-memory state; one account (`000000000000`) and one region per emulator process.
- HTTPS with SigV4; generated access key and CA per start.
- No official prebuilt Docker image. Build from the official RPM.
- Telemetry is enabled by default; disable it with `EMULATOR_TELEMETRY=off` or `--telemetry off`.

## Fidelity

Fidelity is published per release in the `scores.json.gz` asset. The numbers below are from release `v1.0.1230` (2026-12-14) and are approximate: they count every fidelity unit in which the service appears.

| Service | Pass rate | Notes |
|---|---:|---|
| Athena | 96% | Real SQLite/rusqlite engine plus Trino function emulation |
| Glue | 85% | Catalog and Python jobs; no Scala/JAR |
| EMR | 89% | Control plane + limited Python Spark steps |
| EMR Serverless | 88% | Python job execution; limited engine |
| S3 | 90% | Control plane strong; data plane gaps |
| Lambda | 86% | Runtime gaps remain |
| Step Functions | 95% | Good |
| SQS | 92% | Good |
| SNS | 94% | Good |
| DynamoDB | 95% | Good |
| Kinesis | 93% | Good |
| Firehose | 96% | Good |
| KMS | 95% | Good |
| MWAA | 97% | Control plane |
| Redshift | 86% | Query protocol gaps |
| CloudFormation | **36%** | Do not use for IaC parity |
| IAM | 88% | Policies are **not** enforced like AWS |

The emulator matches AWS most closely on **control-plane** APIs. Data-plane fidelity and IaC support vary by service.

## Compute reality

This is the most important section for the DataOps labs.

### Athena

Athena is backed by a real SQL engine in the emulator: `rusqlite`/SQLite with Trino/Athena function emulation. Basic `dbt-athena` models can run, but:

- The dialect is SQLite + emulated functions, not Trino.
- Iceberg and table-swap operations have open gaps.
- Known issues:
  - #490 — `GetTable` with `IncludeStatusDetails` returns 501 and blocks Iceberg operations from Glue 6.0.
  - #850 — `to_utf8` is not supported.
  - #851 — `sequence()` is not supported.
  - #852 — `ALTER TABLE ... RENAME` on Iceberg fails (dbt-athena table swap).

Use `dbt-trino` + real Trino for the main lakehouse lab. Keep `dbt-athena` as an optional compatibility experiment.

### Glue

Glue jobs run **Python scripts** stored in the emulator's S3, in an embedded Python interpreter.

- `boto3` calls from the script reach the emulator.
- No Scala/JAR jobs, no real Spark, no Glue worker fleet.
- Good for testing job wiring and Python logic; not for Spark performance or distributed behavior.

### EMR

EMR has a high-fidelity control plane (`RunJobFlow`, `AddJobFlowSteps`, `DescribeCluster`, `TerminateJobFlows`) and can run Python Spark applications from S3 in an in-process engine.

- The engine is a PySpark-compatible Python implementation over lists: RDDs, DataFrames, SQL, Parquet, and an S3 filesystem through boto3.
- It is **not distributed Spark**.
- It does **not** run JAR/Scala applications, streaming, or MLlib.
- `spark-submit --version` is emulated; the actual submission path is the emulator's own Python runner.

Use **Spark on Kubernetes** for real Spark. Use EMR API tests in the emulator for Airflow integration and control-plane behavior.

### S3

- S3 control plane is strong.
- The emulator's own PySpark filesystem uses boto3 and works with its object store.
- Real Spark/Hadoop S3A has a known issue: #491 (`ListObjectsV2` with `OptionalObjectAttributes=RestoreStatus` returns 501).
- Use **MinIO** for real Spark, Trino, Iceberg, and dbt data.

## Security model

- IAM, bucket policies, and KMS policies are **not** enforced like AWS. The documentation explicitly says not to use the emulator for security testing.
- The emulator generates credentials and a CA on startup. They are valid only for that run.
- Default bind is `127.0.0.1:9297`. In Docker, publish only to `127.0.0.1`.
- Keep real credentials out of the environment when running tests.
- Do not put real data in the emulator.
- Keep the emulator private; resource endpoints may not require SigV4.

## Running it in containers and minikube

There is no official prebuilt image. Build one from the pinned RPM:

```dockerfile
FROM public.ecr.aws/amazonlinux/amazonlinux:2023-minimal
ADD https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-x86_64.rpm /tmp/aws-emulator.rpm
RUN rpm -i /tmp/aws-emulator.rpm && rm /tmp/aws-emulator.rpm \
    && mkdir -p /home/emulator && chown 1000 /home/emulator
USER 1000
ENV HOME=/home/emulator EMULATOR_BIND_ADDRESS=0.0.0.0
ENTRYPOINT ["aws-emulator"]
```

For reproducibility, replace `LTS/latest` with a versioned package and pin the image digest.

Client environment:

```bash
export AWS_ENDPOINT_URL=https://aws-emulator:9297
export AWS_CA_BUNDLE=/home/emulator/.aws/emulator/9297/ca.pem
export AWS_SHARED_CREDENTIALS_FILE=/home/emulator/.aws/emulator/9297/emulator_credentials
export AWS_CONFIG_FILE=/home/emulator/.aws/emulator/9297/config
export AWS_DISABLE_HOST_PREFIX_INJECTION=true
export AWS_EC2_METADATA_DISABLED=true
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1
```

Notes:

- The CA and credentials change on each start. Mount a shared volume and make clients read the current files.
- In Kubernetes, use a shared PVC or a sidecar/init container to copy the files into the client pods.
- The emulator is in-memory. Seed resources after every start.
- Use a fixed port; `-p 0` is not supported in Docker.
- Do not expose the emulator to the internet.
- Set `EMULATOR_TELEMETRY=off`.

## LocalStack comparison

| Criterion | AWS Emulator | LocalStack |
|---|---|---|
| Official AWS | Yes | No |
| Cost | Free, no Pro tier | Pro required for Glue/Athena/EMR and other advanced services |
| API coverage | Very broad (462 services) | Broad, with paywall |
| Control-plane fidelity | High | High |
| Data-plane fidelity | Varies; Spark is limited | Better in several services |
| Persistence | No | Yes |
| IaC (CloudFormation/CDK/Terraform) | CloudFormation ~36% | Stronger |
| IAM policy enforcement | No | Pro |
| Maturity | 3 months, 746 issues | Years |
| Docker/minikube | Build image, TLS, generated credentials | Prebuilt image, simple endpoint |
| Embedded tests | Rust only | No |

Decision: use the AWS Emulator as the primary API emulator; keep LocalStack optional for IaC, IAM, persistence, or service gaps.

## Rules for the labs

1. Pin the emulator release and image digest.
2. Disable telemetry.
3. Never use real AWS credentials.
4. Do not test IAM or policy security against the emulator.
5. Use MinIO for real S3 data-plane workloads.
6. Use Spark on Kubernetes for real Spark.
7. Use EMR/Glue APIs in the emulator for control-plane and Airflow integration tests.
8. Treat the Athena SQL dialect as SQLite-plus-emulation, not Trino.
9. Check the release fidelity scores and open issues before relying on a service.
10. Document any emulator-specific workaround in the lab README.

## References

- Repository: <https://github.com/aws/aws-emulator>
- User guide: <https://docs.aws.amazon.com/emulator/latest/userguide/what-is-service.html>
- Fidelity: <https://docs.aws.amazon.com/emulator/latest/userguide/fidelity.html>
- Docker: <https://docs.aws.amazon.com/emulator/latest/userguide/getting-started-docker.html>
- SDK setup: <https://docs.aws.amazon.com/emulator/latest/userguide/point-sdk-to-emulator.html>
- Security: <https://docs.aws.amazon.com/emulator/latest/userguide/security.html>
- Evaluation suite: <https://github.com/aws/aws-emulator-evaluation-suite>
