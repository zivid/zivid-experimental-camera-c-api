#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR=$(realpath "$SCRIPT_DIR/../..")

echo "-----------------------------------------------"
echo "             Running clang-tidy                "
echo "-----------------------------------------------"
BUILD_DIR="$ROOT_DIR/build/ci/tidy"
mkdir --parents "$BUILD_DIR" || exit
cd "$BUILD_DIR" || exit
cmake -GNinja \
    -DCMAKE_C_COMPILER="clang" \
    -DCMAKE_CXX_COMPILER="clang++" \
    -DCMAKE_CXX_CLANG_TIDY="/usr/bin/clang-tidy" \
    -DWARNINGS=ON \
    -DWARNINGS_AS_ERRORS=ON \
    "$ROOT_DIR" || exit
cmake --build . || exit

echo Success! ["$0"]
