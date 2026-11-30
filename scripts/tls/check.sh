#!/usr/bin/env bash
set -euo pipefail
if (( $# != 2 )); then
  printf 'Usage: %s HOST PORT\n' "$0" >&2
  exit 2
fi
[[ $1 =~ ^[[:alnum:].-]+$ && $2 =~ ^[0-9]{1,5}$ ]] || exit 2
(( 10#$2 >= 1 && 10#$2 <= 65535 )) || exit 2
timeout 10 openssl s_client -connect "$1:$2" -servername "$1" -verify_hostname "$1" -verify_return_error </dev/null | openssl x509 -noout -subject -issuer -dates -checkend 0
