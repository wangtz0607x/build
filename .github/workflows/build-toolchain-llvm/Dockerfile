# SPDX-License-Identifier: MIT

FROM ubuntu:26.04 AS builder

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

ARG LLVM_VERSION=23.1.1
ARG LLVM_SHA256=ebe9be46fe8756d58c5b198ffad0fa2a766257add81a4dc52179bfacc7888ee6
ARG CMAKE_VERSION=4.5.1
ARG CMAKE_SERIES=4.5
ARG CMAKE_SHA256=a79bf33cbe05686fdf79c2bbbcfe5e8e62ad16d3d540fa737cbedfeed41fb69e
ARG NINJA_VERSION=1.13.2
ARG NINJA_SHA256=974d6b2f4eeefa25625d34da3cb36bdcebe7fbce40f4c16ac0835fd1c0cbae17

RUN apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      cmake \
      curl \
      libssl-dev \
      ninja-build \
      python3 \
      xz-utils; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN curl -fsSL --retry 3 -o llvm.tar.xz \
      "https://github.com/llvm/llvm-project/releases/download/llvmorg-${LLVM_VERSION}/llvm-project-${LLVM_VERSION}.src.tar.xz"; \
    printf '%s  %s\n' "${LLVM_SHA256}" llvm.tar.xz | sha256sum -c; \
    curl -fsSL --retry 3 -o cmake.tar.gz \
      "https://cmake.org/files/v${CMAKE_SERIES}/cmake-${CMAKE_VERSION}.tar.gz"; \
    printf '%s  %s\n' "${CMAKE_SHA256}" cmake.tar.gz | sha256sum -c; \
    curl -fsSL --retry 3 -o ninja.tar.gz \
      "https://github.com/ninja-build/ninja/archive/refs/tags/v${NINJA_VERSION}.tar.gz"; \
    printf '%s  %s\n' "${NINJA_SHA256}" ninja.tar.gz | sha256sum -c

