# SPDX-License-Identifier: MIT

FROM ubuntu:26.04 AS builder

ARG LLVM_VERSION=23.1.1
ARG LLVM_SHA256=ebe9be46fe8756d58c5b198ffad0fa2a766257add81a4dc52179bfacc7888ee6

RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      cmake \
      curl \
      ninja-build \
      python3 \
      xz-utils; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /root

RUN set -eux; \
    curl -fsSL --retry 3 -o llvm.tar.xz \
      "https://github.com/llvm/llvm-project/releases/download/llvmorg-${LLVM_VERSION}/llvm-project-${LLVM_VERSION}.src.tar.xz"; \
    printf '%s  %s\n' "${LLVM_SHA256}" llvm.tar.xz | sha256sum -c

COPY build.sh build.sh

RUN set -eux; \
    mkdir /out; \
    LLVM_TARBALL=llvm.tar.xz \
    OUTPUT=/out/llvm-local.deb \
      ./build.sh; \
    rm -rf src build pkg *.tar.xz build.sh

FROM scratch

COPY --from=builder /out/ /
