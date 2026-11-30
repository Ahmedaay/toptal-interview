#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

echo "Stopping all $SERVICE tasks"
set_min_tasks 0
set_desired_tasks 0

status=$(db_status)
if [[ "$status" == "available" ]]; then
  echo "Stopping database $DB_INSTANCE"
  aws rds stop-db-instance --db-instance-identifier "$DB_INSTANCE" >/dev/null
else
  echo "Database is $status, leaving it alone"
fi

echo "Done. RDS starts a stopped database again after 7 days."
