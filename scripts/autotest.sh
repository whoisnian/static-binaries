#!/usr/bin/env bash
#########################################################################
# scripts/autotest.sh runs scripts/test.sh inside cloud VMs launched by [virt-launcher](https://github.com/whoisnian/virt-launcher).
# It needs libvirt/virsh/virt-install, Docker for the redis/mysql/postgres sidecars, and an unencrypted SSH private key; virt-launcher injects the matching public key into each VM.
# 
# ./scripts/autotest.sh --arch amd64 # test amd64 VMs with release artifacts already in ~/Share
# ./scripts/autotest.sh --arch amd64 --os debian13,alpinelinux3.25 # test selected systems
# ./scripts/autotest.sh --arch amd64 --version v20261208.0 # download release assets with gh when the artifact zips are missing
# ./scripts/autotest.sh --arch arm64 # arm64: prefer an arm64 host; emulation on amd64 is slow
# ./scripts/autotest.sh --arch amd64 --update-readme # replace the README Tested Linux table with the systems that passed
# 
# Results are written to `test-results/<timestamp>/` as `summary.tsv`, `summary.md` and per-VM logs. Run `scripts/autotest.sh --help` for all options.
#########################################################################

set -u

########## environment variables ##########
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SOURCE_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
VIRT_LAUNCHER=${VIRT_LAUNCHER:-$SOURCE_DIR/../virt-launcher/output/virt-launcher}
SSH_KEY=${SSH_KEY:-$HOME/.ssh/id_ed25519}
TEST_SCRIPT=${TEST_SCRIPT:-$SCRIPT_DIR/test.sh}
SHARE_DIR=${SHARE_DIR:-$HOME/Share}
WORK_DIR=${WORK_DIR:-$SOURCE_DIR/test-work}
RESULTS_ROOT=${RESULTS_ROOT:-$SOURCE_DIR/test-results}
VM_NAME_PREFIX=${VM_NAME_PREFIX:-sbtest}
VM_CPU=${VM_CPU:-4}
VM_MEM=${VM_MEM:-4096}
VM_SIZE=${VM_SIZE:-20G}
VM_CPUM=${VM_CPUM:-}
VM_BOOT=${VM_BOOT:-}
WAIT_TIMEOUT=${WAIT_TIMEOUT:-}
BOOT_TIMEOUT=${BOOT_TIMEOUT:-600}
TEST_TIMEOUT=${TEST_TIMEOUT:-1800}
START_SIDECARS=${START_SIDECARS:-1}
KEEP_VM=${KEEP_VM:-0}
UPDATE_README=${UPDATE_README:-0}
DRY_RUN=${DRY_RUN:-0}
ARCHS=${ARCHS:-}
OS_FILTER=${OS_FILTER:-}
VERSION=${VERSION:-}
AMD64_ZIP=${AMD64_ZIP:-$SHARE_DIR/static-binaries-artifact-amd64.zip}
ARM64_ZIP=${ARM64_ZIP:-$SHARE_DIR/static-binaries-artifact-arm64.zip}
REDIS_CONN_OPTS=${REDIS_CONN_OPTS:-}
MYSQL_CONN_OPTS=${MYSQL_CONN_OPTS:-}
POSTGRES_CONN_OPTS=${POSTGRES_CONN_OPTS:-}

MATRIX_AMD64="archlinux debian13 debian12 ubuntu26.04 ubuntu24.04 ubuntu22.04 ubuntu20.04 ubuntu18.04 alpinelinux3.25 alpinelinux3.24 alpinelinux3.23 centos7.0 rocky10 rocky9 rocky8"
MATRIX_ARM64="debian13 debian12 ubuntu26.04 ubuntu24.04 ubuntu22.04 ubuntu20.04 ubuntu18.04 alpinelinux3.25 alpinelinux3.24 alpinelinux3.23 centos7.0 rocky10 rocky9 rocky8"

