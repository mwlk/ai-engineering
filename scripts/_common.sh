# Shared helpers for bootstrap.sh and new-delivery.sh. Source, don't run.
# shellcheck shell=bash

PYTHON_VERSION="3.12"

require_cmd() {
  local cmd="$1" hint="$2"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "$cmd not found. Install: $hint" >&2
    exit 1
  fi
}

# Pin requires-python to 3.12.x in a uv-generated pyproject.toml.
pin_python() {
  local dir="$1"
  sed -i 's/^requires-python = .*/requires-python = ">=3.12,<3.13"/' "$dir/pyproject.toml"
}

add_dev_tools() {
  local dir="$1"
  (cd "$dir" && uv add --dev ruff pyright pytest pytest-asyncio >/dev/null)
}

# Idempotent: appends pytest config once and creates tests/.
add_pytest_config() {
  local dir="$1"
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
}

# Idempotent: appends local-data/secrets ignores once.
add_gitignore_extras() {
  local dir="$1"
  if ! grep -q '^# Secrets and local data' "$dir/.gitignore" 2>/dev/null; then
    cat >> "$dir/.gitignore" <<'EOF'

# Secrets and local data
.env
.env.*
!.env.example
*.sqlite
*.sqlite3
*.db
vectorstore/
scratch/
EOF
  fi
}
