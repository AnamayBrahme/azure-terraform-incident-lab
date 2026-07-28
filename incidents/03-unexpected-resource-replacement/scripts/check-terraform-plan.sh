#!/usr/bin/env bash
set -euo pipefail

PLAN_JSON="${1:-tfplan.json}"

if ! command -v jq >/dev/null 2>&1; then
  echo "jq is required to inspect Terraform plan JSON."
  exit 1
fi

destructive_changes=$(
  jq -r '
    .resource_changes[]
    | select(.change.actions | index("delete"))
    | "\(.address): \(.change.actions | join(" -> "))"
  ' "$PLAN_JSON"
)

if [ -n "$destructive_changes" ]; then
  echo "ERROR: Destructive Terraform changes detected:"
  echo "$destructive_changes"
  echo
  echo "Review replacement or delete actions before deployment."
  exit 1
fi

echo "No Terraform delete or replacement actions detected."