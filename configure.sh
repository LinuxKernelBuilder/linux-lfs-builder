#!/usr/bin/env bash
# Run only on a disposable Ubuntu 24.04 amd64 build host.
set -euo pipefail
[[ $(uname -sm) == 'Linux x86_64' && $(id -u) != 0 ]]
: "${RUNNER_TEMP:?set a scratch directory}"
cd "$RUNNER_TEMP"
checkout() {
  git init -q "$2"
  git -C "$2" fetch -q --depth 1 "https://git.linuxfromscratch.org/$1.git" "$3"
  git -C "$2" checkout -q --detach FETCH_HEAD
  test "$(git -C "$2" rev-parse HEAD)" = "$3"
}
checkout lfs book f0b3f9227374d70a90af83fc9a885bdef20e4123
checkout jhalfs engine a13fd9828b8c28d02dfde824a441cd7dd3a1643d
sudo install -d -o "$USER" /mnt/lfs
cd engine
cat > profile <<EOF
BOOK_LFS=y
WORKING_COPY=y
BOOK="$RUNNER_TEMP/book"
BUILDDIR="/mnt/lfs"
HOSTNAME="lfs"
LANG="C.UTF-8"
STRIP=y
CONFIG_TESTS=n
REPORT=n
EOF
CONFIG_= PYTHONPATH=menu python3 - <<'PY'
import kconfiglib
config = kconfiglib.Kconfig("Config.in")
config.load_config("profile")
config.write_config("configuration")
PY
printf 'yes\nyes\n' | ./jhalfs run
test -s /mnt/lfs/jhalfs/Makefile
test "$(find /mnt/lfs/jhalfs/lfs-commands/chapter08 -type f | wc -l)" -gt 60
