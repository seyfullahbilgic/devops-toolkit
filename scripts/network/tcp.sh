#!/usr/bin/env bash
set -euo pipefail
if (( $# != 2 )); then
  printf 'Usage: %s HOST PORT\n' "$0" >&2
  exit 2
fi
[[ $1 =~ ^[[:alnum:].:_-]+$ && $2 =~ ^[0-9]{1,5}$ ]] || exit 2
(( 10#$2 >= 1 && 10#$2 <= 65535 )) || exit 2
# Positional parameters are expanded by the child Bash.
# shellcheck disable=SC2016
timeout 5 bash -c 'exec 3<>"/dev/tcp/$1/$2"' bash "$1" "$2"
printf "Connected to %s:%s\n" "$1" "$2"
