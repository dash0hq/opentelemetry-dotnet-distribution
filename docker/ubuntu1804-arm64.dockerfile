# SPDX-License-Identifier: Apache-2.0
#
# Ubuntu 18.04 (bionic) build container for the native tracer library
# (OpenTelemetry.AutoInstrumentation.Native.so), arm64 variant.
#
# arm64 counterpart of ubuntu1604-x64.dockerfile -- see that file's header
# for why this is a versioned, from-scratch file instead of a patched copy
# of upstream's docker/ubuntu1604.dockerfile. It used to be Ubuntu 16.04 as
# well, but upstream's native code needs C++20 (clang >= 10), and every
# aarch64 clang 10-12 build LLVM publishes requires glibc 2.27, which
# Ubuntu 16.04 (glibc 2.23) does not have. Only the compiler needs 2.27:
# the library links libstdc++ statically and its glibc symbol versions stay
# at or below 2.23, so it still runs on glibc 2.23. build-native.yml checks
# that on every build.
# Other than the base image and the LLVM/cmake tarball architectures, keep
# this file in sync with the x64 one.
#
# Built with the upstream commit under test as Docker build context (for
# the ./scripts/dotnet-install.sh COPY below) but this file, not upstream's,
# via `docker build -f <this file> <upstream-checkout-dir>`.

FROM arm64v8/ubuntu:18.04

RUN apt-get update && \
    apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    git \
    build-essential \
    gnupg \
    libicu-dev

# Refresh the CA bundle. Xenial's ca-certificates is too old to trust some
# modern TLS certs that later RUNs in this file talk to.
RUN curl -fsSL https://curl.se/ca/cacert.pem -o /etc/ssl/certs/ca-certificates.crt

# Install g++-9 from the ubuntu-toolchain-r PPA. [trusted=yes] skips fetching
# the PPA's signing key from keyserver.ubuntu.com, an extra network
# round-trip that was intermittently flaky from GitHub-Actions IP ranges.
RUN echo 'deb [trusted=yes] https://ppa.launchpadcontent.net/ubuntu-toolchain-r/test/ubuntu bionic main' > /etc/apt/sources.list.d/ubuntu-toolchain-r.list && \
    apt-get update && \
    apt-get install -y g++-9 && \
    update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-9 60 --slave /usr/bin/g++ g++ /usr/bin/g++-9

# Install clang from LLVM's GitHub releases, the same LLVM 12 as upstream
# and the x64 image (the native code needs -std=c++20). apt.llvm.org has
# no arm64 packages for old Ubuntu releases. LLVM's aarch64 binary requires
# glibc 2.27 to run, which is why this image is Ubuntu 18.04.
RUN mkdir -p /opt/llvm \
    && curl -fsSL https://github.com/llvm/llvm-project/releases/download/llvmorg-12.0.0/clang+llvm-12.0.0-aarch64-linux-gnu.tar.xz \
    | tar -xJ -C /opt/llvm --strip-components=1 \
    && ln -sf /opt/llvm/bin/clang /usr/bin/clang \
    && ln -sf /opt/llvm/bin/clang++ /usr/bin/clang++ \
    && clang --version

# Install cmake from Kitware's GitHub releases, the same version as the x64
# image (Ubuntu's own cmake is too old for the tracer).
RUN curl -fsSL https://github.com/Kitware/CMake/releases/download/v3.29.9/cmake-3.29.9-linux-aarch64.tar.gz \
    | tar -xz -C /usr/local --strip-components=1 \
    && ln -sf /usr/local/bin/cmake /usr/bin/cmake \
    && cmake --version

COPY ./scripts/dotnet-install.sh ./dotnet-install.sh

RUN chmod +x ./dotnet-install.sh \
    && ./dotnet-install.sh -v 9.0.316 --install-dir /usr/share/dotnet --no-path \
    && rm dotnet-install.sh

ENV IsLegacyUbuntu=true

WORKDIR /project
