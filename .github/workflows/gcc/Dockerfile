# SPDX-License-Identifier: MIT

FROM ubuntu:26.04 AS builder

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

RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      curl \
      xz-utils; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /root

RUN set -eux; \
    curl -fsSL --retry 3 -o binutils.tar.xz \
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

COPY build.sh build.sh

RUN set -eux; \
    mkdir /out; \
    BINUTILS_TARBALL=binutils.tar.xz \
    GCC_TARBALL=gcc.tar.xz \
    GMP_TARBALL=gmp.tar.xz \
    MPFR_TARBALL=mpfr.tar.xz \
    MPC_TARBALL=mpc.tar.xz \
    OUTPUT=/out/gcc-local.deb \
      ./build.sh; \
    rm -rf binutils gcc pkg *.tar.xz build.sh

FROM scratch

COPY --from=builder /out/ /
