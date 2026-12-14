# Lab 01 — AWS API local

> **Implementation repository:** [dataops-lab-01-aws-api](https://github.com/jonathangueedes/dataops-lab-01-aws-api)

**Status:** planned

## Goal

Run the official AWS Emulator locally and validate the core AWS APIs used by the DataOps platform.

## Scope

- AWS Emulator running in Docker/minikube.
- Generated credentials and CA handling.
- S3 buckets and objects.
- SQS queues and messages.
- SNS topics and subscriptions.
- DynamoDB tables.
- Lambda invocation.
- Step Functions execution.
- Reproducible image build and pinned release.

## Deliverables

- Platform manifests for the emulator.
- A bootstrap script that creates the core resources.
- Smoke tests for each service.
- Documentation for endpoint, credentials, CA, and in-memory state.
- A note on what is intentionally out of scope.

## Acceptance criteria

- `aws sts get-caller-identity` returns the emulator account.
- A bucket, queue, topic, and table can be created and read back.
- Lambda can be invoked and returns a result.
- A Step Functions execution reaches a terminal state.
- Stopping and restarting the emulator produces a clean state.

## Out of scope

- IAM and bucket policy enforcement.
- Multi-account or multi-region isolation.
- Persistence.
- Real Spark or EMR compute.

## Notes

The AWS Emulator is in-memory and single-account. Pin a specific release; it changes frequently. It does not enforce IAM policies, so security tests belong in a real AWS sandbox.
