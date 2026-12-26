#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p build/gen
flags=(-std=c++23 -O3 -Isrc -Ibuild/gen)
ftlc "${flags[@]}" src/tools/mkembed.cpp -o build/mkembed
build/mkembed src build/gen
ftlc "${flags[@]}" src/tools/mkimage.cpp -o build/mkimage
build/mkimage build/gen/libimage.bin build/gen/libimage_embed.cpp
ftlc "${flags[@]}" -Wall -Wextra -Wno-unused-parameter -static src/unity.cpp -o build/h2cc
build/h2cc --version
