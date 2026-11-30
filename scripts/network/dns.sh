#!/usr/bin/env bash
set -euo pipefail
if (( $# != 1 )); then
  printf 'Usage: %s HOST\n' "$0" >&2
  exit 2
fi
getent ahosts "$1"
