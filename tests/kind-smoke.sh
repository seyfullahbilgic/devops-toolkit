#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
admin=(kubectl --context kind-toolkit-ci)
"${admin[@]}" create namespace toolkit-test
"${admin[@]}" -n toolkit-test create deployment sample-web --image=nginx:1.28.0-alpine
"${admin[@]}" -n toolkit-test rollout status deploy/sample-web --timeout=120s
"${admin[@]}" -n toolkit-test create serviceaccount observer
"${admin[@]}" -n toolkit-test create role observer --verb=get,list --resource=pods,deployments.apps,events
"${admin[@]}" -n toolkit-test create rolebinding observer --role=observer --serviceaccount=toolkit-test:observer
config=$(mktemp)
trap 'rm -f -- "$config"' EXIT
"${admin[@]}" config view --minify --flatten --raw -o json |
  python3 -c 'import json,sys; doc=json.load(sys.stdin); doc["users"]=[]; doc["contexts"][0]["context"]["user"]="observer"; json.dump(doc,sys.stdout)' >"$config"
token=$("${admin[@]}" -n toolkit-test create token observer --duration=10m)
KUBECONFIG="$config" kubectl config set-credentials observer --token="$token" >/dev/null
unset token
export KUBECONFIG="$config"
if "${admin[@]}" auth can-i create pods -n toolkit-test --quiet ||
   "${admin[@]}" auth can-i patch deployments -n toolkit-test --quiet ||
   "${admin[@]}" auth can-i delete pods -n toolkit-test --quiet; then
  echo 'Expected read-only service account' >&2
  exit 1
fi
scripts/kubernetes/pods.sh kind-toolkit-ci toolkit-test | tee "$config.pods" | grep -E 'sample-web-.+Running'
scripts/kubernetes/deployments.sh kind-toolkit-ci toolkit-test | tee "$config.deployments" | grep -E '^sample-web[[:space:]]+1/1'
grep -E 'Scheduled|ScalingReplicaSet' "$config.deployments"
rm -f -- "$config.pods" "$config.deployments"
echo 'Both Kubernetes diagnostics worked with a read-only API identity'
