FROM ubuntu:24.04

RUN \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    build-essential pkg-config \
    software-properties-common \
    curl git man mc vim nano rsync \
    && \
  rm -rf /var/lib/apt/lists/*

RUN \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    cmake texinfo yasm bison subversion cvs m4 flex pax ninja-build \
    && \
  rm -rf /var/lib/apt/lists/*

RUN \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    mingw-w64 g++-mingw-w64-x86-64 g++-mingw-w64-i686 yasm nasm \
    && \
  rm -rf /var/lib/apt/lists/*

# ARM64 only: Ubuntu has no aarch64-w64-mingw32 GCC. msvcrt matches the x86/x64 CRT, and
# -x86_64 is the host arch. PATH last, or its x86_64-w64-mingw32-* wrappers shadow GCC.
ARG LLVM_MINGW_VERSION=20261117
RUN \
  mkdir -p /opt/llvm-mingw && \
  curl -fsSL "https://github.com/mstorsjo/llvm-mingw/releases/download/${LLVM_MINGW_VERSION}/llvm-mingw-${LLVM_MINGW_VERSION}-msvcrt-ubuntu-22.04-x86_64.tar.xz" \
    | tar -xJ -C /opt/llvm-mingw --strip-components=1
ENV PATH="${PATH}:/opt/llvm-mingw/bin"

USER ubuntu

CMD ["/app/docker/entry.sh"]
