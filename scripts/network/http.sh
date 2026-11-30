#!/usr/bin/env bash
set -euo pipefail
if (( $# != 1 )); then
  printf 'Usage: %s URL\n' "$0" >&2
  exit 2
fi
curl --proto "=http,https" --fail --silent --show-error --max-time 10 --output /dev/null --write-out "HTTP %{http_code} in %{time_total}s\n" -- "$1"