RUN_ID=$(date +%Y%m%d-%H%M%S)
RESULTS_DIR=$RESULTS_ROOT/$RUN_ID
SUMMARY_TSV=$RESULTS_DIR/summary.tsv
SUMMARY_MD=$RESULTS_DIR/summary.md
CURRENT_VM=""
LAST_STATUS=""
STARTED_REDIS=0
STARTED_MYSQL=0
STARTED_POSTGRES=0

########## common functions ##########
function log_i() { echo -e "$(date +'%Y%m%d %H:%M:%S') \033[32m[I] $1\033[0m"; }
function log_w() { echo -e "$(date +'%Y%m%d %H:%M:%S') \033[33m[W] $1\033[0m"; }
function log_e() { echo -e "$(date +'%Y%m%d %H:%M:%S') \033[31m[E] $1\033[0m"; }
function log_f() { echo -e "$(date +'%Y%m%d %H:%M:%S') \033[31m[F] $1\033[0m" && exit 1; }

function usage() {
  cat <<'EOF'
Usage: scripts/autotest.sh [options]

Run scripts/test.sh inside virt-launcher cloud VMs and record the results.

Options:
  -a, --arch ARCH        amd64, arm64, or all (default: host architecture)
  -o, --os LIST          comma-separated OS ids, e.g. debian13,alpinelinux3.25
                         (default: the matrix defined in this script)
      --amd64-zip PATH   release artifact zip for amd64
      --arm64-zip PATH   release artifact zip for arm64
      --version TAG      download release assets for TAG when zips are missing
      --work-dir DIR     extracted artifacts and staging dir (default: test-work)
      --results-dir DIR  results root (default: test-results)
      --ssh-key PATH     SSH private key (default: ~/.ssh/id_ed25519)
      --virt-launcher P  virt-launcher executable
      --vm-name PREFIX   VM name prefix (default: sbtest)
      --cpu N            vCPUs per VM (default: 4)
      --mem MB           memory per VM (default: 4096)
      --size SIZE        disk size per VM (default: 20G)
      --cpum MODEL       CPU model for the guest (virt-launcher -cpum)
      --boot OPTS        boot options for the guest (virt-launcher -boot)
      --wait-timeout S   first-boot power-off timeout in seconds (virt-launcher -wait)
      --boot-timeout S   seconds to wait for SSH (default: 600)
      --test-timeout S   seconds per test.sh run (default: 1800)
      --no-sidecars      do not start redis/mysql/postgres containers
      --keep-vm          keep VMs after a failed test (for debugging)
      --update-readme    replace README Tested Linux table with PASS results
      --dry-run          print the planned matrix and exit
  -h, --help             show this help
EOF
}

function cleanup() {
  [ -n "$CURRENT_VM" ] && cleanup_vm "$CURRENT_VM"
  [ "$STARTED_REDIS" -eq 1 ] && docker rm -f sb-autotest-redis >/dev/null 2>&1 || true
  [ "$STARTED_MYSQL" -eq 1 ] && docker rm -f sb-autotest-mysql >/dev/null 2>&1 || true
  [ "$STARTED_POSTGRES" -eq 1 ] && docker rm -f sb-autotest-postgres >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM

########## argument parsing ##########
while [ $# -gt 0 ]; do
  case "$1" in
    -a|--arch) ARCHS=${2:-}; shift 2 ;;
    -o|--os) OS_FILTER=${2:-}; shift 2 ;;
    --amd64-zip) AMD64_ZIP=${2:-}; shift 2 ;;
    --arm64-zip) ARM64_ZIP=${2:-}; shift 2 ;;
    --version) VERSION=${2:-}; shift 2 ;;
    --work-dir) WORK_DIR=${2:-}; shift 2 ;;
    --results-dir) RESULTS_ROOT=${2:-}; shift 2 ;;
    --ssh-key) SSH_KEY=${2:-}; shift 2 ;;
    --virt-launcher) VIRT_LAUNCHER=${2:-}; shift 2 ;;
    --vm-name) VM_NAME_PREFIX=${2:-}; shift 2 ;;
    --cpu) VM_CPU=${2:-}; shift 2 ;;
    --mem) VM_MEM=${2:-}; shift 2 ;;
    --size) VM_SIZE=${2:-}; shift 2 ;;
    --cpum) VM_CPUM=${2:-}; shift 2 ;;
    --boot) VM_BOOT=${2:-}; shift 2 ;;
    --wait-timeout) WAIT_TIMEOUT=${2:-}; shift 2 ;;
    --boot-timeout) BOOT_TIMEOUT=${2:-}; shift 2 ;;
    --test-timeout) TEST_TIMEOUT=${2:-}; shift 2 ;;
    --no-sidecars) START_SIDECARS=0; shift ;;
    --keep-vm) KEEP_VM=1; shift ;;
    --update-readme) UPDATE_README=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) log_f "unknown argument: $1" ;;
  esac
