# SPDX-License-Identifier: MIT

FROM ubuntu:26.04 AS builder

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

ARG BINUTILS_VERSION=2.47
ARG BINUTILS_SHA256=154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff
ARG GCC_VERSION=16.2.0
ARG GCC_SHA256=e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e
ARG GMP_VERSION=6.3.0
ARG GMP_SHA256=a3c2b80201b89e68616f4ad30bc66aee4927c3ce50e33929ca819d5c43538898
ARG MPFR_VERSION=4.2.2
ARG MPFR_SHA256=b67ba0383ef7e8a8563734e2e889ef5ec3c3b898a01d00fa0a6869ad81c6ce01
ARG MPC_VERSION=1.4.1
ARG MPC_SHA256=91204cd32f164bd3b7c992d4a6a8ce6519511aadab30f78b6982d0bf8d73e931
ARG CMAKE_VERSION=4.5.1
ARG CMAKE_SERIES=4.5
ARG CMAKE_SHA256=a79bf33cbe05686fdf79c2bbbcfe5e8e62ad16d3d540fa737cbedfeed41fb69e
ARG NINJA_VERSION=1.13.2
ARG NINJA_SHA256=974d6b2f4eeefa25625d34da3cb36bdcebe7fbce40f4c16ac0835fd1c0cbae17

RUN apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      curl \
      libssl-dev \
      python3 \
      xz-utils; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN curl -fsSL --retry 3 -o binutils.tar.xz \
      "https://ftp.gnu.org/gnu/binutils/binutils-${BINUTILS_VERSION}.tar.xz"; \
    printf '%s  %s\n' "${BINUTILS_SHA256}" binutils.tar.xz | sha256sum -c; \
    curl -fsSL --retry 3 -o gcc.tar.xz \
      "https://ftp.gnu.org/gnu/gcc/gcc-${GCC_VERSION}/gcc-${GCC_VERSION}.tar.xz"; \
    printf '%s  %s\n' "${GCC_SHA256}" gcc.tar.xz | sha256sum -c; \
    curl -fsSL --retry 3 -o gmp.tar.xz \
      "https://ftp.gnu.org/gnu/gmp/gmp-${GMP_VERSION}.tar.xz"; \
    printf '%s  %s\n' "${GMP_SHA256}" gmp.tar.xz | sha256sum -c; \
    curl -fsSL --retry 3 -o mpfr.tar.xz \
      "https://ftp.gnu.org/gnu/mpfr/mpfr-${MPFR_VERSION}.tar.xz"; \
    printf '%s  %s\n' "${MPFR_SHA256}" mpfr.tar.xz | sha256sum -c; \
    curl -fsSL --retry 3 -o mpc.tar.xz \
      "https://ftp.gnu.org/gnu/mpc/mpc-${MPC_VERSION}.tar.xz"; \
    printf '%s  %s\n' "${MPC_SHA256}" mpc.tar.xz | sha256sum -c; \
    curl -fsSL --retry 3 -o cmake.tar.gz \
      "https://cmake.org/files/v${CMAKE_SERIES}/cmake-${CMAKE_VERSION}.tar.gz"; \
    printf '%s  %s\n' "${CMAKE_SHA256}" cmake.tar.gz | sha256sum -c; \
    curl -fsSL --retry 3 -o ninja.tar.gz \
      "https://github.com/ninja-build/ninja/archive/refs/tags/v${NINJA_VERSION}.tar.gz"; \
    printf '%s  %s\n' "${NINJA_SHA256}" ninja.tar.gz | sha256sum -c

