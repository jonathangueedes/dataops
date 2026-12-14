# Security history and cleanup record

Last updated: **2026-12-14**.

This document records the cleanup of the old repositories, the secrets that were exposed, their rotation status, and the security rules for the new project. It is a historical record, not a place to store secrets.

## 1. Repository cleanup

The account started with 31 personal repositories. By the end of the cleanup:

- 29 repositories were deleted.
- 2 repositories were kept:
  - `personal` — private.
  - `mackenzie-dashboard` — public and active.
- 6 new repositories were created:
  - `dataops`
  - `dataops-lab-01-aws-api`
  - `dataops-lab-02-lakehouse`
  - `dataops-lab-03-spark-emr`
  - `dataops-lab-04-airflow`
  - `dataops-lab-05-mcp-agents`

Deleted repositories may be restorable on GitHub for about 90 days. Backups of the remaining 18 repositories at the time of the final deletion are in `/tmp/opencode/backups/final/` (temporary).

## 2. Dependabot cleanup

Before deletion, 333 open Dependabot alerts were fixed across four college repositories:

- `fttreino` — 234 alerts; migrated from Angular 6 to Angular 22.
- `n2-app` — 42 alerts; removed unused dependencies and updated jQuery/Bootstrap.
- `n2-api` — 36 alerts; replaced mongoskin/request/q, updated MongoDB driver/JWT/Express.
- `lp3-n2` — 21 alerts; upgraded Cordova Android 7 to 15.1.

Those repositories were later deleted as part of the college cleanup. The fixes are historical; the new project should not reuse the old dependency trees.

## 3. Secrets exposed in old repositories

The following credentials were exposed in old repositories and history. No secret values are recorded here.

| Secret | Where it was | Status |
|---|---|---|
| AWS access key | `personal/.../intellipost/etl/src/.env` | **Invalid/revoked** — verified with STS (`InvalidClientTokenId`) |
| MongoDB credentials | `n2-api`/`n2-app` `config.json` | Cluster host does not resolve; considered **dead** |
| NewsAPI key | `lp3-n2` `www/tab01news.html` | **Still active** at cleanup time (HTTP 200); must be revoked by the owner |
| Redshift master password | `personal` Terraform/Terragrunt files | Rotation not possible without AWS access; rotate if the cluster still exists |
| Graylog secrets | `personal` Ansible role | Rotation not possible without server access; rotate if deployed |
| SQL Server `sa` password | `bar` and `Logica-Programa-o-1` | Removed from history; change if the database still exists |
| MySQL private keys | `kubernetes-alura/volume_mysql` | Removed from history; regenerate if the certificates were used |

## 4. History rewrite

Ten repositories had their history rewritten with `git-filter-repo` and force-pushed:

`personal`, `n2-api`, `n2-app`, `lp3-n2`, `kubernetes-alura`, `bar`, `Logica-Programa-o-1`, `teste`, `ansible-task`, `magento`.

Removed from all commits:

- `.env` with the AWS key.
- Three `terraform.tfstate` files.
- `config.json` files with MongoDB/JWT settings.
- `volume_mysql/` with MySQL private keys and data.
- The Magento 2.0.18 zip.
- Passwords, API keys, personal IPs, and SSH key paths in the college repositories.

Verification after the rewrite found zero occurrences of the removed secrets in the local history. The repositories were later deleted, except `personal`. For `personal`, GitHub may still serve old commits by SHA until garbage collection; the Redshift password must be rotated if it is still valid.

## 5. Current security posture

- `dataops` and the five lab repositories:
  - public;
  - secret scanning enabled;
  - push protection enabled;
  - Dependabot alerts and security updates enabled.
- `dataops` CI:
  - structure check;
  - lint and YAML validation;
  - gitleaks full-history scan with a pinned version and checksum.
- `personal`:
  - private;
  - no GitHub secret scanning (private repo without GHAS);
  - use local `gitleaks` before pushing.
- The local `gh` token has the `delete_repo` scope from the cleanup. Treat it as powerful and do not expose it.

## 6. Pending actions for the owner

1. **Revoke the NewsAPI key** that was exposed in `lp3-n2`. It was still active at cleanup time.
2. **Rotate the Redshift master password** if the cluster still exists.
3. **Rotate the Graylog secrets** if the deployment still exists.
4. **Change the SQL Server `sa` password** if the database still exists.
5. **Regenerate the MySQL certificates** if the old certificates were used anywhere.
6. Confirm that the old AWS key remains revoked.
7. If required, ask GitHub Support to purge cached old commits, or wait for garbage collection.

## 7. Rules for the new project

- Never commit `.env`, credentials, private keys, tokens, or Terraform state.
- Use environment variables or a secret manager; for Kubernetes, use Sealed Secrets or SOPS.
- Do not put real customer or production data in the labs.
- Do not use the AWS Emulator for security testing.
- Use `gitleaks` locally before pushing to `personal`.
- Pin dependencies and review Dependabot updates.
- If a secret is exposed: revoke it first, then remove it from the repository and history.