done

########## prerequisites ##########
if [ -z "$ARCHS" ]; then
  case "$(uname -m)" in
    x86_64|amd64) ARCHS=amd64 ;;
    aarch64|arm64) ARCHS=arm64 ;;
    *) log_f "unsupported host architecture: $(uname -m); use --arch" ;;
  esac
fi
case "$ARCHS" in
  all) ARCHS="amd64 arm64" ;;
  amd64|arm64) ;;
  *) log_f "--arch must be amd64, arm64, or all" ;;
esac

for cmd in ssh ssh-keygen tar unzip virsh timeout; do
  command -v "$cmd" >/dev/null 2>&1 || log_f "missing command: $cmd"
done
[ -x "$VIRT_LAUNCHER" ] || log_f "virt-launcher not found or not executable: $VIRT_LAUNCHER"
[ -f "$SSH_KEY" ] || log_f "SSH private key not found: $SSH_KEY"
[ -f "$TEST_SCRIPT" ] || log_f "test script not found: $TEST_SCRIPT"

if [ "$START_SIDECARS" -eq 1 ]; then
  command -v docker >/dev/null 2>&1 || log_f "docker is required for sidecar services"
fi

mkdir -p "$WORK_DIR"
SSH_PUB_KEY=""
if [ "$DRY_RUN" -eq 0 ]; then
  SSH_PUB_KEY=$WORK_DIR/id_ed25519.pub
  ssh-keygen -y -P '' -f "$SSH_KEY" >"$SSH_PUB_KEY" 2>/dev/null || \
    log_f "SSH key is not a usable unencrypted private key: $SSH_KEY"
  [ -s "$SSH_PUB_KEY" ] || log_f "failed to derive SSH public key"
fi


########## helpers ##########
function matrix_for_arch() {
  case "$1" in
    amd64) echo "$MATRIX_AMD64" ;;
    arm64) echo "$MATRIX_ARM64" ;;
  esac
}

if [ "$DRY_RUN" -eq 1 ]; then
  log_i "arch: $ARCHS"
  log_i "results: $RESULTS_DIR"
  for arch in $ARCHS; do
    if [ -n "$OS_FILTER" ]; then
      oses=$(echo "$OS_FILTER" | tr ',' ' ')
    else
      oses=$(matrix_for_arch "$arch")
    fi
    for os in $oses; do
      echo "  $arch $os -> $VM_NAME_PREFIX-${os//./-}-$arch"
    done
  done
  exit 0
fi

mkdir -p "$RESULTS_DIR"
printf 'os\tarch\tstatus\tduration_s\tname\tmachine\tkernel\tlibc\tlog\n' >"$SUMMARY_TSV"
printf '| name | arch | kernel | libc |\n| --- | --- | --- | --- |\n' >"$SUMMARY_MD"

