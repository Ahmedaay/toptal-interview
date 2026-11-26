#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
HOST="${HOST:-http://localhost:8080}"
UID_VAL="${UID_VAL:-$(date +%s)$RANDOM}"
REPORT_DIR="${REPORT_DIR:-$DIR/report}"

FILES=("$@")
if [ ${#FILES[@]} -eq 0 ]; then
  FILES=("$DIR/health.hurl" "$DIR/auth.hurl" "$DIR/articles.hurl")
fi

mkdir -p "$REPORT_DIR"

hurl --test \
  --error-format long \
  --jobs 1 \
  --retry 3 \
  --variable "host=$HOST" \
  --variable "uid=$UID_VAL" \
  --report-junit "$REPORT_DIR/junit.xml" \
  "${FILES[@]}"
