#!/bin/sh
# Builds Lua 5.1.5, the Lua version the WoW client runs, into tests/.lua51/
# so the smoke tests run on the same language as the game:
#
#     sh tests/setup-lua51.sh
#     tests/.lua51/bin/lua tests/run.lua
#
# Homebrew no longer ships Lua 5.1, and Lua 5.4+ differs in ways that hide
# bugs (integer formatting, removed globals like unpack and math.atan2).
set -eu

VERSION=5.1.5
SHA256=2640fc56a795f29d28ef15e13c34a47e223960b0240e8cb0a82d9b0738695333
TARGET="$(cd "$(dirname "$0")" && pwd)/.lua51"

if [ -x "$TARGET/bin/lua" ]; then
  echo "Lua $VERSION is already built: $TARGET/bin/lua"
  exit 0
fi

# macOS ships shasum; Linux and WSL ship sha256sum.
if command -v sha256sum >/dev/null 2>&1; then
  CHECKSUM="sha256sum -c -"
else
  CHECKSUM="shasum -a 256 -c -"
fi
for tool in curl make cc; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing '$tool'. On Ubuntu/WSL: sudo apt install build-essential curl" >&2
    exit 1
  }
done

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "Downloading lua-$VERSION.tar.gz from lua.org..."
curl -fsSL -o "$WORK/lua.tar.gz" "https://www.lua.org/ftp/lua-$VERSION.tar.gz"
echo "$SHA256  $WORK/lua.tar.gz" | $CHECKSUM >/dev/null || {
  echo "Checksum mismatch for lua-$VERSION.tar.gz; not building." >&2
  exit 1
}

mkdir "$WORK/src"
tar -xzf "$WORK/lua.tar.gz" -C "$WORK/src"
echo "Building..."
# "posix" needs no readline; the tests never use the interactive prompt.
make -C "$WORK/src/lua-$VERSION" posix >"$WORK/build.log" 2>&1 || {
  cat "$WORK/build.log" >&2
  exit 1
}

mkdir -p "$TARGET/bin"
cp "$WORK/src/lua-$VERSION/src/lua" "$TARGET/bin/lua"
echo "Built $("$TARGET/bin/lua" -v 2>&1) at $TARGET/bin/lua"