function virsh_do() { virsh --connect qemu:///system "$@"; }

function cleanup_vm() {
  local name=$1
  virsh_do destroy --domain "$name" >/dev/null 2>&1 || true
  virsh_do undefine --domain "$name" --remove-all-storage --nvram >/dev/null 2>&1 || \
    virsh_do undefine --domain "$name" --remove-all-storage >/dev/null 2>&1 || true
}

function finish_failed_vm() {
  local name=$1
  if [ "$KEEP_VM" -eq 1 ]; then
    log_w "keeping VM $name for debugging"
    CURRENT_VM=""
  else
    cleanup_vm "$name"
    CURRENT_VM=""
  fi
}

function os_user() {
  case "$1" in
    alpinelinux*) echo alpine ;;
    archlinux) echo arch ;;
    centos7.0) echo centos ;;
    centos-stream*) echo cloud-user ;;
    debian*) echo debian ;;
    fedora*) echo fedora ;;
    rocky*) echo rocky ;;
    ubuntu*) echo ubuntu ;;
    *) echo "" ;;
  esac
}

function os_sudo_cmd() {
  case "$1" in
    alpinelinux*) echo doas ;;
    *) echo "sudo -n" ;;
  esac
}

function os_prepare() {
  case "$1" in
    alpinelinux*) echo "doas apk add --no-cache bash sudo util-linux" ;;
    *) echo "" ;;
  esac
}

function os_legacy_ssh() {
  case "$1" in
    centos7.0|ubuntu18.04|ubuntu20.04) echo 1 ;;
    *) echo 0 ;;
  esac
}

function ssh_opts_for() {
  SSH_OPTS=(
    -i "$SSH_KEY"
    -o IdentitiesOnly=yes
    -o BatchMode=yes
    -o StrictHostKeyChecking=no
    -o UserKnownHostsFile=/dev/null
    -o ConnectTimeout=10
    -o ServerAliveInterval=15
    -o ServerAliveCountMax=4
  )
  if [ "$(os_legacy_ssh "$1")" = "1" ]; then
    SSH_OPTS+=(-o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa)
  fi
}

function get_vm_ips() {
  local name=$1
  {
    virsh_do domifaddr --domain "$name" --source arp 2>/dev/null
    virsh_do domifaddr --domain "$name" --source lease 2>/dev/null
  } | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | grep -v '^127\.' | awk '!seen[$0]++'
}

function get_vm_ip() {
  get_vm_ips "$1" | head -1
}

function wait_for_ip() {
  local name=$1 timeout=$2 start=$SECONDS ip=""
  while [ $((SECONDS - start)) -lt "$timeout" ]; do
    ip=$(get_vm_ip "$name")
    if [ -n "$ip" ]; then echo "$ip"; return 0; fi
    sleep 5
  done
  return 1
}

function wait_for_ssh() {
  local name=$1 user=$2 timeout=$3 fallback_ip=$4 start=$SECONDS ip ips
  while [ $((SECONDS - start)) -lt "$timeout" ]; do
    ips=$(get_vm_ips "$name")
    [ -n "$ips" ] || ips=$fallback_ip
    for ip in $ips; do
      if ssh "${SSH_OPTS[@]}" "$user@$ip" true >/dev/null 2>&1; then
        echo "$ip"
        return 0
      fi
    done
    sleep 5
  done
  return 1
}

function start_redis() {
  docker rm -f sb-autotest-redis >/dev/null 2>&1 || true
  docker run --rm -d --name sb-autotest-redis \
    -p "$HOST_IP:6379:6379" redis:8.8.5-alpine --requirepass testpw >/dev/null || return 1
  STARTED_REDIS=1
  local i
  for i in {1..30}; do
    docker exec sb-autotest-redis redis-cli -a testpw ping 2>/dev/null | grep -q PONG && return 0
    sleep 1
  done
  return 1
}

function start_mysql() {
  docker rm -f sb-autotest-mysql >/dev/null 2>&1 || true
  docker run --rm -d --name sb-autotest-mysql \
    -p "$HOST_IP:3306:3306" -e MYSQL_ROOT_PASSWORD=testpw mysql:8.4.13 >/dev/null || return 1
  STARTED_MYSQL=1
  local i
  for i in {1..60}; do
    docker exec sb-autotest-mysql mysqladmin -h localhost -u root -ptestpw ping 2>/dev/null | \
      grep -q 'mysqld is alive' && return 0
    sleep 2
  done
  return 1
}

