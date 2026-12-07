# syntax=docker.io/docker/dockerfile:1.25
# https://docs.docker.com/build/dockerfile/frontend/

ARG ALPINE_VERSION=3.25
ARG PACKAGE_PATH=community/libqrencode
ARG PACKAGE_NAME=libqrencode
ARG PACKAGE_VERSION=4.1.1

FROM docker.io/library/alpine:${ALPINE_VERSION} AS build

# redeclare in build stage to inherit arguments from global scope
# https://docs.docker.com/build/building/variables/#scoping
ARG TARGETARCH
ARG ALPINE_VERSION
ARG PACKAGE_PATH
ARG PACKAGE_NAME
ARG PACKAGE_VERSION

# alpine-sdk: abuild git build-base(binutils file gcc g++ make libc-dev fortify-headers patch)
WORKDIR /src
RUN --mount=type=cache,target=/var/cache/apk,id=apk-$TARGETARCH,sharing=locked \
  ln -s /var/cache/apk /etc/apk/cache && apk upgrade && apk add alpine-sdk

# libqrencode-tools depends (3)
#   so:libc.musl-x86_64.so.1
#   so:libpng16.so.16 => libpng16.a provided by libpng-static
#   so:libqrencode.so.4
# libpng depends (2)
#   so:libc.musl-x86_64.so.1
#   so:libz.so.1 => libz.a provided by zlib-static
ARG EXTRA_DEPS="libpng-static zlib-static"

# STEP-1: install dependencies
COPY aports "${PACKAGE_PATH}"
RUN --mount=type=cache,target=/var/cache/apk,id=apk-$TARGETARCH,sharing=locked \
  cd "${PACKAGE_PATH}" && grep -q "pkgver=${PACKAGE_VERSION}" APKBUILD && echo 'pkgver matched' && \
  abuild -F deps && apk add ${EXTRA_DEPS}

# STEP-2: build executable
# https://stackoverflow.com/questions/29054273/libtool-is-discarding-static-flag
RUN --mount=type=cache,target=/var/cache/distfiles <<EOT
  set -ex
  cd "${PACKAGE_PATH}"
  export LDFLAGS=--static
  sed -i APKBUILD -e 's|./configure|PKG_CONFIG="pkg-config --static" ./configure --enable-static --disable-shared|'
  abuild -F fetch verify unpack prepare mkusers build package
EOT

# STEP-3: test executable
RUN --mount=type=cache,target=/var/cache/apk,id=apk-$TARGETARCH,sharing=locked \
  cd "${PACKAGE_PATH}" && apk del ${EXTRA_DEPS} && abuild -F undeps && \
  "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/bin/qrencode" --help && \
  file "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/bin/qrencode" | grep -q 'static-pie linked\|statically linked' && \
  strip "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/bin/qrencode" -o /usr/local/bin/qrencode

# STEP-4: export executable
# https://docs.docker.com/reference/cli/docker/buildx/build/#local
FROM scratch
COPY --from=build /usr/local/bin/qrencode /
ENTRYPOINT ["/qrencode"]

########## CHANGES ##########
# 20261208:
#   * Upgrade alpine image to 3.25
# 20260901:
#   * Upgrade alpine image to 3.24
# 20260227:
#   * Upgrade alpine image to 3.23
# 20251014:
#   * Enable static build via configure options
#   * Output only qrencode executable
#   * Commit APKBUILD to git for reproducible build
