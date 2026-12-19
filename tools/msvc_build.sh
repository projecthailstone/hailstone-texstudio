#!/bin/bash
# Run inside the MSVC image. The client release wrapper requires its own
# update key and engine targets, which standalone add-ons do not provide.
set -euo pipefail
client=$1
shift
export PATH="${MSVC_DIR:?}/bin/x64:$PATH" WINEDEBUG=-all
wineserver -p 2>/dev/null || true
wine wineboot >/dev/null 2>&1 || true
tools=$client/tools/docker
launcher=$tools/msvc_launcher.sh
CC=cl CXX=cl cmake -S . -B build-windows -G Ninja -DCMAKE_SYSTEM_NAME=Windows -DCMAKE_BUILD_TYPE=Release \
  "-DCMAKE_C_COMPILER_LAUNCHER=$launcher" "-DCMAKE_CXX_COMPILER_LAUNCHER=$launcher" \
  "-DCMAKE_C_LINKER_LAUNCHER=$launcher" "-DCMAKE_CXX_LINKER_LAUNCHER=$launcher" \
  "-DCMAKE_PROJECT_hailstone_INCLUDE=$tools/msvc_archiver.cmake" "-DHAILSTONE_CLIENT_DIR=$client" "$@"
cmake --build build-windows -j "${JOBS:-20}"
