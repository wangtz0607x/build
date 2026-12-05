#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

mkdir binutils

mkdir binutils/src
tar xJf "${BINUTILS_TARBALL}" -C binutils/src --strip-components=1

mkdir binutils/build
(
  cd binutils/build
  ../src/configure \
    --prefix=/usr/local \
    --enable-default-hash-style=gnu \
    --enable-deterministic-archives \
    --enable-new-dtags \
    --enable-plugins \
    --enable-relro \
    --disable-multilib \
    --disable-nls \
    --disable-werror
)

make -C binutils/build -j"$(nproc)"

make -C binutils/build install-strip

mkdir gcc

mkdir gcc/src
tar xJf "${GCC_TARBALL}" -C gcc/src --strip-components=1

mkdir gcc/src/gmp
tar xJf "${GMP_TARBALL}" -C gcc/src/gmp --strip-components=1

mkdir gcc/src/mpfr
tar xJf "${MPFR_TARBALL}" -C gcc/src/mpfr --strip-components=1

mkdir gcc/src/mpc
tar xJf "${MPC_TARBALL}" -C gcc/src/mpc --strip-components=1

mkdir gcc/build
(
  cd gcc/build
  ../src/configure \
    --prefix=/usr/local \
    --enable-languages=c,c++ \
    --enable-checking=release \
    --enable-default-pie \
    --disable-multilib \
    --disable-nls \
    --with-as=/usr/local/bin/as \
    --with-ld=/usr/local/bin/ld \
    --with-gcc-major-version-only \
    --with-linker-hash-style=gnu
)

make -C gcc/build -j"$(nproc)" bootstrap2

mkdir pkg

DESTDIR="$PWD/pkg" make -C gcc/build install-strip
DESTDIR="$PWD/pkg" make -C binutils/build install-strip

mkdir pkg/etc
mkdir pkg/etc/ld.so.conf.d

cat > pkg/etc/ld.so.conf.d/000-local-lib.conf <<EOF
/usr/local/lib64
/usr/local/lib
EOF

mkdir pkg/DEBIAN

cat > pkg/DEBIAN/control <<EOF
Package: gcc-local
Version: ${GCC_VERSION}+binutils${BINUTILS_VERSION}+gmp${GMP_VERSION}+mpfr${MPFR_VERSION}+mpc${MPC_VERSION}-1
Architecture: $(dpkg --print-architecture)
Maintainer: nobody <nobody@localhost>
Depends: libc6-dev
Description: none
EOF

cat > pkg/DEBIAN/triggers <<EOF
activate-noawait ldconfig
EOF

dpkg-deb --root-owner-group --build pkg "${OUTPUT}"
