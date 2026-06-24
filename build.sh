#!/usr/bin/env bash
# Build the implicit layer for Android arm64-v8a using the NDK.
#
#   ANDROID_NDK=/path/to/ndk ./build.sh
#
# Defaults to a common SDK location and API level 26. Output:
#   build/<abi>/libVkLayer_surface_format.so
#   dist/<abi>/{libVkLayer_surface_format.so, VkLayer_surface_format.json}
set -euo pipefail

ABI="${ABI:-arm64-v8a}"
API="${API:-26}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Resolve the NDK.
NDK="${ANDROID_NDK:-${ANDROID_NDK_HOME:-}}"
if [[ -z "${NDK}" ]]; then
  for c in "$HOME/Library/Android/sdk/ndk" "$HOME/Android/Sdk/ndk" "$ANDROID_HOME/ndk" "$ANDROID_SDK_ROOT/ndk"; do
    if [[ -d "$c" ]]; then
      NDK="$(ls -d "$c"/* 2>/dev/null | sort -V | tail -1)"
      [[ -n "$NDK" ]] && break
    fi
  done
fi
if [[ -z "${NDK}" || ! -f "${NDK}/build/cmake/android.toolchain.cmake" ]]; then
  echo "error: Android NDK not found. Set ANDROID_NDK=/path/to/ndk" >&2
  exit 1
fi
echo "Using NDK: ${NDK}"

BUILD_DIR="${ROOT}/build/${ABI}"
DIST_DIR="${ROOT}/dist/${ABI}"
rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}" "${DIST_DIR}"

cmake -S "${ROOT}" -B "${BUILD_DIR}" \
  -DCMAKE_TOOLCHAIN_FILE="${NDK}/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI="${ABI}" \
  -DANDROID_PLATFORM="android-${API}" \
  -DCMAKE_BUILD_TYPE=Release

cmake --build "${BUILD_DIR}" -j"$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)"

cp "${BUILD_DIR}/libVkLayer_surface_format.so" "${DIST_DIR}/"
cp "${ROOT}/manifest/VkLayer_surface_format.json" "${DIST_DIR}/"

echo
echo "Built:"
ls -la "${DIST_DIR}"
