#!/usr/bin/env bash
set -euo pipefail
if (( $# != 1 )); then
  printf 'Usage: %s FILE\n' "$0" >&2
  exit 2
fi
[[ -f $1 ]] || { printf "PFX file does not exist\n" >&2; exit 2; }
openssl pkcs12 -in "$1" -nokeys -clcerts | openssl x509 -noout -subject -issuer -serial -dates
