#!/usr/bin/env bash
set -euo pipefail
if (( $# != 2 )); then
  printf 'Usage: %s CONTEXT NAMESPACE\n' "$0" >&2
  exit 2
fi
kubectl --context="$1" --namespace="$2" --request-timeout=10s get deployments -o wide
kubectl --context="$1" --namespace="$2" --request-timeout=10s get events --sort-by=.metadata.creationTimestamp
