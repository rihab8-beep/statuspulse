#!/usr/bin/env bash

set -euo pipefail

BASE_REF="${1:-origin/main}"
HEAD_REF="${2:-HEAD}"

echo "=== StatusPulse Dependency Review ==="

CHANGES=$(git diff --name-status \
  "$BASE_REF...$HEAD_REF" -- \
  ':(glob)**/requirements*.txt' \
  ':(glob)**/package.json' \
  ':(glob)**/package-lock.json' \
  ':(glob)**/Dockerfile' \
  ':(glob)**/pyproject.toml' \
  ':(glob)**/uv.lock' \
  '.github/workflows/' \
  '.github/dependabot.yml' \
  '.pre-commit-config.yaml')

REPORT=$(mktemp)
trap 'rm -f "$REPORT"' EXIT

{
  echo "## Dependency Change Review"
  echo ""

  if [ -z "$CHANGES" ]; then
    echo "No dependency-related changes detected."
  else
    echo "Dependency-related changes detected."
    echo ""
    echo '```text'
    printf '%s\n' "$CHANGES"
    echo '```'
    echo ""
    echo "Review dependency changes and applicable security checks before merging."
  fi

  echo ""
  echo "Note: This check does not scan dependencies for vulnerabilities."

} > "$REPORT"

cat "$REPORT"

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  cat "$REPORT" >> "$GITHUB_STEP_SUMMARY"
fi
