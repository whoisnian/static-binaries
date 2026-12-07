# syntax=docker.io/docker/dockerfile:1.25
# https://docs.docker.com/build/dockerfile/frontend/

ARG ALPINE_VERSION=3.25
ARG PACKAGE_PATH=main/postgresql19
ARG PACKAGE_NAME=postgresql19
ARG PACKAGE_VERSION=19.0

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

# postgresql19-client depends (8)
#   postgresql-common
#   so:libc.musl-x86_64.so.1
#   so:libcrypto.so.3 => libcrypto.a provided by openssl-libs-static
#   so:liblz4.so.1 => liblz4.a provided by lz4-static
#   so:libpq.so.5 => libpq.a built from source
#   so:libreadline.so.8 => libreadline.a provided by readline-static
#   so:libz.so.1 => libz.a provided by zlib-static
#   so:libzstd.so.1 => libzstd.a provided by zstd-static
# ./configure
#   --with-readline => libncursesw.a provided by ncurses-static
#   --with-libxml => libxml2.a provided by libxml2-static; liblzma.a provided by xz-static
#   --with-uuid=e2fs => libuuid.a provided by util-linux-static
ARG EXTRA_DEPS="libxml2-static lz4-static ncurses-static openssl-libs-static readline-static util-linux-static xz-static zlib-static zstd-static"

# STEP-1: install dependencies
COPY aports "${PACKAGE_PATH}"
RUN --mount=type=cache,target=/var/cache/apk,id=apk-$TARGETARCH,sharing=locked \
  cd "${PACKAGE_PATH}" && grep -q "pkgver=${PACKAGE_VERSION}" APKBUILD && echo 'pkgver matched' && \
  abuild -F deps && apk add ${EXTRA_DEPS}

# STEP-2: build executable
# LDFLAGS_EX
#   -lpq -lpgcommon_shlib -lpgport_shlib: from https://www.postgresql.org/message-id/CAAwAxZf456NwLKD4ZBpyDmPc5GFmGP%3Db5Vw7pTMY0v9R-%3D%2BDTA%40mail.gmail.com
#   -lreadline -lncursesw: from pkg-config --libs --static readline
# ./configure from https://www.postgresql.org/docs/19/install-make.html#CONFIGURE-OPTIONS-FEATURES
#   disable server side features and optional integrations, keep only psql/pg_dump
RUN --mount=type=cache,target=/var/cache/distfiles <<EOT
  set -ex
  cd "${PACKAGE_PATH}"
  export LDFLAGS_EX="-static -lpq -lpgcommon_shlib -lpgport_shlib -lreadline -lncursesw"
  sed -i APKBUILD -e 's|_default_ver=true|_default_ver=false|'
  sed -i APKBUILD -e '/patch -p1 .*\/external-libpq.patch.txt/d'
  sed -i APKBUILD -e 's|--with-llvm|--without-llvm|'
  sed -i APKBUILD -e 's|--with-perl|--without-perl|'
  sed -i APKBUILD -e 's|--with-python|--without-python|'
  sed -i APKBUILD -e 's|--with-tcl|--without-tcl|'
  sed -i APKBUILD -e 's|--with-ldap|--without-ldap|'
  sed -i APKBUILD -e 's|--with-liburing|--without-liburing|'
  sed -i APKBUILD -e 's|--with-libnuma|--without-libnuma|'
  sed -i APKBUILD -e 's|make world-bin man$|make -C src/interfaces/libpq\n\tmake -C src/bin/psql\n\tmake -C src/bin/pg_dump|'
  sed -i APKBUILD -e 's|make DESTDIR="\$pkgdir" install$|make DESTDIR="\$pkgdir" -C src/bin/psql install\n\tmake DESTDIR="\$pkgdir" -C src/bin/pg_dump install|'
  sed -i APKBUILD -e '/make -C doc\/src\/sgml DESTDIR/d'
  sed -i APKBUILD -e '/rmdir .*_docdir/d'
  sed -i APKBUILD -e '/^\t# Remove build directory paths/,/Makefile.global$/d'
  sed -i APKBUILD -e '/server_cmds/d'
  abuild -F fetch verify unpack prepare mkusers build package
EOT

# STEP-3: test executable
RUN --mount=type=cache,target=/var/cache/apk,id=apk-$TARGETARCH,sharing=locked \
  cd "${PACKAGE_PATH}" && apk del ${EXTRA_DEPS} && abuild -F undeps && \
  "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/libexec/${PACKAGE_NAME}/psql" --help && \
  file "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/libexec/${PACKAGE_NAME}/psql" | grep -q 'static-pie linked\|statically linked' && \
  strip "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/libexec/${PACKAGE_NAME}/psql" -o /usr/local/bin/psql && \
  "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/libexec/${PACKAGE_NAME}/pg_dump" --help && \
  file "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/libexec/${PACKAGE_NAME}/pg_dump" | grep -q 'static-pie linked\|statically linked' && \
  strip "/src/${PACKAGE_PATH}/pkg/${PACKAGE_NAME}/usr/libexec/${PACKAGE_NAME}/pg_dump" -o /usr/local/bin/pg_dump

# STEP-4: export executable
# https://docs.docker.com/reference/cli/docker/buildx/build/#local
FROM scratch
COPY --from=build /usr/local/bin/psql /usr/local/bin/pg_dump /
ENTRYPOINT ["/psql"]

########## CHANGES ##########
# 20261208:
#   * Upgrade postgresql17 to postgresql19 19.0
#   * Upgrade alpine image to 3.25
# 20260901:
#   * Upgrade postgresql17 to 17.11
#   * Upgrade alpine image to 3.24
# 20260227:
#   * Upgrade postgresql17 to 17.8
#   * Upgrade alpine image to 3.23
# 20251015:
#   * Upgrade postgresql17 to 17.6
# 20250531:
#   * Upgrade postgresql17 to 17.5
#   * Commit APKBUILD to git for reproducible build
# 20250401:
#   * Enable static build via LDFLAGS_EX
#   * Disable server-side fetures build via configure options
#   * Ignore install error for server_cmds not built
#   * Build and output only psql and pg_dump executables