function start_postgres() {
  docker rm -f sb-autotest-postgres >/dev/null 2>&1 || true
  docker run --rm -d --name sb-autotest-postgres \
    -p "$HOST_IP:5432:5432" -e POSTGRES_PASSWORD=testpw postgres:19.0-alpine >/dev/null || return 1
  STARTED_POSTGRES=1
  local i
  for i in {1..30}; do
    docker exec sb-autotest-postgres pg_isready >/dev/null 2>&1 && return 0
    sleep 1
  done
  return 1
}

function start_sidecars() {
  if [ -z "$REDIS_CONN_OPTS" ]; then
    [ "$START_SIDECARS" -eq 1 ] || log_f "REDIS_CONN_OPTS is empty and sidecars are disabled"
    log_i "starting redis sidecar"
    start_redis || log_f "redis sidecar failed to start"
    REDIS_CONN_OPTS="-u redis://testpw@$HOST_IP:6379"
  fi
  if [ -z "$MYSQL_CONN_OPTS" ]; then
    [ "$START_SIDECARS" -eq 1 ] || log_f "MYSQL_CONN_OPTS is empty and sidecars are disabled"
    log_i "starting mysql sidecar"
    start_mysql || log_f "mysql sidecar failed to start"
    MYSQL_CONN_OPTS="-h $HOST_IP -u root -ptestpw"
  fi
  if [ -z "$POSTGRES_CONN_OPTS" ]; then
    [ "$START_SIDECARS" -eq 1 ] || log_f "POSTGRES_CONN_OPTS is empty and sidecars are disabled"
    log_i "starting postgres sidecar"
    start_postgres || log_f "postgres sidecar failed to start"
    POSTGRES_CONN_OPTS="postgresql://postgres:testpw@$HOST_IP:5432/postgres"
  fi
}

function prepare_artifacts() {
  local arch zip dir sample suffix version
  for arch in $ARCHS; do
    case "$arch" in
      amd64) zip=$AMD64_ZIP ;;
      arm64) zip=$ARM64_ZIP ;;
    esac
    dir=$WORK_DIR/artifacts/$arch
    rm -rf "$dir" && mkdir -p "$dir"
    if [ -f "$zip" ]; then
      unzip -q "$zip" -d "$dir" || log_f "failed to extract $zip"
    elif [ -n "$VERSION" ]; then
      command -v gh >/dev/null 2>&1 || log_f "gh is required to download release assets"
      log_i "downloading $arch release assets for $VERSION"
      gh release download "$VERSION" --pattern "*_linux_${arch}" --dir "$dir" --clobber || \
        log_f "failed to download release assets for $VERSION"
    else
      log_f "artifact zip not found: $zip (use --version to download release assets)"
    fi
    chmod +x "$dir"/* 2>/dev/null || true
    sample=$(find "$dir" -maxdepth 1 -type f -name "*_linux_$arch" | head -1)
    [ -n "$sample" ] || log_f "no $arch binaries found in $dir"
    suffix=$(basename "$sample" | sed -E "s/^[^_]+(_v[^_]+_linux_$arch)$/\1/")
    [ -n "$suffix" ] && [ "$suffix" != "$(basename "$sample")" ] || log_f "failed to parse version from $sample"
    version=${suffix#_v}; version=${version%_linux_*}
    local stage=$WORK_DIR/stage/$arch
    rm -rf "$stage" && mkdir -p "$stage/dist"
    cp -a "$dir"/* "$stage/dist/"
    cp "$TEST_SCRIPT" "$stage/test.sh"
    chmod +x "$stage/test.sh"
    printf '%s\n' "$suffix" >"$stage/.suffix"
    log_i "prepared $arch artifacts: $version"
  done
}

function normalize_name() {
  local pretty=$1
  case "$pretty" in
    *"Debian GNU/Linux "*) echo "Debian $(echo "$pretty" | sed -E 's/.*Debian GNU\/Linux ([0-9]+).*/\1/')" ;;
    Ubuntu*) echo "Ubuntu $(echo "$pretty" | sed -E 's/Ubuntu ([0-9]+\.[0-9]+).*/\1/')" ;;
    "Alpine Linux"*) echo "Alpine $(echo "$pretty" | sed -E 's/.*v([0-9]+\.[0-9]+).*/\1/')" ;;
    "CentOS Linux "*) echo "CentOS $(echo "$pretty" | sed -E 's/CentOS Linux ([0-9]+).*/\1/')" ;;
    "Rocky Linux "*) echo "Rocky $(echo "$pretty" | sed -E 's/Rocky Linux ([0-9]+\.[0-9]+).*/\1/')" ;;
    "Arch Linux"*) echo "Arch Linux" ;;
    "Fedora Linux "*) echo "Fedora $(echo "$pretty" | sed -E 's/Fedora Linux ([0-9]+).*/\1/')" ;;
    *) echo "$pretty" ;;
  esac
}

