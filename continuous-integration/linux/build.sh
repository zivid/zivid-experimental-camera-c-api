#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR=$(realpath "$SCRIPT_DIR/../..")
BUILD_ROOT_DIR="$ROOT_DIR/build/ci"

export DOTNET_CLI_TELEMETRY_OPTOUT=1
export DOTNET_NOLOGO=1

function build_c_api() {
    C_COMPILER=$1
    CXX_COMPILER=$2
    BUILD_DIR="$BUILD_ROOT_DIR/$3"

    echo "-----------------------------------------------"
    echo "            Building with $CXX_COMPILER"
    echo "-----------------------------------------------"

    mkdir --parents "$BUILD_DIR" || exit
    cd "$BUILD_DIR" || exit
    cmake -GNinja \
        -DCMAKE_C_COMPILER="$C_COMPILER" \
        -DCMAKE_CXX_COMPILER="$CXX_COMPILER" \
        -DWARNINGS=ON \
        -DWARNINGS_AS_ERRORS=ON \
        "$ROOT_DIR" || exit
    cmake --build . || exit
}

build_c_api clang clang++ clang || exit
build_c_api gcc g++ gcc || exit

export ZIVID_CAPI_LIB_DIR="$BUILD_ROOT_DIR/gcc"
export CARGO_TARGET_DIR="$BUILD_ROOT_DIR/rust"

echo "-----------------------------------------------"
echo "            Building the Rust crate"
echo "-----------------------------------------------"
cd "$ROOT_DIR/Rust/zivid" || exit
cargo clippy --locked --all-targets -- -D warnings || exit
cargo build --locked --release --examples || exit

echo "-----------------------------------------------"
echo "            Building the .NET samples"
echo "-----------------------------------------------"
for project in SingleCapture CaptureToGPUWithDLPack; do
    dotnet build "$ROOT_DIR/DotNet/$project" --configuration Release --output "$BUILD_ROOT_DIR/dotnet/$project" || exit
done

echo Success! ["$0"]
