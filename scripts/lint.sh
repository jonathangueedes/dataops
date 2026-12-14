#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

if matches=$(git grep -nI -E '[[:blank:]]+$' -- . 2>/dev/null); then
  echo "trailing whitespace found:" >&2
  echo "$matches" >&2
  exit 1
fi

bash scripts/check-structure.sh
python3 scripts/validate-yaml.py

echo "lint OK"