RUN mkdir binutils; \
    mkdir binutils/src; \
    tar xJf binutils.tar.xz -C binutils/src --strip-components=1; \
    mkdir binutils/build; \
    ( \
      cd binutils/build; \
      ../src/configure \
        --prefix=/usr/local \
        --enable-default-hash-style=gnu \
        --enable-deterministic-archives \
        --enable-new-dtags \
        --enable-plugins \
        --enable-relro \
        --disable-multilib \
        --disable-nls \
        --disable-werror; \
    ); \
    make -C binutils/build -j"$(nproc)"; \
    make -C binutils/build install-strip; \
    rm -rf binutils/build; \
    mkdir gcc; \
    mkdir gcc/src; \
    tar xJf gcc.tar.xz -C gcc/src --strip-components=1; \
    mkdir gcc/src/gmp; \
    tar xJf gmp.tar.xz -C gcc/src/gmp --strip-components=1; \
    mkdir gcc/src/mpfr; \
    tar xJf mpfr.tar.xz -C gcc/src/mpfr --strip-components=1; \
    mkdir gcc/src/mpc; \
    tar xJf mpc.tar.xz -C gcc/src/mpc --strip-components=1; \
    mkdir gcc/build; \
    ( \
      cd gcc/build; \
      ../src/configure \
        --prefix=/usr/local \
        --enable-languages=c,c++ \
        --enable-checking=release \
        --enable-default-pie \
        --disable-bootstrap \
        --disable-multilib \
        --disable-nls \
        --with-as=/usr/local/bin/as \
        --with-ld=/usr/local/bin/ld \
        --with-gcc-major-version-only \
        --with-linker-hash-style=gnu; \
    ); \
    make -C gcc/build -j"$(nproc)" all-gcc all-target-libstdc++-v3 all-target-libgcc all-target-libatomic; \
    make -C gcc/build install-strip-gcc install-strip-target-libstdc++-v3 install-strip-target-libgcc install-strip-target-libatomic; \
    rm -rf gcc/build; \
    printf '%s\n' /usr/local/lib64 /usr/local/lib > /etc/ld.so.conf.d/000-local-lib.conf; \
    ldconfig; \
    mkdir binutils/build; \
    ( \
      cd binutils/build; \
      CC=/usr/local/bin/gcc CXX=/usr/local/bin/g++ \
        ../src/configure \
        --prefix=/usr/local \
        --enable-default-hash-style=gnu \
        --enable-deterministic-archives \
        --enable-new-dtags \
        --enable-plugins \
        --enable-relro \
        --disable-multilib \
        --disable-nls \
        --disable-werror; \
    ); \
    make -C binutils/build -j"$(nproc)"; \
    make -C binutils/build install-strip; \
    mkdir gcc/build; \
    ( \
      cd gcc/build; \
      CC=/usr/local/bin/gcc CXX=/usr/local/bin/g++ \
        ../src/configure \
        --prefix=/usr/local \
        --enable-languages=c,c++ \
        --enable-checking=release \
        --enable-default-pie \
        --disable-bootstrap \
        --disable-multilib \
        --disable-nls \
        --with-as=/usr/local/bin/as \
        --with-ld=/usr/local/bin/ld \
        --with-gcc-major-version-only \
        --with-linker-hash-style=gnu; \
    ); \
    make -C gcc/build -j"$(nproc)"; \
    make -C gcc/build install-strip; \
    ldconfig; \
    mkdir cmake; \
    mkdir cmake/src; \
    tar xzf cmake.tar.gz -C cmake/src --strip-components=1; \
    mkdir cmake/build; \
    ( \
      cd cmake/build; \
      CC=/usr/local/bin/gcc CXX=/usr/local/bin/g++ \
        ../src/bootstrap \
          --prefix=/usr/local \
          --parallel="$(nproc)" \
          -- -DBUILD_TESTING=OFF; \
    ); \
    make -C cmake/build -j"$(nproc)"; \
    mkdir ninja; \
    mkdir ninja/src; \
    tar xzf ninja.tar.gz -C ninja/src --strip-components=1; \
    mkdir ninja/build; \
    ( \
      cd ninja/build; \
      CXX=/usr/local/bin/g++ python3 ../src/configure.py --bootstrap; \
    ); \
    mkdir pkg; \
    DESTDIR="$PWD/pkg" make -C binutils/build install-strip; \
    DESTDIR="$PWD/pkg" make -C gcc/build install-strip; \
    DESTDIR="$PWD/pkg" make -C cmake/build install/strip; \
    install -Dm755 ninja/build/ninja pkg/usr/local/bin/ninja; \
    strip pkg/usr/local/bin/ninja; \
    mkdir pkg/etc; \
    mkdir pkg/etc/ld.so.conf.d; \
    cp /etc/ld.so.conf.d/000-local-lib.conf pkg/etc/ld.so.conf.d/; \
    mkdir pkg/DEBIAN; \
    printf '%s\n' \
      'Package: build-toolchain-gcc' \
      "Version: ${GCC_VERSION}+gmp${GMP_VERSION}+mpfr${MPFR_VERSION}+mpc${MPC_VERSION}+binutils${BINUTILS_VERSION}+cmake${CMAKE_VERSION}+ninja${NINJA_VERSION}-1" \
      "Architecture: $(dpkg --print-architecture)" \
      'Maintainer: nobody <nobody@localhost>' \
      'Depends: libc6-dev, libssl3t64' \
      'Description: none' \
      > pkg/DEBIAN/control; \
    printf '%s\n' 'activate-noawait ldconfig' > pkg/DEBIAN/triggers; \
    mkdir /out; \
    dpkg-deb --root-owner-group --build pkg /out/build-toolchain-gcc.deb; \
    rm -rf binutils gcc cmake ninja pkg *.tar.xz *.tar.gz

FROM scratch

COPY --from=builder /out/ /
