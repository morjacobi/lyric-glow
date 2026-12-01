#!/usr/bin/env bash
# Prints the CHANGELOG.md section for a version, e.g. scripts/release-notes.sh 0.1.0
set -euo pipefail
cd "$(dirname "$0")/.."
awk -v v="$1" '
  $0 ~ "^## \\[" v "\\]" { found = 1; next }
  found && /^## \[/ { exit }
  found { print }
' CHANGELOG.md
