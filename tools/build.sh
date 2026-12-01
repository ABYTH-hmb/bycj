#!/usr/bin/env bash
set -eo pipefail
cd "$(dirname "$0")/.."
if ! command -v cjc >/dev/null; then
    source "${SYSY_CJ_ENV:-$HOME/bianyi/cangjie-sdk-linux-x64-1.0.5/cangjie/envsetup.sh}"
fi
python3 tools/generate_frontend.py
mkdir -p build
cjc src/*.cj -o build/sysyc
