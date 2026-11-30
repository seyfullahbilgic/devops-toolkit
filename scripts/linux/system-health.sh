#!/usr/bin/env bash
set -euo pipefail
if (( $# != 0 )); then
  printf 'Usage: %s\n' "$0" >&2
  exit 2
fi
uname -sr
uptime
printf "\nMemory\n"
free -h
printf "\nFilesystem capacity\n"
df -hP
