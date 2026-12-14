#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

required=(
  README.md
  AGENTS.md
  LICENSE
  SECURITY.md
  CONTRIBUTING.md
  Makefile
  .gitignore
  .env.example
  docs/handoff.md
  docs/aws-emulator.md
  docs/security-history.md
  docs/specs/README.md
  docs/specs/versions.md
  docs/architecture.md
  docs/roadmap.md
  docs/decisions/README.md
  docs/runbooks/README.md
  labs/README.md
  labs/01-aws-api/README.md
  labs/02-lakehouse/README.md
  labs/03-spark-emr/README.md
  labs/04-airflow/README.md
  labs/05-mcp-agents/README.md
  platform/README.md
  shared/README.md
)

missing=0
for path in "${required[@]}"; do
  if [[ ! -e "$root/$path" ]]; then
    echo "missing: $path" >&2
    missing=1
  fi
done

if git -C "$root" ls-files | grep -Eq '(^|/)\.env$'; then
  echo "tracked .env file found" >&2
  missing=1
fi

if [[ "$missing" -ne 0 ]]; then
  exit 1
fi

echo "structure OK (${#required[@]} required paths)"
