#!/usr/bin/env bash

export AWS_REGION="${AWS_REGION:-us-east-1}"
export AWS_PAGER=""

NAME="${NAME:-conduit-prod}"
CLUSTER="${CLUSTER:-$NAME}"
SERVICE="${SERVICE:-api}"
DB_INSTANCE="${DB_INSTANCE:-$NAME}"
RESOURCE_ID="service/$CLUSTER/$SERVICE"

die() {
  echo "Error: $*" >&2
  exit 1
}

db_status() {
  aws rds describe-db-instances --db-instance-identifier "$DB_INSTANCE" \
    --query 'DBInstances[0].DBInstanceStatus' --output text
}

scaling_limit() {
  aws application-autoscaling describe-scalable-targets --service-namespace ecs \
    --resource-ids "$RESOURCE_ID" --query "ScalableTargets[0].$1" --output text
}

set_min_tasks() {
  aws application-autoscaling register-scalable-target --service-namespace ecs \
    --resource-id "$RESOURCE_ID" --scalable-dimension ecs:service:DesiredCount \
    --min-capacity "$1" >/dev/null
}

set_desired_tasks() {
  aws ecs update-service --cluster "$CLUSTER" --service "$SERVICE" \
    --desired-count "$1" >/dev/null
  aws ecs wait services-stable --cluster "$CLUSTER" --services "$SERVICE"
}
