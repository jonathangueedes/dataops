# Security Policy

## Scope

This repository contains local labs. It must not contain production data, real AWS credentials, or customer information.

## Reporting a vulnerability

Please use GitHub's **private vulnerability reporting** on this repository:

1. Open the **Security** tab.
2. Select **Report a vulnerability**.
3. Include the affected lab, reproduction steps, and impact.

Do not open a public issue for a security problem.

## Secrets

- Never commit `.env`, credentials, private keys, tokens, or Terraform state.
- Use environment variables or a secret manager. For Kubernetes, use Sealed Secrets or SOPS.
- Secret scanning and push protection are enabled on this repository.
- If a secret is exposed, revoke it first, then remove it from the repository and history.

## AWS Emulator limitations

The AWS Emulator is a local testing tool. It does **not** evaluate IAM policies, bucket policies, or KMS policies like AWS. Do not use it to test security controls. Use a real AWS account in a sandbox for security validation.

## Dependencies

- Pin versions and commit lockfiles.
- Enable Dependabot and review security updates.
- Run container and dependency scans in CI when the first service is added.

## Supported versions

The repository is in the foundation phase and has no released versions yet.
