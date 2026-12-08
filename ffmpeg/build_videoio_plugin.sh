#!/bin/bash -e
# TODO: reduce binaries size
# - gc-sections doesn't work properly with MinGW: https://sourceware.org/bugzilla/show_bug.cgi?id=11539

{ # force bash to read file completelly

. ../build/env.sh

CURRENT_DIR=`pwd`
BUILD_DIR=${1:-/build}
CPU_COUNT=$(nproc || echo 4)

DST_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

OPENCV_CMAKE_ARGS=(
  -DCMAKE_BUILD_TYPE=Release
  -DBUILD_SHARED_LIBS=OFF
  -DCPU_DISPATCH=
  "-DOPENCV_EXTRA_FLAGS=-DCV_EXPORTS= -D_GNU_SOURCE="
  -DWITH_PTHREADS_PF=OFF
  -DWITH_IPP=OFF -DWITH_ADE=OFF -DWITH_LAPACK=OFF -DWITH_OPENCL=OFF -DWITH_DIRECTX=OFF -DWITH_WIN32UI=OFF
  -DWITH_EIGEN=OFF -DWITH_JPEG=OFF -DWITH_WEBP=OFF -DWITH_JASPER=OFF -DWITH_OPENJPEG=OFF -DWITH_OPENEXR=OFF -DWITH_PNG=OFF -DWITH_TIFF=OFF
  -DWITH_FFMPEG=OFF -DWITH_GSTREAMER=OFF -DWITH_DSHOW=OFF -DWITH_1394=OFF
  -DWITH_PROTOBUF=OFF -DWITH_IMGCODEC_HDR=OFF -DWITH_IMGCODEC_SUNRASTER=OFF -DWITH_IMGCODEC_PXM=OFF -DWITH_IMGCODEC_PFM=OFF
  -DWITH_ITT=OFF -DCV_TRACE=OFF
  -DBUILD_LIST=core,imgproc,videoio
  -DOPENCV_CORE_EXCLUDE_C_API=1
)

# -Bsymbolic is an ELF concept with no meaning on PE: GNU ld ignores it, LLD rejects it.
OPENCV_PLUGIN_LINKER_FLAGS="-static -lbcrypt -static-libgcc -static-libstdc++ -Wl,--gc-sections"
OPENCV_PLUGIN_LINKER_FLAGS_GNU="${OPENCV_PLUGIN_LINKER_FLAGS} -Wl,-Bsymbolic"

OPENCV_PLUGIN_CMAKE_ARGS=(
  -DCMAKE_BUILD_TYPE=Release
  -DOPENCV_PLUGIN_MODULE_PREFIX=
  -DOPENCV_FFMPEG_SKIP_DOWNLOAD=ON
  -DCMAKE_INSTALL_PREFIX=$DST_DIR
  ${BUILD_DIR}/opencv/modules/videoio/misc/plugin_ffmpeg
  "-DOPENCV_PLUGIN_EXTRA_SRC_FILES=$DST_DIR/opencv_ffmpeg.rc"
  "-DOPENCV_PLUGIN_VERSION="
)

build_opencv_64()
{
(
  [[ -n "${CLEAN_BUILD_DIR}" ]] && {
    rm -rf ${BUILD_DIR}/opencv_x86_64
  }
  mkdir -p ${BUILD_DIR}/opencv_x86_64
  pushd ${BUILD_DIR}/opencv_x86_64
  rm -rf CMake* || true
  set -e
  set -x
  cmake -GNinja \
      -DCMAKE_TOOLCHAIN_FILE=$CURRENT_DIR/mingw-toolchain-x86_64.cmake \
      "${OPENCV_CMAKE_ARGS[@]}" \
      /build/opencv
  ninja opencv_modules -j${CPU_COUNT}
  popd
)
}

build_plugin_64()
{
(
  rm -rf ${BUILD_DIR}/opencv_ffmpeg_plugin_x86_64
  mkdir -p ${BUILD_DIR}/opencv_ffmpeg_plugin_x86_64
  pushd ${BUILD_DIR}/opencv_ffmpeg_plugin_x86_64

  set -e
  set -x
  PKG_CONFIG_PATH=${BUILD_DIR}/ffmpeg_x86_64/install/lib/pkgconfig \
  RCFLAGS=-DFFMPEG_INTERNAL_NAME=opencv_videoio_ffmpeg_64 \
  cmake -GNinja \
      -DCMAKE_TOOLCHAIN_FILE=$CURRENT_DIR/mingw-toolchain-x86_64.cmake \
      -DOpenCV_DIR=${BUILD_DIR}/opencv_x86_64 \
      "${OPENCV_PLUGIN_CMAKE_ARGS[@]}" "-DCMAKE_MODULE_LINKER_FLAGS=${OPENCV_PLUGIN_LINKER_FLAGS_GNU}"
  ninja -v
  ninja install/strip
  strings ./opencv_videoio_ffmpeg_64.dll | grep '/src/' | grep opencv | uniq
  popd
)
}

build_opencv_arm64()
{
(
  [[ -n "${CLEAN_BUILD_DIR}" ]] && {
    rm -rf ${BUILD_DIR}/opencv_arm64
  }
  mkdir -p ${BUILD_DIR}/opencv_arm64
  pushd ${BUILD_DIR}/opencv_arm64
  rm -rf CMake* || true
  set -e
  set -x
  cmake -GNinja \
      -DCMAKE_TOOLCHAIN_FILE=$CURRENT_DIR/llvm-toolchain-arm64.cmake \
      "${OPENCV_CMAKE_ARGS[@]}" \
      /build/opencv
  ninja opencv_modules -j${CPU_COUNT}
  popd
)
}

build_plugin_arm64()
{
(
  rm -rf ${BUILD_DIR}/opencv_ffmpeg_plugin_arm64
  mkdir -p ${BUILD_DIR}/opencv_ffmpeg_plugin_arm64
  pushd ${BUILD_DIR}/opencv_ffmpeg_plugin_arm64

  set -e
  set -x
  PKG_CONFIG_PATH=${BUILD_DIR}/ffmpeg_arm64/install/lib/pkgconfig \
  RCFLAGS=-DFFMPEG_INTERNAL_NAME=opencv_videoio_ffmpeg_arm64 \
  cmake -GNinja \
      -DCMAKE_TOOLCHAIN_FILE=$CURRENT_DIR/llvm-toolchain-arm64.cmake \
      -DOpenCV_DIR=${BUILD_DIR}/opencv_arm64 \
      -DOPENCV_PLUGIN_SUFFIX=_arm64 \
      "${OPENCV_PLUGIN_CMAKE_ARGS[@]}" "-DCMAKE_MODULE_LINKER_FLAGS=${OPENCV_PLUGIN_LINKER_FLAGS}"
  ninja -v
  ninja install/strip
  strings ./opencv_videoio_ffmpeg_arm64.dll | grep '/src/' | grep opencv | uniq
  # The plugin links FFmpeg and the compiler runtime statically: nothing but Windows
  # system DLLs should appear here.
  aarch64-w64-mingw32-objdump -p ./opencv_videoio_ffmpeg_arm64.dll | grep 'DLL Name:' | sort -u
  popd
)
}

build_opencv_32()
{
(
  [[ -n "${CLEAN_BUILD_DIR}" ]] && {
    rm -rf ${BUILD_DIR}/opencv_x86
  }
  mkdir -p ${BUILD_DIR}/opencv_x86
  pushd ${BUILD_DIR}/opencv_x86
  rm -rf CMake* || true
  set -e
  set -x
  cmake -GNinja \
      -DCMAKE_TOOLCHAIN_FILE=$CURRENT_DIR/mingw-toolchain-i686.cmake \
      "${OPENCV_CMAKE_ARGS[@]}" \
      /build/opencv
  ninja opencv_modules -j${CPU_COUNT}
  popd
)
}

build_plugin_32()
{
(
  rm -rf ${BUILD_DIR}/opencv_ffmpeg_plugin_x86
  mkdir -p ${BUILD_DIR}/opencv_ffmpeg_plugin_x86
  pushd ${BUILD_DIR}/opencv_ffmpeg_plugin_x86

  set -e
  set -x
  PKG_CONFIG_PATH=${BUILD_DIR}/ffmpeg_x86/install/lib/pkgconfig \
  RCFLAGS=-DFFMPEG_INTERNAL_NAME=opencv_videoio_ffmpeg \
  cmake -GNinja \
      -DCMAKE_TOOLCHAIN_FILE=$CURRENT_DIR/mingw-toolchain-i686.cmake \
      -DOpenCV_DIR=${BUILD_DIR}/opencv_x86 \
      "${OPENCV_PLUGIN_CMAKE_ARGS[@]}" "-DCMAKE_MODULE_LINKER_FLAGS=${OPENCV_PLUGIN_LINKER_FLAGS_GNU}"
  ninja -v
  ninja install/strip
  strings ./opencv_videoio_ffmpeg.dll | grep '/src/' | grep opencv | uniq
  popd
)
}

DEFAULT_TASKS=${1:-build_opencv_64 build_plugin_64 build_opencv_32 build_plugin_32 build_opencv_arm64 build_plugin_arm64}
for t in $DEFAULT_TASKS $@; do
  echo "Task: $t"
  $t
done

exit 0
}
