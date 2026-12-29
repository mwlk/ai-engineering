#!/usr/bin/env bash
# One-time setup of the workspace on the Linux notebook:
# checks tools and initializes practice/ as a uv project (Python 3.12).
# Delivery repos are created per module with scripts/new-delivery.sh.
#
#   bash scripts/bootstrap.sh
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPTS/.." && pwd)"
# shellcheck source=_common.sh
source "$SCRIPTS/_common.sh"

require_cmd git "sudo apt install git"
require_cmd uv "curl -LsSf https://astral.sh/uv/install.sh | sh"

PRACTICE="$ROOT/practice"
mkdir -p "$PRACTICE" "$ROOT/deliveries"

if [[ -f "$PRACTICE/pyproject.toml" ]]; then
  echo "skip: practice/ (pyproject.toml exists)"
else
  echo "init: practice/"
  # --vcs none: practice/ lives inside this workspace repo.
  uv init --app --python "$PYTHON_VERSION" --vcs none --no-readme \
    --name practice "$PRACTICE" >/dev/null
  rm -f "$PRACTICE/main.py"
  pin_python "$PRACTICE"
  add_dev_tools "$PRACTICE"
fi
add_pytest_config "$PRACTICE"

for m in 1 2 3 4 5 6 7 8; do
  mkdir -p "$PRACTICE/m$m"
  [[ -f "$PRACTICE/m$m/__init__.py" ]] || : > "$PRACTICE/m$m/__init__.py"
done

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  echo "docker compose: ok"
else
  echo "warning: docker / docker compose missing (needed from M7)" >&2
fi

echo
echo "Done. Check: cd $PRACTICE && uv run python --version"
echo "New delivery: bash scripts/new-delivery.sh m1"