function normalize_libc() {
  local raw=$1
  if echo "$raw" | grep -qi musl; then
    echo "musl $(echo "$raw" | sed -nE 's/.*Version ([0-9.]+).*/\1/p')"
  else
    echo "glibc $(echo "$raw" | sed -nE 's/.*(GNU libc|GLIBC)[^0-9]*([0-9.]+).*/\2/p')"
  fi
}

function record_result() {
  local os=$1 arch=$2 status=$3 duration=$4 name=$5 machine=$6 kernel=$7 libc=$8 log=$9
  LAST_STATUS=$status
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$os" "$arch" "$status" "$duration" "$name" "$machine" "$kernel" "$libc" "$log" >>"$SUMMARY_TSV"
  log_i "[$status] $os ($arch) ${duration}s"
}

function generate_summary_md() {
  awk -F'\t' '
    function rep(n, c,   s) { s = ""; while (n-- > 0) s = s c; return s }
    NR > 1 && $3 == "PASS" {
      i++
      name[i] = $5
      arch[i] = ($2 == "amd64") ? "x86_64" : (($2 == "arm64") ? "aarch64" : $2)
      kernel[i] = $7
      libc[i] = $8
      if (length(name[i]) > w1) w1 = length(name[i])
      if (length(arch[i]) > w2) w2 = length(arch[i])
      if (length(kernel[i]) > w3) w3 = length(kernel[i])
      if (length(libc[i]) > w4) w4 = length(libc[i])
    }
    END {
      if (w1 < 4) w1 = 4
      if (w2 < 4) w2 = 4
      if (w3 < 6) w3 = 6
      if (w4 < 4) w4 = 4
      printf "| %-*s | %-*s | %-*s | %-*s |\n", w1, "name", w2, "arch", w3, "kernel", w4, "libc"
      printf "| %s | %s | %s | %s |\n", rep(w1, "-"), rep(w2, "-"), rep(w3, "-"), rep(w4, "-")
      for (j = 1; j <= i; j++) {
        printf "| %-*s | %-*s | %-*s | %-*s |\n", w1, name[j], w2, arch[j], w3, kernel[j], w4, libc[j]
      }
      print ""
    }
  ' "$SUMMARY_TSV" >"$SUMMARY_MD"
}

function update_readme() {
  [ -s "$SUMMARY_MD" ] || return 0
  # Keep at least one passed system.
  [ "$(grep -c '^| ' "$SUMMARY_MD")" -gt 2 ] || return 0
  awk -v table="$SUMMARY_MD" '
    BEGIN { while ((getline line < table) > 0) data = data line "\n" }
    /^## Tested Linux$/ {
      print
      printf "%s", data
      skip = 1
      next
    }
    skip && /^\|/ { next }
    skip && /^$/ { skip = 0; next }
    { print }
  ' "$SOURCE_DIR/README.md" >"$README_TMP"
  mv "$README_TMP" "$SOURCE_DIR/README.md"
  log_i "updated README Tested Linux table"
}

