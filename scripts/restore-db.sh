#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

usage="usage: $0 snapshot <snapshot-id> <new-instance-id> | $0 time <utc-time|latest> <new-instance-id>"
mode="${1:-}"
source_point="${2:-}"
target="${3:-}"
[[ -n "$mode" && -n "$source_point" && -n "$target" ]] || die "$usage"
[[ "$target" != "$DB_INSTANCE" ]] || die "restore to a new instance, not over $DB_INSTANCE"

source_db=$(aws rds describe-db-instances --db-instance-identifier "$DB_INSTANCE" \
  --query 'DBInstances[0]' --output json)
options=(
  --db-instance-class "$(jq -r .DBInstanceClass <<<"$source_db")"
  --db-subnet-group-name "$(jq -r .DBSubnetGroup.DBSubnetGroupName <<<"$source_db")"
  --db-parameter-group-name "$(jq -r '.DBParameterGroups[0].DBParameterGroupName' <<<"$source_db")"
  --vpc-security-group-ids "$(jq -r '.VpcSecurityGroups[0].VpcSecurityGroupId' <<<"$source_db")"
  --no-publicly-accessible
)

echo "Restoring to $target"
case "$mode" in
  snapshot)
    aws rds restore-db-instance-from-db-snapshot --db-snapshot-identifier "$source_point" \
      --db-instance-identifier "$target" "${options[@]}" >/dev/null
    ;;
  time)
    if [[ "$source_point" == "latest" ]]; then
      when=(--use-latest-restorable-time)
    else
      when=(--restore-time "$source_point")
    fi
    aws rds restore-db-instance-to-point-in-time --source-db-instance-identifier "$DB_INSTANCE" \
      --target-db-instance-identifier "$target" "${when[@]}" "${options[@]}" >/dev/null
    ;;
  *)
    die "$usage"
    ;;
esac

aws rds wait db-instance-available --db-instance-identifier "$target"
echo "Restored. Endpoint:"
aws rds describe-db-instances --db-instance-identifier "$target" \
  --query 'DBInstances[0].Endpoint.Address' --output text
