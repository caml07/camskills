#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RN="$ROOT/skills/mobile/impeccable-rn"
UPDATER="$ROOT/scripts/skill-updater.py"

case "${1:-check}" in
  check|--check|-c)
    echo "# Curated upstream check"
    echo "upstream: pbakaus/impeccable"
    echo "fork status: $RN/FORK.md"
    echo "mode: manual intake; no automatic merge"
    echo "license: inspect upstream license before importing files"
    python3 "$UPDATER" check --source impeccable
    echo "active files:"
    git -C "$ROOT" ls-files "skills/mobile/impeccable-rn/SKILL.md" "skills/mobile/impeccable-rn/FORK.md" "skills/mobile/impeccable-rn/NOTICE.md" "skills/mobile/impeccable-rn/reference/*.md"
    echo "excluded: browser, HTML/CSS, CSP, live, detector, hooks, comps"
    ;;
  update|--update|-u)
    echo "No automatic update is performed for the curated RN fork."
    python3 "$UPDATER" review --source impeccable
    echo "Review the upstream diff, import RN-relevant changes manually, update FORK.md, then run --check."
    ;;
  *)
    echo "Usage: $0 [--check|--update]"
    exit 2
    ;;
esac
