#!/usr/bin/env bash
set -euo pipefail
manifest=$(realpath "$(dirname "$0")/md5sums")
export origins="$(realpath "$(dirname "$0")/wget-list")"
cache=${1:?source cache directory required}
mkdir -p "$cache"
cd "$cache"
fetch() {
  local digest=$1 name=$2
  if ! echo "$digest  $name" | md5sum --check --status 2>/dev/null; then
    local origin mirror
    origin=$(awk -F/ -v name="$name" '$NF == name {print}' "$origins")
    mirror="https://ftp.osuosl.org/pub/lfs/lfs-packages/12.4/$name"
    echo "Downloading $name"
    for url in "$mirror" "$origin"; do
      if curl -fsSL --retry 2 --max-time 480 -o "$name.part" "$url" &&
          echo "$digest  $name.part" | md5sum --check --status; then
        break
      fi
      rm -f "$name.part"
    done
    echo "$digest  $name.part" | md5sum --check --status || return 1
    mv "$name.part" "$name"
  fi
}
export -f fetch
xargs -n2 -P6 bash -c 'fetch "$1" "$2"' _ < "$manifest"
md5sum -c "$manifest"
