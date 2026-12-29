#!/usr/bin/env bash
# Create the delivery repo of a module under deliveries/: an independent
# uv project (Python 3.12) with its own git repo. Local only: creating the
# GitHub repo and pushing are separate steps that need the user's OK.
#
#   bash scripts/new-delivery.sh m1
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPTS/.." && pwd)"
# shellcheck source=_common.sh
source "$SCRIPTS/_common.sh"

declare -A FOLDERS=(
  [m1]="m1-llm-client"
  [m2]="m2-validated-pipeline"
  [m3]="m3-local-rag"
  [m4]="m4-cloud-rag-pinecone"
  [m5]="m5-react-agent"
  [m6]="m6-multi-agent-supervisor"
  [m7]="m7-production-api"
  [m8]="m8-capstone"
)

module="${1:-}"
if [[ -z "$module" || -z "${FOLDERS[$module]:-}" ]]; then
  echo "usage: $0 m1|m2|...|m8" >&2
  exit 2
fi

require_cmd git "sudo apt install git"
require_cmd uv "curl -LsSf https://astral.sh/uv/install.sh | sh"

dir="$ROOT/deliveries/${FOLDERS[$module]}"

if [[ -f "$dir/pyproject.toml" ]]; then
  echo "skip init: ${FOLDERS[$module]} (pyproject.toml exists)"
else
  echo "init: deliveries/${FOLDERS[$module]}"
  uv init --app --python "$PYTHON_VERSION" --vcs git "$dir" >/dev/null
  pin_python "$dir"
  add_dev_tools "$dir"
fi

add_pytest_config "$dir"
add_gitignore_extras "$dir"

if [[ ! -f "$dir/.env.example" ]]; then
  printf 'LLM_PROVIDER=openai\nOPENAI_API_KEY=\nANTHROPIC_API_KEY=\n' > "$dir/.env.example"
fi

echo
echo "Done: $dir"
echo "Next: cd $dir && uv run python --version"
echo "No commits, no GitHub repo created. See AGENTS.md (module session)."
