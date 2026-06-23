#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export HERMES_ENABLE_PROJECT_PLUGINS=1
# Herm reads this env to locate .multiverse/ for the Eye of Agamotto tab
export MULTIVERSE_PROJECT_ROOT="$ROOT"
exec hermes "$@"