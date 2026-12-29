#!/usr/bin/env bash
# Initialize every module folder of this repo as an independent uv project
# (Python 3.12, dev tools). Idempotent: skips modules that already have a
# pyproject.toml. Run from anywhere on the Linux notebook:
#
#   bash scripts/bootstrap.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON_VERSION="3.12"

MODULES=(
  "m1-llm-client"
  "m2-validated-pipeline"
  "m3-local-rag"
  "m4-cloud-rag-pinecone"
  "m5-react-agent"
  "m6-multi-agent-supervisor"
  "m7-production-api"
  "m8-capstone"
)

if ! command -v uv >/dev/null 2>&1; then
  echo "uv not found. Install: curl -LsSf https://astral.sh/uv/install.sh | sh" >&2
  exit 1
fi

for module in "${MODULES[@]}"; do
  dir="$ROOT/$module"
  mkdir -p "$dir"

  if [[ -f "$dir/pyproject.toml" ]]; then
    echo "skip: $module (pyproject.toml exists)"
    continue
  fi

  echo "init: $module"
  # --vcs none: the whole course lives in one git repo (this one).
  uv init --app --python "$PYTHON_VERSION" --vcs none --no-readme "$dir" >/dev/null
  sed -i 's/^requires-python = .*/requires-python = ">=3.12,<3.13"/' "$dir/pyproject.toml"

  (cd "$dir" && uv add --dev ruff pyright pytest pytest-asyncio >/dev/null)

  if ! grep -q '^\[tool.pytest.ini_options\]' "$dir/pyproject.toml"; then
    cat >> "$dir/pyproject.toml" <<'EOF'

[tool.pytest.ini_options]
testpaths = ["tests"]
asyncio_mode = "auto"
asyncio_default_fixture_loop_scope = "function"
markers = ["integration: calls real external APIs (costs credits)"]
addopts = "-m 'not integration'"
EOF
  fi
  mkdir -p "$dir/tests"
  [[ -f "$dir/tests/__init__.py" ]] || : > "$dir/tests/__init__.py"

  if [[ ! -f "$dir/.env.example" ]]; then
    printf 'OPENAI_API_KEY=\nANTHROPIC_API_KEY=\n' > "$dir/.env.example"
  fi
done

echo
echo "Done. Check one module:"
echo "  cd $ROOT/m1-llm-client && uv run python --version"
