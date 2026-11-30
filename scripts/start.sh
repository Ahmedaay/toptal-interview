#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

count="${1:-2}"
[[ "$count" =~ ^[1-9][0-9]*$ ]] || die "usage: $0 [task-count]"

status=$(db_status)
[[ "$status" != "stopping" ]] || die "database is still stopping, try again in a few minutes"

if [[ "$status" == "stopped" ]]; then
  echo "Starting database $DB_INSTANCE"
  aws rds start-db-instance --db-instance-identifier "$DB_INSTANCE" >/dev/null
fi
aws rds wait db-instance-available --db-instance-identifier "$DB_INSTANCE"

echo "Starting $count $SERVICE tasks"
set_min_tasks "$count"
set_desired_tasks "$count"
echo "Done"
