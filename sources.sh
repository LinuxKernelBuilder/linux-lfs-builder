#!/usr/bin/env bash
set -euo pipefail
manifest=$(realpath "$(dirname "$0")/md5sums")
cache=${1:?source cache directory required}
mkdir -p "$cache"
cd "$cache"
fetch() {
  local digest=$1 name=$2
  if ! echo "$digest  $name" | md5sum --check --status 2>/dev/null; then
    curl --fail --location --retry 3 --max-time 480 --output "$name.part" \
      "https://ftp.osuosl.org/pub/lfs/lfs-packages/12.4/$name"
    echo "$digest  $name.part" | md5sum --check --status
    mv "$name.part" "$name"
  fi
}
export -f fetch
xargs -n2 -P6 bash -c 'fetch "$1" "$2"' _ < "$manifest"
md5sum -c "$manifest"
