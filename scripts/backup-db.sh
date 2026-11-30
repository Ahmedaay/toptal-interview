#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

snapshot="${1:-$DB_INSTANCE-manual-$(date -u +%Y%m%d-%H%M%S)}"

echo "Creating snapshot $snapshot"
aws rds create-db-snapshot --db-instance-identifier "$DB_INSTANCE" \
  --db-snapshot-identifier "$snapshot" \
  --tags Key=Project,Value=conduit Key=CreatedBy,Value=backup-script >/dev/null
aws rds wait db-snapshot-available --db-snapshot-identifier "$snapshot"
echo "Snapshot $snapshot is ready"