########## VM test ##########
function run_one() {
  local arch=$1 os=$2
  local user ip name start_ts duration status
  local log=$RESULTS_DIR/${os}_${arch}.log
  local bootlog=$RESULTS_DIR/${os}_${arch}.boot.log
  local infofile=$RESULTS_DIR/${os}_${arch}.info
  local stage=$WORK_DIR/stage/$arch
  local suffix
  suffix=$(cat "$stage/.suffix")

  user=$(os_user "$os")
  if [ -z "$user" ]; then
    log_e "unknown OS account for $os"
    record_result "$os" "$arch" "SKIP" 0 "$os" "" "" "" ""
    return
  fi
  ssh_opts_for "$os"
  name=$VM_NAME_PREFIX-${os//./-}-$arch
  start_ts=$(date +%s)

  log_i "[$arch/$os] launching VM $name"
  cleanup_vm "$name"
  local -a launcher_args=(
    -os "$os" -arch "$arch" -n "$name"
    -cpu "$VM_CPU" -mem "$VM_MEM" -s "$VM_SIZE"
    -key "$(cat "$SSH_PUB_KEY")"
  )
  [ -n "$VM_CPUM" ] && launcher_args+=(-cpum "$VM_CPUM")
  [ -n "$VM_BOOT" ] && launcher_args+=(-boot "$VM_BOOT")
  [ -n "$WAIT_TIMEOUT" ] && launcher_args+=(-wait "$WAIT_TIMEOUT")
  if ! "$VIRT_LAUNCHER" "${launcher_args[@]}" >"$bootlog" 2>&1; then
    log_e "[$arch/$os] virt-launcher failed, see $bootlog"
    record_result "$os" "$arch" "BOOT_FAIL" 0 "$os" "" "" "" "$bootlog"
    finish_failed_vm "$name"
    return
  fi
  CURRENT_VM=$name

  if ! ip=$(wait_for_ip "$name" "$BOOT_TIMEOUT"); then
    log_e "[$arch/$os] timed out waiting for VM ip"
    record_result "$os" "$arch" "BOOT_FAIL" 0 "$os" "" "" "" "$bootlog"
    finish_failed_vm "$name"
    return
  fi
  log_i "[$arch/$os] ip=$ip, waiting for ssh"
  if ! ip=$(wait_for_ssh "$name" "$user" "$BOOT_TIMEOUT" "$ip"); then
    log_e "[$arch/$os] timed out waiting for ssh"
    record_result "$os" "$arch" "BOOT_FAIL" 0 "$os" "" "" "" "$bootlog"
    finish_failed_vm "$name"
    return
  fi

  local prep
  prep=$(os_prepare "$os")
  if [ -n "$prep" ]; then
    log_i "[$arch/$os] preparing guest: $prep"
    if ! ssh "${SSH_OPTS[@]}" "$user@$ip" "$prep" >"$RESULTS_DIR/${os}_${arch}.prep.log" 2>&1; then
      log_e "[$arch/$os] guest preparation failed"
      record_result "$os" "$arch" "PREP_FAIL" 0 "$os" "" "" "" "$RESULTS_DIR/${os}_${arch}.prep.log"
      finish_failed_vm "$name"
      return
    fi
  fi

  log_i "[$arch/$os] copying test files"
  if ! tar -C "$stage" -cf - . | ssh "${SSH_OPTS[@]}" "$user@$ip" \
      "rm -rf ~/static-binaries-test && mkdir -p ~/static-binaries-test && tar -C ~/static-binaries-test -xf -"; then
    log_e "[$arch/$os] failed to copy test files"
    record_result "$os" "$arch" "PREP_FAIL" 0 "$os" "" "" "" "$bootlog"
    finish_failed_vm "$name"
    return
  fi
  ssh "${SSH_OPTS[@]}" "$user@$ip" \
    "chmod +x ~/static-binaries-test/test.sh ~/static-binaries-test/dist/*" >/dev/null 2>&1 || true

  ssh "${SSH_OPTS[@]}" "$user@$ip" \
    "grep '^PRETTY_NAME=' /etc/os-release; uname -m; uname -r; (ldd --version 2>&1 | head -2 | tr '\n' ' ')" >"$infofile" 2>&1 || true
  local pretty machine kernel libc_raw libc name_display
  pretty=$(sed -n 's/^PRETTY_NAME="\(.*\)"$/\1/p' "$infofile" | head -1)
  [ -n "$pretty" ] || pretty=$(sed -n 's/^PRETTY_NAME=//p' "$infofile" | tr -d '"' | head -1)
  machine=$(sed -n '2p' "$infofile")
  kernel=$(sed -n '3p' "$infofile")
  libc_raw=$(sed -n '4p' "$infofile")
  name_display=$(normalize_name "$pretty")
  libc=$(normalize_libc "$libc_raw")

  local sudo_cmd env_args remote_env
  sudo_cmd=$(os_sudo_cmd "$os")
  env_args=(
    "TERM=xterm-256color"
    "_BIN_SUFFIX=$suffix"
    "REDIS_CONN_OPTS=$REDIS_CONN_OPTS"
    "MYSQL_CONN_OPTS=$MYSQL_CONN_OPTS"
    "POSTGRES_CONN_OPTS=$POSTGRES_CONN_OPTS"
    "SUDO_CMD=$sudo_cmd"
  )
  remote_env=""
  local arg
  for arg in "${env_args[@]}"; do
    remote_env+=" $(printf '%q' "$arg")"
  done

  log_i "[$arch/$os] running test.sh"
  timeout "$TEST_TIMEOUT" ssh "${SSH_OPTS[@]}" "$user@$ip" \
    "cd ~/static-binaries-test && env$remote_env ./test.sh" >"$log" 2>&1
  local rc=$?
  duration=$(( $(date +%s) - start_ts ))
  case "$rc" in
    0) status=PASS ;;
    124) status=TIMEOUT ;;
    *) status=TEST_FAIL ;;
  esac

  if [ "$status" = "PASS" ]; then
    record_result "$os" "$arch" "$status" "$duration" "$name_display" "$machine" "$kernel" "$libc" "$log"
  else
    log_e "[$arch/$os] test failed (rc=$rc), log: $log"
    tail -20 "$log" | sed 's/^/    /'
    record_result "$os" "$arch" "$status" "$duration" "$name_display" "$machine" "$kernel" "$libc" "$log"
  fi

  if [ "$status" = "PASS" ]; then
    cleanup_vm "$name"
    CURRENT_VM=""
  else
    finish_failed_vm "$name"
  fi
}

