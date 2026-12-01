#!/usr/bin/env bash
set -euo pipefail
bash -n configure.sh
bash -n sources.sh
awk 'NF!=2 || length($1)!=32 || seen[$2]++ || $2 !~ /^[[:alnum:]][[:alnum:].+_-]+$/ {exit 1} END {if (NR<80) exit 1}' md5sums
grep -q '  gcc-' md5sums
grep -q '  glibc-' md5sums
