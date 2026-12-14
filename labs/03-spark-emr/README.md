# Lab 03 — Spark / EMR local

> **Implementation repository:** [dataops-lab-03-spark-emr](https://github.com/jonathangueedes/dataops-lab-03-spark-emr)

**Status:** planned

## Goal

Run real Spark jobs on Kubernetes and compare them with the AWS Emulator's EMR API behavior.

## Scope

- Spark Operator on minikube.
- A PySpark job that reads and writes Iceberg/Parquet in MinIO.
- Spark S3A configuration for MinIO.
- EMR API lifecycle tests against the AWS Emulator:
  - `RunJobFlow`
  - `AddJobFlowSteps`
  - `DescribeCluster`
  - `TerminateJobFlows`
- A clear separation between real compute and API emulation.

## Deliverables

- Spark Operator manifests.
- A sample PySpark job.
- A smoke test that verifies output in MinIO.
- EMR API test scripts.
- Documentation of the emulator's Spark limitations.

## Acceptance criteria

- The PySpark job completes on Kubernetes and writes output to MinIO.
- The output is queryable through Trino.
- EMR API calls return the expected lifecycle states in the emulator.
- The lab documents which path is "real compute" and which is "API fidelity".

## Out of scope

- Real EMR on EC2 or EMR on EKS.
- Scala/JAR Spark jobs in the emulator.
- Streaming and MLlib.
- Performance tuning at scale.

## Notes

The AWS Emulator's Spark engine is an in-process Python engine, not a distributed cluster. Only Python applications stored in the emulator's S3 are executed. For real Spark, use Kubernetes.
