# static-binaries
[![Release Status](https://github.com/whoisnian/static-binaries/actions/workflows/release.yml/badge.svg)](https://github.com/whoisnian/static-binaries/actions/workflows/release.yml)
[![Release Version](https://img.shields.io/github/v/release/whoisnian/static-binaries?label=version)](https://github.com/whoisnian/static-binaries/releases/latest)

Build static binaries based on Alpine Linux packages.

## Binaries
Last build: `2026-12-08T18:59:50Z` with Alpine Linux `v3.25`

| binary       | package                                                                                               | version  | download                                                                                                                                                                                                                                            |
| ------------ | ----------------------------------------------------------------------------------------------------- | -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| fio          | [community/fio](https://pkgs.alpinelinux.org/package/edge/community/x86_64/fio)                       | 3.43     | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/fio_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/fio_v20261208.0_linux_arm64)                   |
| qrencode     | [community/libqrencode](https://pkgs.alpinelinux.org/package/edge/community/x86_64/libqrencode-tools) | 4.1.1    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/qrencode_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/qrencode_v20261208.0_linux_arm64)         |
| redis-cli    | [community/redis](https://pkgs.alpinelinux.org/package/edge/community/x86_64/redis)                   | 8.8.1    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/redis-cli_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/redis-cli_v20261208.0_linux_arm64)       |
| vim          | [community/vim](https://pkgs.alpinelinux.org/package/edge/community/x86_64/vim)                       | 9.2.1352 | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/vim_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/vim_v20261208.0_linux_arm64)                   |
| xxd          | [community/vim](https://pkgs.alpinelinux.org/package/edge/community/x86_64/xxd)                       | 9.2.1352 | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/xxd_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/xxd_v20261208.0_linux_arm64)                   |
| 7z           | [main/7zip](https://pkgs.alpinelinux.org/package/edge/main/x86_64/7zip)                               | 26.06    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/7z_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/7z_v20261208.0_linux_arm64)                     |
| curl         | [main/curl](https://pkgs.alpinelinux.org/package/edge/main/x86_64/curl)                               | 8.23.0   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/curl_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/curl_v20261208.0_linux_arm64)                 |
| htop         | [main/htop](https://pkgs.alpinelinux.org/package/edge/main/x86_64/htop)                               | 3.5.3    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/htop_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/htop_v20261208.0_linux_arm64)                 |
| iperf3       | [main/iperf3](https://pkgs.alpinelinux.org/package/edge/main/x86_64/iperf3)                           | 3.22.1   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/iperf3_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/iperf3_v20261208.0_linux_arm64)             |
| ss           | [main/iproute2](https://pkgs.alpinelinux.org/package/edge/main/x86_64/iproute2-ss)                    | 7.3.0    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/ss_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/ss_v20261208.0_linux_arm64)                     |
| jq           | [main/jq](https://pkgs.alpinelinux.org/package/edge/main/x86_64/jq)                                   | 1.8.2    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/jq_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/jq_v20261208.0_linux_arm64)                     |
| lsof         | [main/lsof](https://pkgs.alpinelinux.org/package/edge/main/x86_64/lsof)                               | 4.99.7   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/lsof_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/lsof_v20261208.0_linux_arm64)                 |
| mariadb      | [main/mariadb](https://pkgs.alpinelinux.org/package/edge/main/x86_64/mariadb-client)                  | 11.8.10  | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mariadb_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mariadb_v20261208.0_linux_arm64)           |
| mariadb-dump | [main/mariadb](https://pkgs.alpinelinux.org/package/edge/main/x86_64/mariadb-client)                  | 11.8.10  | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mariadb-dump_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mariadb-dump_v20261208.0_linux_arm64) |
| nano         | [main/nano](https://pkgs.alpinelinux.org/package/edge/main/x86_64/nano)                               | 9.3      | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nano_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nano_v20261208.0_linux_arm64)                 |
| nc           | [main/netcat-openbsd](https://pkgs.alpinelinux.org/package/edge/main/x86_64/netcat-openbsd)           | 1.234-1  | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nc_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nc_v20261208.0_linux_arm64)                     |
| nmap         | [main/nmap](https://pkgs.alpinelinux.org/package/edge/main/x86_64/nmap)                               | 7.992    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nmap_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nmap_v20261208.0_linux_arm64)                 |
| nping        | [main/nmap](https://pkgs.alpinelinux.org/package/edge/main/x86_64/nmap-nping)                         | 7.992    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nping_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/nping_v20261208.0_linux_arm64)               |
| pigz         | [main/pigz](https://pkgs.alpinelinux.org/package/edge/main/x86_64/pigz)                               | 2.8      | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/pigz_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/pigz_v20261208.0_linux_arm64)                 |
| psql         | [main/postgresql19](https://pkgs.alpinelinux.org/package/edge/main/x86_64/postgresql19-client)        | 19.0     | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/psql_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/psql_v20261208.0_linux_arm64)                 |
| pg_dump      | [main/postgresql19](https://pkgs.alpinelinux.org/package/edge/main/x86_64/postgresql19-client)        | 19.0     | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/pg_dump_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/pg_dump_v20261208.0_linux_arm64)           |
| ps           | [main/procps-ng](https://pkgs.alpinelinux.org/package/edge/main/x86_64/procps-ng)                     | 4.0.7    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/ps_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/ps_v20261208.0_linux_arm64)                     |
| rsync        | [main/rsync](https://pkgs.alpinelinux.org/package/edge/main/x86_64/rsync)                             | 3.5.2    | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/rsync_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/rsync_v20261208.0_linux_arm64)               |
| socat        | [main/socat](https://pkgs.alpinelinux.org/package/edge/main/x86_64/socat)                             | 1.8.1.3  | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/socat_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/socat_v20261208.0_linux_arm64)               |
| sqlite3      | [main/sqlite](https://pkgs.alpinelinux.org/package/edge/main/x86_64/sqlite)                           | 3.54.1   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/sqlite3_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/sqlite3_v20261208.0_linux_arm64)           |
| strace       | [main/strace](https://pkgs.alpinelinux.org/package/edge/main/x86_64/strace)                           | 7.2      | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/strace_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/strace_v20261208.0_linux_arm64)             |
| tcpdump      | [main/tcpdump](https://pkgs.alpinelinux.org/package/edge/main/x86_64/tcpdump)                         | 4.99.7   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/tcpdump_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/tcpdump_v20261208.0_linux_arm64)           |
| wget         | [main/wget](https://pkgs.alpinelinux.org/package/edge/main/x86_64/wget)                               | 1.25.0   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/wget_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/wget_v20261208.0_linux_arm64)                 |
| mysql80      | [custom/mysql80](https://aur.archlinux.org/packages/mysql80)                                          | 8.0.45   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysql80_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysql80_v20261208.0_linux_arm64)           |
| mysqldump80  | [custom/mysql80](https://aur.archlinux.org/packages/mysql80)                                          | 8.0.45   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysqldump80_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysqldump80_v20261208.0_linux_arm64)   |
| mysql84      | [custom/mysql84](https://aur.archlinux.org/packages/mysql84)                                          | 8.4.10   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysql84_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysql84_v20261208.0_linux_arm64)           |
| mysqldump84  | [custom/mysql84](https://aur.archlinux.org/packages/mysql84)                                          | 8.4.10   | [amd64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysqldump84_v20261208.0_linux_amd64) / [arm64](https://github.com/whoisnian/static-binaries/releases/download/v20261208.0/mysqldump84_v20261208.0_linux_arm64)   |

## Tested Linux
| name         | arch    | kernel                         | libc       |
| ------------ | ------- | ------------------------------ | ---------- |
| Arch Linux   | x86_64  | 7.3.6-arch1-2                  | glibc 2.44 |
| Debian 13    | x86_64  | 6.12.121+deb13-cloud-amd64     | glibc 2.41 |
| Debian 12    | x86_64  | 6.1.0-57-cloud-amd64           | glibc 2.36 |
| Ubuntu 26.04 | x86_64  | 7.0.0-44-generic               | glibc 2.43 |
| Ubuntu 24.04 | x86_64  | 6.8.0-147-generic              | glibc 2.39 |
| Ubuntu 22.04 | x86_64  | 5.15.0-203-generic             | glibc 2.35 |
| Ubuntu 20.04 | x86_64  | 5.4.0-216-generic              | glibc 2.31 |
| Ubuntu 18.04 | x86_64  | 4.15.0-212-generic             | glibc 2.27 |
| Alpine 3.25  | x86_64  | 7.3.7-1-virt                   | musl 1.2.6 |
| Alpine 3.24  | x86_64  | 6.18.60-0-virt                 | musl 1.2.6 |
| Alpine 3.23  | x86_64  | 6.18.60-0-virt                 | musl 1.2.5 |
| CentOS 7     | x86_64  | 3.10.0-1160.80.1.el7.x86_64    | glibc 2.17 |
| Rocky 8.10   | x86_64  | 4.18.0-553.el8_10.x86_64       | glibc 2.28 |
| Rocky 9.9    | x86_64  | 5.14.0-741.22.1.el9_9.x86_64   | glibc 2.34 |
| Rocky 10.3   | x86_64  | 6.12.0-264.16.1.el10_3.x86_64  | glibc 2.39 |
| Debian 13    | aarch64 | 6.12.121+deb13-cloud-arm64     | glibc 2.41 |
| Debian 12    | aarch64 | 6.1.0-57-cloud-arm64           | glibc 2.36 |
| Ubuntu 26.04 | aarch64 | 7.0.0-44-generic               | glibc 2.43 |
| Ubuntu 24.04 | aarch64 | 6.8.0-147-generic              | glibc 2.39 |
| Ubuntu 22.04 | aarch64 | 5.15.0-203-generic             | glibc 2.35 |
| Ubuntu 20.04 | aarch64 | 5.4.0-216-generic              | glibc 2.31 |
| Ubuntu 18.04 | aarch64 | 4.15.0-212-generic             | glibc 2.27 |
| Alpine 3.25  | aarch64 | 7.3.7-1-virt                   | musl 1.2.6 |
| Alpine 3.24  | aarch64 | 6.18.60-0-virt                 | musl 1.2.6 |
| Alpine 3.23  | aarch64 | 6.18.60-0-virt                 | musl 1.2.5 |
| CentOS 7     | aarch64 | 4.18.0-348.20.1.el7.aarch64    | glibc 2.17 |
| Rocky 8.10   | aarch64 | 4.18.0-553.el8_10.aarch64      | glibc 2.28 |
| Rocky 9.9    | aarch64 | 5.14.0-741.22.1.el9_9.aarch64  | glibc 2.34 |
| Rocky 10.3   | aarch64 | 6.12.0-264.16.1.el10_3.aarch64 | glibc 2.39 |

* name: `cat /etc/os-release`
* arch: `uname --machine`
* kernel: `uname --kernel-release`
* libc: `ldd --version`

## Build Release
```sh
# example: build static wget binary for current platform
docker build -o=dist main/wget

# example: build for another platform (not fully tested, use with caution)
docker build --platform linux/386 -o=dist main/wget     # build linux/386 on amd64 host
docker build --platform linux/arm/v7 -o=dist main/wget  # build linux/arm/v7 on arm64 host
```

## Development
```sh
# use docker as build environment
mkdir -p src-gitignore apk-gitignore archive-gitignore
docker run --rm -it \
  -v ./src-gitignore:/src \
  -v ./apk-gitignore:/var/cache/apk \
  -v ./archive-gitignore:/var/cache/distfiles \
  alpine:3.25 sh

# prepare development dependencies
ln -s /var/cache/apk /etc/apk/cache
apk upgrade && apk add alpine-sdk git nano
git clone https://github.com/whoisnian/static-binaries.git /src

# example: manually run htop build commands in the Dockerfile
cd /src/main/htop/aports
abuild -F deps
apk add ncurses-static
sed -i APKBUILD -e 's|./configure|./configure --enable-static|'
abuild -F fetch verify unpack prepare mkusers build package

./pkg/htop/usr/bin/htop --help
```

## Reference
* [Creating an Alpine package](https://wiki.alpinelinux.org/wiki/Creating_an_Alpine_package)
* [Alpine Linux aports repository](https://gitlab.alpinelinux.org/alpine/aports)
* [Arch build system repository](https://gitlab.archlinux.org/archlinux/packaging/packages)
* [Arch User Repository](https://aur.archlinux.org/packages)
* [Debian packaging repository](https://salsa.debian.org/debian)
* [Beyond Linux From Scratch Book](https://www.linuxfromscratch.org/blfs/view/stable-systemd/)
