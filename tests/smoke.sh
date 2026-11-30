#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for script in scripts/*/*.sh; do bash -n "$script"; done
scripts/linux/system-health.sh >/dev/null
scripts/linux/resources.sh >/dev/null
scripts/storage/usage.sh >/dev/null
scripts/network/dns.sh localhost >/dev/null
for script in network/tcp network/http tls/check tls/inspect-pfx kubernetes/pods kubernetes/deployments; do
  status=0
  "scripts/$script.sh" >/dev/null 2>&1 || status=$?
  [[ $status == 2 ]]
done
bash tests/network-fixtures.sh