RUN mkdir llvm; \
    mkdir llvm/src; \
    tar xJf llvm.tar.xz -C llvm/src --strip-components=1; \
    mkdir llvm/build; \
    cmake \
      -S llvm/src/llvm \
      -B llvm/build \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DLLVM_ENABLE_PROJECTS="clang;lld" \
      -DLLVM_ENABLE_RUNTIMES="compiler-rt;libcxx;libcxxabi;libunwind" \
      -DLLVM_TARGETS_TO_BUILD=Native \
      -DLLVM_INCLUDE_UTILS=OFF \
      -DLLVM_INCLUDE_EXAMPLES=OFF \
      -DLLVM_INCLUDE_TESTS=OFF \
      -DLLVM_INCLUDE_BENCHMARKS=OFF \
      -DLLVM_INCLUDE_DOCS=OFF \
      -DLLVM_ENABLE_BINDINGS=OFF \
      -DLLVM_ENABLE_TELEMETRY=OFF \
      -DLLVM_ENABLE_LIBXML2=OFF \
      -DLLVM_ENABLE_LIBEDIT=OFF \
      -DLLVM_ENABLE_LIBPFM=OFF \
      -DLLVM_ENABLE_ZLIB=OFF \
      -DLLVM_ENABLE_ZSTD=OFF \
      -DLLVM_ENABLE_Z3_SOLVER=OFF \
      -DLLVM_ENABLE_PLUGINS=OFF \
      -DCLANG_ENABLE_STATIC_ANALYZER=OFF \
      -DLLVM_ENABLE_PER_TARGET_RUNTIME_DIR=OFF \
      -DRUNTIMES_CMAKE_ARGS="$( \
        printf '%s' \
          '-DCOMPILER_RT_BUILD_SANITIZERS=OFF;' \
          '-DCOMPILER_RT_BUILD_XRAY=OFF;' \
          '-DCOMPILER_RT_BUILD_LIBFUZZER=OFF;' \
          '-DCOMPILER_RT_BUILD_PROFILE=OFF;' \
          '-DCOMPILER_RT_BUILD_CTX_PROFILE=OFF;' \
          '-DCOMPILER_RT_BUILD_MEMPROF=OFF;' \
          '-DCOMPILER_RT_BUILD_ORC=OFF;' \
          '-DCOMPILER_RT_BUILD_GWP_ASAN=OFF;' \
          '-DLIBCXX_ENABLE_STATIC=OFF;' \
          '-DLIBCXXABI_ENABLE_STATIC=OFF;' \
          '-DLIBUNWIND_ENABLE_STATIC=OFF' \
      )" \
      -G Ninja; \
    cmake --build llvm/build --target clang lld runtimes; \
    for component in clang clang-resource-headers lld builtins runtimes; do \
      cmake --install llvm/build --component "$component" --strip; \
    done; \
    rm -rf llvm/build; \
    ldconfig; \
    mkdir cmake; \
    mkdir cmake/src; \
    tar xzf cmake.tar.gz -C cmake/src --strip-components=1; \
    mkdir cmake/build; \
    ( \
      cd cmake/build; \
      CC=/usr/local/bin/clang CXX=/usr/local/bin/clang++ \
      CXXFLAGS="-stdlib=libc++" \
      LDFLAGS="-L/usr/local/lib -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld --ld-path=/usr/local/bin/ld.lld" \
        ../src/bootstrap \
          --prefix=/usr/local \
          --parallel="$(nproc)" \
          -- -DBUILD_TESTING=OFF; \
    ); \
    make -C cmake/build -j"$(nproc)"; \
    make -C cmake/build install/strip; \
    rm -rf cmake/build; \
    mkdir ninja; \
    mkdir ninja/src; \
    tar xzf ninja.tar.gz -C ninja/src --strip-components=1; \
    mkdir ninja/build; \
    ( \
      cd ninja/build; \
      CXX=/usr/local/bin/clang++ \
      CXXFLAGS="-stdlib=libc++" \
      LDFLAGS="-L/usr/local/lib -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld --ld-path=/usr/local/bin/ld.lld" \
        python3 ../src/configure.py --bootstrap; \
    ); \
    install -Dm755 ninja/build/ninja /usr/local/bin/ninja; \
    strip /usr/local/bin/ninja; \
    rm -rf ninja/build; \
    mkdir llvm/build; \
    /usr/local/bin/cmake \
      -S llvm/src/llvm \
      -B llvm/build \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_C_COMPILER=/usr/local/bin/clang \
      -DCMAKE_CXX_COMPILER=/usr/local/bin/clang++ \
      -DCMAKE_CXX_FLAGS="-stdlib=libc++" \
      -DCMAKE_EXE_LINKER_FLAGS="-L/usr/local/lib -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld --ld-path=/usr/local/bin/ld.lld" \
      -DCMAKE_SHARED_LINKER_FLAGS="-L/usr/local/lib -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld --ld-path=/usr/local/bin/ld.lld" \
      -DCMAKE_MODULE_LINKER_FLAGS="-L/usr/local/lib -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld --ld-path=/usr/local/bin/ld.lld" \
      -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DLLVM_BUILD_LLVM_DYLIB=ON \
      -DLLVM_LINK_LLVM_DYLIB=ON \
      -DLLVM_ENABLE_PROJECTS="bolt;clang;clang-tools-extra;lld" \
      -DLLVM_ENABLE_RUNTIMES="compiler-rt;libcxx;libcxxabi;libunwind" \
      -DLLVM_TARGETS_TO_BUILD=Native \
      -DLLVM_INCLUDE_UTILS=OFF \
      -DLLVM_INCLUDE_EXAMPLES=OFF \
      -DLLVM_INCLUDE_TESTS=OFF \
      -DLLVM_INCLUDE_BENCHMARKS=OFF \
      -DLLVM_INCLUDE_DOCS=OFF \
      -DLLVM_ENABLE_BINDINGS=OFF \
      -DLLVM_ENABLE_TELEMETRY=OFF \
      -DLLVM_ENABLE_LIBXML2=OFF \
      -DLLVM_ENABLE_LIBEDIT=OFF \
      -DLLVM_ENABLE_LIBPFM=OFF \
      -DLLVM_ENABLE_ZLIB=OFF \
      -DLLVM_ENABLE_ZSTD=OFF \
      -DLLVM_ENABLE_Z3_SOLVER=OFF \
      -DCLANG_DEFAULT_CXX_STDLIB=libc++ \
      -DCLANG_DEFAULT_RTLIB=compiler-rt \
      -DCLANG_DEFAULT_UNWINDLIB=libunwind \
      -DCLANG_DEFAULT_LINKER=lld \
      -DLLVM_ENABLE_PER_TARGET_RUNTIME_DIR=OFF \
      -DRUNTIMES_CMAKE_ARGS="$( \
        printf '%s' \
          '-DCMAKE_EXE_LINKER_FLAGS=-L/usr/local/lib;' \
          '-DCMAKE_SHARED_LINKER_FLAGS=-L/usr/local/lib;' \
          '-DCMAKE_MODULE_LINKER_FLAGS=-L/usr/local/lib;' \
          '-DCOMPILER_RT_USE_BUILTINS_LIBRARY=ON;' \
          '-DCOMPILER_RT_USE_LLVM_UNWINDER=ON;' \
          '-DCOMPILER_RT_CXX_LIBRARY=libcxx;' \
          '-DSANITIZER_CXX_ABI=libc++;' \
          '-DSANITIZER_CXX_ABI_INTREE=ON;' \
          '-DLIBCXX_USE_COMPILER_RT=ON;' \
          '-DLIBCXX_HAS_ATOMIC_LIB=OFF;' \
          '-DLIBCXXABI_USE_COMPILER_RT=ON;' \
          '-DLIBCXXABI_USE_LLVM_UNWINDER=ON;' \
          '-DLIBUNWIND_USE_COMPILER_RT=ON' \
      )" \
      -G Ninja; \
    /usr/local/bin/cmake --build llvm/build; \
    /usr/local/bin/cmake --install llvm/build --strip; \
    ldconfig; \
    mkdir cmake/build; \
    ( \
      cd cmake/build; \
      CC=/usr/local/bin/clang CXX=/usr/local/bin/clang++ \
      CXXFLAGS="-stdlib=libc++" \
      LDFLAGS="-L/usr/local/lib -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld --ld-path=/usr/local/bin/ld.lld" \
        ../src/bootstrap \
          --prefix=/usr/local \
          --parallel="$(nproc)" \
          -- -DBUILD_TESTING=OFF; \
    ); \
    make -C cmake/build -j"$(nproc)"; \
    mkdir ninja/build; \
    ( \
      cd ninja/build; \
      CXX=/usr/local/bin/clang++ \
      CXXFLAGS="-stdlib=libc++" \
      LDFLAGS="-L/usr/local/lib -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld --ld-path=/usr/local/bin/ld.lld" \
        python3 ../src/configure.py --bootstrap; \
    ); \
    mkdir pkg; \
    DESTDIR="$PWD/pkg" /usr/local/bin/cmake --install llvm/build --strip; \
    DESTDIR="$PWD/pkg" make -C cmake/build install/strip; \
    install -Dm755 ninja/build/ninja pkg/usr/local/bin/ninja; \
    strip pkg/usr/local/bin/ninja; \
    printf '%s\n' '-L/usr/local/lib' > pkg/usr/local/bin/clang.cfg; \
    printf '%s\n' '-L/usr/local/lib' > pkg/usr/local/bin/clang++.cfg; \
    mkdir pkg/DEBIAN; \
    printf '%s\n' \
      'Package: build-toolchain-llvm' \
      "Version: ${LLVM_VERSION}+cmake${CMAKE_VERSION}+ninja${NINJA_VERSION}-1" \
      "Architecture: $(dpkg --print-architecture)" \
      'Maintainer: nobody <nobody@localhost>' \
      'Depends: libc6-dev, libssl3t64' \
      'Description: none' \
      > pkg/DEBIAN/control; \
    printf '%s\n' 'activate-noawait ldconfig' > pkg/DEBIAN/triggers; \
    mkdir /out; \
    dpkg-deb --root-owner-group --build pkg /out/build-toolchain-llvm.deb; \
    rm -rf llvm cmake ninja pkg *.tar.xz *.tar.gz

FROM scratch

COPY --from=builder /out/ /
