#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ulimit -c 0
export FTLC_NOCACHE=1

echo 'Checking compiler self-hosting'
flags=(-std=c++23 -O3 -Wall -Wextra -Wno-unused-parameter -Isrc -Ibuild/gen -static)
build/h2cc "${flags[@]}" src/unity.cpp -o build/stage2
build/stage2 "${flags[@]}" src/unity.cpp -o build/stage3
cmp build/stage2 build/stage3

# Isolate SDK headers from glibc's copies of FTLC's standard headers.
mkdir -p build/include
for sdk in SDL3 vulkan vk_video; do
    ln -sfn "/usr/include/$sdk" "build/include/$sdk"
done
glslc --target-env=vulkan1.3 tests/test.vert -o build/vert.spv
glslc --target-env=vulkan1.3 tests/test.frag -o build/frag.spv
cc -O2 -shared -fPIC -pthread tests/foreign.c -o build/libforeign.so
printf 'C++ cleanup\nC cleanup\n' > build/expected.log

for level in -O0 -O3; do
    echo "Compiling upstream examples $level"
    for source in src/tools/train/*.c src/tools/train/*.cpp; do
        build/h2cc "$level" "$source" -o /dev/null
    done

    echo "Checking native imports and threads $level"
    for test in interop callback present; do
        build/h2cc --native-object -isystem build/include -Ibuild "$level" "tests/$test.cpp" -o "build/$test.o"
    done
    cc -no-pie -pthread build/interop.o -Lbuild -lforeign -Wl,-rpath,'$ORIGIN' -lvulkan -o build/interop
    timeout -k 1 10 build/interop > build/cleanup.log
    cmp build/expected.log build/cleanup.log
    rc=0
    timeout -k 1 10 build/interop exit > build/cleanup.log || rc=$?
    test "$rc" = 7
    cmp build/expected.log build/cleanup.log

    cc -no-pie -Wl,--export-dynamic-symbol=h2_debug build/callback.o -lvulkan -ldl -o build/callback
    timeout -k 1 10 build/callback
    cc -no-pie -pthread build/present.o -lSDL3 -lvulkan -o build/present
    timeout -k 1 30 build/present 4 raw > "build/$level.bgra"
    test -s "build/$level.bgra"
done
cmp build/-O0.bgra build/-O3.bgra
echo 'Native imports, threads, callbacks and frame comparison passed.'