########## main ##########
log_i "virt-launcher: $VIRT_LAUNCHER"
log_i "results: $RESULTS_DIR"

virsh_do net-start default >/dev/null 2>&1 || true
HOST_IP=$(virsh_do net-dumpxml default 2>/dev/null | sed -n "s/.*<ip address='\([^']*\)'.*/\1/p" | head -1)
[ -n "$HOST_IP" ] || log_f "failed to detect libvirt default network address"

prepare_artifacts
start_sidecars
log_i "sidecar endpoints: redis=$REDIS_CONN_OPTS mysql=$MYSQL_CONN_OPTS postgres=$POSTGRES_CONN_OPTS"

FAILED=0
for arch in $ARCHS; do
  if [ -n "$OS_FILTER" ]; then
    oses=$(echo "$OS_FILTER" | tr ',' ' ')
  else
    oses=$(matrix_for_arch "$arch")
  fi
  for os in $oses; do
    LAST_STATUS=""
    run_one "$arch" "$os"
    case "$LAST_STATUS" in
      PASS) ;;
      *) FAILED=1 ;;
    esac
  done
done

generate_summary_md
if [ "$UPDATE_README" -eq 1 ]; then
  README_TMP=$(mktemp)
  update_readme
  rm -f "$README_TMP"
fi

log_i "summary: $SUMMARY_TSV"
log_i "markdown: $SUMMARY_MD"
awk -F'\t' 'NR>1 { printf "  %-8s %-16s %s (%ss)\n", $3, $1, $2, $4 }' "$SUMMARY_TSV"
if [ "$FAILED" -ne 0 ]; then
  log_e "some tests failed"
  exit 1
fi
log_i "all tests passed"
