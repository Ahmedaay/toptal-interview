#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

echo "API"
aws ecs describe-services --cluster "$CLUSTER" --services "$SERVICE" \
  --query 'services[0].{status:status,desired:desiredCount,running:runningCount,pending:pendingCount,rollout:deployments[0].rolloutState}' \
  --output table

echo "Target health"
target_group=$(aws elbv2 describe-target-groups --names "$NAME-api" \
  --query 'TargetGroups[0].TargetGroupArn' --output text)
aws elbv2 describe-target-health --target-group-arn "$target_group" \
  --query 'TargetHealthDescriptions[].{target:Target.Id,state:TargetHealth.State}' --output table

echo "Database: $(db_status)"
echo "Image tag: $(aws ssm get-parameter --name /conduit/prod/api-image-tag --query Parameter.Value --output text)"
