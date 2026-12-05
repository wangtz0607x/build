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

RUN apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      curl \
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
    printf '%s  %s\n' "${MPC_SHA256}" mpc.tar.xz | sha256sum -c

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
    mkdir pkg; \
    DESTDIR="$PWD/pkg" make -C binutils/build install-strip; \
    DESTDIR="$PWD/pkg" make -C gcc/build install-strip; \
    mkdir pkg/etc; \
    mkdir pkg/etc/ld.so.conf.d; \
    cp /etc/ld.so.conf.d/000-local-lib.conf pkg/etc/ld.so.conf.d/; \
    mkdir pkg/DEBIAN; \
    printf '%s\n' \
      'Package: gcc-local' \
      "Version: ${GCC_VERSION}+gmp${GMP_VERSION}+mpfr${MPFR_VERSION}+mpc${MPC_VERSION}+binutils${BINUTILS_VERSION}-1" \
      "Architecture: $(dpkg --print-architecture)" \
      'Maintainer: nobody <nobody@localhost>' \
      'Depends: libc6-dev' \
      'Description: none' \
      > pkg/DEBIAN/control; \
    printf '%s\n' 'activate-noawait ldconfig' > pkg/DEBIAN/triggers; \
    mkdir /out; \
    dpkg-deb --root-owner-group --build pkg /out/gcc-local.deb; \
    rm -rf binutils gcc pkg *.tar.xz

FROM scratch

COPY --from=builder /out/ /
