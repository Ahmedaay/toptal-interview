#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

aws logs tail "/ecs/$NAME/api" --since "${1:-15m}" --follow --format short
