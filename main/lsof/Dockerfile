# syntax=docker.io/docker/dockerfile:1.25
# https://docs.docker.com/build/dockerfile/frontend/

ARG ALPINE_VERSION=3.25
ARG PACKAGE_PATH=main/lsof
ARG PACKAGE_NAME=lsof
ARG PACKAGE_VERSION=4.99.7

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

# lsof depends (1)
#   so:libc.musl-x86_64.so.1
ARG EXTRA_DEPS="--version"

# STEP-1: install dependencies
COPY aports "${PACKAGE_PATH}"
RUN --mount=type=cache,target=/var/cache/apk,id=apk-$TARGETARCH,sharing=locked \
  cd "${PACKAGE_PATH}" && grep -q "pkgver=${PACKAGE_VERSION}" APKBUILD && echo 'pkgver matched' && \
  abuild -F deps && apk add ${EXTRA_DEPS}

# STEP-2: build executable
RUN --mount=type=cache,target=/var/cache/distfiles <<EOT
  set -ex
  cd "${PACKAGE_PATH}"
  export LSOF_CFGL=-static
  abuild -F fetch verify unpack prepare mkusers build package
EOT

# STEP-3: test executable
RUN --mount=type=cache,target=/var/cache/apk,id=apk-$TARGETARCH,sharing=locked \
  cd "${PACKAGE_PATH}" && apk del ${EXTRA_DEPS} && abuild -F undeps && \
  "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/bin/lsof" -h && \
  file "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/bin/lsof" | grep -q 'static-pie linked\|statically linked' && \
  strip "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/bin/lsof" -o /usr/local/bin/lsof

# STEP-4: export executable
# https://docs.docker.com/reference/cli/docker/buildx/build/#local
FROM scratch
COPY --from=build /usr/local/bin/lsof /
ENTRYPOINT ["/lsof"]

########## CHANGES ##########
# 20261208:
#   * Upgrade lsof to 4.99.7
#   * Upgrade alpine image to 3.25
# 20260901:
#   * Upgrade lsof to 4.99.6
#   * Upgrade alpine image to 3.24
# 20260227:
#   * Upgrade lsof to 4.99.5
#   * Upgrade alpine image to 3.23
# 20250531:
#   * Upgrade alpine image to 3.22
#   * Commit APKBUILD to git for reproducible build
# 20250403:
#   * Enable static build via LSOF_CFGL
