#!/usr/bin/env bash
set -euo pipefail
if (( $# != 0 )); then
  printf 'Usage: %s\n' "$0" >&2
  exit 2
fi
getconf _NPROCESSORS_ONLN
cat /proc/loadavg
free -h
df -hP
