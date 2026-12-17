#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# provost is public and its tickets are not: what a user reads (the README,
# docs/, every other Markdown page, the man page, and the Python API's
# docstrings) names no ticket id. CHANGELOG.md, HANDOFF.md, CLAUDE.md, code
# comments and tests may. Fails, naming each line, if one comes back.
set -euo pipefail
cd "$(dirname "$0")/.."
ids='\b(PV|PM|QD|MC|BK|ST|ENV)-[0-9]{2,}\b'
hits=$(git ls-files -z -- '*.md' 'man/*' 'src/provost_data/*.py' \
         ':!CHANGELOG.md' ':!HANDOFF.md' ':!CLAUDE.md' \
       | xargs -0 grep -nIE "$ids" || true)
if [ -n "$hits" ]; then
  printf '%s\n' "$hits"
  echo "check_no_ticket_ids: the lines above name a ticket id; the docs are public and the tickets are not" >&2
  exit 1
fi
echo "check_no_ticket_ids: no ticket id in the docs, the man page or the API's docstrings"
