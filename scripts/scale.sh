#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

count="${1:-}"
[[ "$count" =~ ^[0-9]+$ ]] || die "usage: $0 <task-count>"

min=$(scaling_limit MinCapacity)
max=$(scaling_limit MaxCapacity)
(( count >= min && count <= max )) || die "count must be between $min and $max (the autoscaling limits)"

echo "Scaling $SERVICE to $count tasks"
set_desired_tasks "$count"
echo "Done"
