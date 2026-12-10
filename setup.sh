#!/usr/bin/env bash
set -euo pipefail

PYTHON="python3.12"
RUN_APP="false"

log() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die() { log "ERROR: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --python) PYTHON="$2"; shift 2 ;;
    --run) RUN_APP="true"; shift ;;
    -h|--help) echo "usage: $0 [--python PATH] [--run]"; exit 0 ;;
    *) die "unknown option: $1" ;;
  esac
done

command -v "$PYTHON" >/dev/null || die "$PYTHON not found"
"$PYTHON" -c 'import sys; assert sys.version_info >= (3, 12)' 2>/dev/null || die "$PYTHON must be >= 3.12"
[[ -f requirements.txt ]] || die "requirements.txt not found in $(pwd)"

if [[ ! -d .venv ]]; then
  log "creating virtual environment"
  "$PYTHON" -m venv .venv
fi

# shellcheck disable=SC1091
source .venv/bin/activate
pip install --quiet --upgrade pip
pip install --quiet -r requirements.txt
log "dependencies installed: $(pip list 2>/dev/null | wc -l) packages"
log "summary: python=$("$PYTHON" --version), venv=.venv, run=$RUN_APP"

if [[ "$RUN_APP" == "true" ]]; then
  log "starting the application on http://127.0.0.1:5000"
  flask --app app run --debug
fi
