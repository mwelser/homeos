#!/usr/bin/env bash
# vm.sh — set up, start and manage the HomeOS development VM.
#
# The VM is a test bench for Phase 1: a Linux guest with the emulated
# hardware we need to test storage encryption without real hardware:
#
#   - UEFI firmware (edk2, shipped with QEMU)
#   - TPM 2.0 (swtpm, a software TPM; its state lives in .state/<name>/tpm)
#   - two extra data disks (test targets for LUKS2 and later redundancy)
#   - optional USB passthrough (for a FIDO2 key, best effort on macOS)
#
# Host: macOS on Apple Silicon. The arm64 guest runs at native speed through
# Apple's Hypervisor.framework (QEMU accelerator "hvf").
#
# Everything the VM creates lives under .state/ (git-ignored). Nothing needs
# root on the Mac. See README.md next to this file.
#
# Usage: vm.sh [--name NAME] [--image IMAGE] <command> [args]
#        vm.sh help

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

# ---------------------------------------------------------------------------
# Settings. Each can be overridden with an environment variable; --name and
# --image can also be given on the command line.
# ---------------------------------------------------------------------------
NAME="${HOMEOS_VM_NAME:-node1}"          # several VMs side by side (Phase 3: friends)
IMAGE="${HOMEOS_VM_IMAGE:-ubuntu}"       # guest image, see image_source()
SSH_PORT="${HOMEOS_VM_SSH_PORT:-2222}"   # host port forwarded to the guest's SSH (set at setup)
MEMORY="${HOMEOS_VM_MEMORY:-4096}"       # MiB
CPUS="${HOMEOS_VM_CPUS:-4}"
USB_DEVICE="${HOMEOS_VM_USB:-}"          # vendorid:productid (hex) to pass through, e.g. 1050:0407
STATE_ROOT="${HOMEOS_VM_STATE:-$SCRIPT_DIR/.state}"

GUEST_USER="dev"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log() { printf '==> %s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# need fails with an install hint if a host tool is missing.
need() {
  local tool
  for tool in "$@"; do
    command -v "$tool" >/dev/null 2>&1 || die "'$tool' not found (install: brew install qemu swtpm)"
  done
}

# image_source sets IMAGE_FILE, IMAGE_URL, IMAGE_SHA_BITS and IMAGE_SHA for
# $IMAGE. Images are pinned to an exact release and checksum. Updating one is
# a reviewed change to this file, never a silent "latest" download.
image_source() {
  case "$IMAGE" in
    ubuntu)
      # Ubuntu 26.04 LTS, arm64 cloud image. Its kernel has the tpm_tis driver
      # that QEMU's arm64 TPM device (tpm-tis-device) needs. Debian 13 was the
      # first choice, but its arm64 kernel lacks CONFIG_TCG_TIS (see README).
      IMAGE_FILE="ubuntu-26.04-server-cloudimg-arm64.img"
      IMAGE_URL="https://cloud-images.ubuntu.com/releases/26.04/release-20261129/$IMAGE_FILE"
      IMAGE_SHA_BITS=256
      IMAGE_SHA="acb311a9343b123eab094ffd2bc21ba29dea96a39d40f24f0aff3feef1492a89"
      ;;
    homeos)
      die "image 'homeos' does not exist yet; it needs the image builder ADR (see docs/project-context.md)"
      ;;
    *)
      die "unknown image '$IMAGE' (available: ubuntu)"
      ;;
  esac
}

# firmware_dir is where QEMU's edk2 UEFI firmware files live
# (Homebrew: <prefix>/share/qemu next to <prefix>/bin/qemu-system-aarch64).
firmware_dir() {
  local bin
  bin="$(command -v qemu-system-aarch64)" || die "qemu-system-aarch64 not found"
  printf '%s\n' "$(cd "$(dirname "$bin")/../share/qemu" && pwd)"
}

# is_running PIDFILE NAME: true if the pid file points at a live process
# whose command name contains NAME (guards against reused pids).
is_running() {
  local pidfile="$1" pname="$2" pid
  [ -f "$pidfile" ] || return 1
  pid="$(cat "$pidfile")"
  [ -n "$pid" ] || return 1
  local comm
  comm="$(ps -p "$pid" -o comm= 2>/dev/null)" || return 1
  case "$comm" in *"$pname"*) return 0 ;; *) return 1 ;; esac
}

# load_node sets paths for VM $NAME and reads the SSH port fixed at setup.
load_node() {
  case "$NAME" in
    *[!a-z0-9-]*|"") die "invalid VM name '$NAME' (use a-z, 0-9, -)" ;;
  esac
  NODE_DIR="$STATE_ROOT/$NAME"
  CACHE_DIR="$STATE_ROOT/images"
  if [ -f "$NODE_DIR/ssh_port" ]; then
    SSH_PORT="$(cat "$NODE_DIR/ssh_port")"
  fi
  # macOS limits unix socket paths to 104 bytes.
  [ "${#NODE_DIR}" -le 80 ] || die "state path too long for unix sockets: $NODE_DIR (set HOMEOS_VM_STATE to a shorter directory)"
  SSH_OPTS=(
    -i "$NODE_DIR/ssh/id_ed25519"
    -o IdentitiesOnly=yes
    -o StrictHostKeyChecking=accept-new
    -o UserKnownHostsFile="$NODE_DIR/ssh/known_hosts"
    -o LogLevel=ERROR
  )
}

require_setup() {
  [ -d "$NODE_DIR" ] || die "VM '$NAME' is not set up; run: $0 setup"
}

require_running() {
  is_running "$NODE_DIR/qemu.pid" qemu || die "VM '$NAME' is not running; run: $0 start"
}

guest_ssh() {
  ssh "${SSH_OPTS[@]}" -p "$SSH_PORT" "$GUEST_USER@127.0.0.1" "$@"
}

# verify_image FILE: compare the checksum against the pinned value.
verify_image() {
  printf '%s  %s\n' "$IMAGE_SHA" "$1" | shasum -a "$IMAGE_SHA_BITS" -c - >/dev/null 2>&1
}

# ---------------------------------------------------------------------------
# Commands
# ---------------------------------------------------------------------------

# setup: download and verify the guest image, then create this VM's disks,
# UEFI variable store, SSH key and cloud-init seed. Runs once per VM.
cmd_setup() {
  need curl shasum qemu-img qemu-system-aarch64 hdiutil ssh-keygen
  image_source
  [ ! -e "$NODE_DIR" ] || die "VM '$NAME' already exists ($NODE_DIR); run '$0 destroy' first"

  # 1. Guest image: shared cache for all VMs, downloaded once, always verified.
  mkdir -p "$CACHE_DIR"
  local base="$CACHE_DIR/$IMAGE_FILE"
  if [ ! -f "$base" ]; then
    log "downloading $IMAGE_URL"
    curl -fL --proto '=https' --tlsv1.2 -o "$base.part" "$IMAGE_URL"
    if ! verify_image "$base.part"; then
      rm -f "$base.part"
      die "checksum mismatch for the downloaded image; it was deleted. Do not use it; retry later"
    fi
    mv "$base.part" "$base"
  fi
  verify_image "$base" || die "checksum mismatch for cached $base; delete it and run setup again"
  log "image verified (sha$IMAGE_SHA_BITS)"

  # 2. Build the VM in a temporary directory, move it in place at the end,
  #    so an interrupted setup never leaves a half-built VM behind.
  local work="$NODE_DIR.setup"
  rm -rf "$work"
  mkdir -p "$work/tpm" "$work/ssh" "$work/seed"

  # Root disk: copy-on-write overlay on the cached image; the image stays untouched.
  qemu-img create -q -f qcow2 -F qcow2 -b "$base" "$work/root.qcow2" 20G
  # Data disks: empty test targets for LUKS2 (and later redundancy tests).
  qemu-img create -q -f qcow2 "$work/data1.qcow2" 8G
  qemu-img create -q -f qcow2 "$work/data2.qcow2" 8G
  # UEFI variable store: a private, writable copy per VM.
  cp "$(firmware_dir)/edk2-arm-vars.fd" "$work/efi-vars.fd"
  # SSH key only for this VM; your own keys are never used or copied.
  ssh-keygen -q -t ed25519 -N "" -C "homeos-dev-vm-$NAME" -f "$work/ssh/id_ed25519"
  printf '%s\n' "$SSH_PORT" > "$work/ssh_port"

  # 3. cloud-init seed: an ISO labelled "cidata" that the guest reads on first
  #    boot (user, SSH key, packages). hdiutil ships with macOS.
  local pubkey
  pubkey="$(cat "$work/ssh/id_ed25519.pub")"
  sed -e "s|@SSH_PUBKEY@|$pubkey|" -e "s|@HOSTNAME@|homeos-dev-$NAME|" \
    "$SCRIPT_DIR/cloud-init/user-data" > "$work/seed/user-data"
  sed -e "s|@HOSTNAME@|homeos-dev-$NAME|" \
    "$SCRIPT_DIR/cloud-init/meta-data" > "$work/seed/meta-data"
  hdiutil makehybrid -quiet -iso -joliet -default-volume-name cidata \
    -o "$work/seed.iso" "$work/seed"

  mv "$work" "$NODE_DIR"
  log "VM '$NAME' is set up in $NODE_DIR — next: $0 start"
}

# start: start the software TPM, then QEMU in the background, and wait until
# SSH answers and cloud-init has finished.
cmd_start() {
  need qemu-system-aarch64 swtpm ssh
  require_setup
  ! is_running "$NODE_DIR/qemu.pid" qemu || die "VM '$NAME' is already running"

  # 1. Software TPM. --terminate: swtpm exits when QEMU disconnects.
  rm -f "$NODE_DIR/swtpm.sock"
  swtpm socket --tpm2 \
    --tpmstate dir="$NODE_DIR/tpm" \
    --ctrl type=unixio,path="$NODE_DIR/swtpm.sock" \
    --log file="$NODE_DIR/swtpm.log",level=5 \
    --pid file="$NODE_DIR/swtpm.pid" \
    --daemon --terminate
  local _
  for _ in $(seq 1 50); do
    [ -S "$NODE_DIR/swtpm.sock" ] && break
    sleep 0.1
  done
  [ -S "$NODE_DIR/swtpm.sock" ] || die "swtpm did not start (see $NODE_DIR/swtpm.log)"

  # 2. QEMU. One line per piece of hardware.
  local fw
  fw="$(firmware_dir)"
  # QEMU options are comma-separated key=value lists, not array separators.
  # shellcheck disable=SC2054
  local args=(
    -name "homeos-dev-$NAME"
    -machine virt -accel hvf -cpu host -smp "$CPUS" -m "$MEMORY"
    # UEFI firmware (read-only) + this VM's variable store
    -drive "if=pflash,format=raw,readonly=on,file=$fw/edk2-aarch64-code.fd"
    -drive "if=pflash,format=raw,file=$NODE_DIR/efi-vars.fd"
    # TPM 2.0: QEMU talks to swtpm over the socket; tpm-tis-device is the arm64 TPM interface
    -chardev "socket,id=chrtpm,path=$NODE_DIR/swtpm.sock"
    -tpmdev emulator,id=tpm0,chardev=chrtpm
    # ppi=off: the Physical Presence Interface maps a 1 KiB RAM region that
    # Apple's hypervisor rejects (16 KiB pages); not needed for our tests.
    -device tpm-tis-device,tpmdev=tpm0,ppi=off
    # Disks; the serial gives stable guest paths /dev/disk/by-id/virtio-homeos-*
    -drive "if=none,id=root,format=qcow2,file=$NODE_DIR/root.qcow2"
    -device virtio-blk-pci,drive=root,bootindex=0
    -drive "if=none,id=data1,format=qcow2,file=$NODE_DIR/data1.qcow2"
    -device virtio-blk-pci,drive=data1,serial=homeos-data1
    -drive "if=none,id=data2,format=qcow2,file=$NODE_DIR/data2.qcow2"
    -device virtio-blk-pci,drive=data2,serial=homeos-data2
    -drive "if=none,id=seed,format=raw,readonly=on,file=$NODE_DIR/seed.iso"
    -device virtio-blk-pci,drive=seed
    # Network: user mode (no root), only SSH forwarded, only on localhost
    -netdev "user,id=net0,hostfwd=tcp:127.0.0.1:$SSH_PORT-:22"
    -device virtio-net-pci,netdev=net0
    # Entropy for the guest; USB controller for optional passthrough
    -device virtio-rng-pci
    -device qemu-xhci,id=xhci
    # Headless: serial console to a log file, monitor on a unix socket
    -display none
    -serial "file:$NODE_DIR/serial.log"
    -monitor "unix:$NODE_DIR/monitor.sock,server,nowait"
    -pidfile "$NODE_DIR/qemu.pid"
    -daemonize
  )
  if [ -n "$USB_DEVICE" ]; then
    case "$USB_DEVICE" in
      *:*) ;;
      *) die "HOMEOS_VM_USB must be vendorid:productid in hex, e.g. 1050:0407" ;;
    esac
    args+=(-device "usb-host,bus=xhci.0,vendorid=0x${USB_DEVICE%%:*},productid=0x${USB_DEVICE##*:}")
    log "USB passthrough requested for $USB_DEVICE (best effort on macOS, see README)"
  fi

  log "starting VM '$NAME' (SSH on 127.0.0.1:$SSH_PORT)"
  if ! qemu-system-aarch64 "${args[@]}"; then
    stop_swtpm
    die "QEMU failed to start"
  fi

  # 3. Wait for SSH, then for cloud-init (first boot installs packages).
  log "waiting for SSH (first boot takes a few minutes)"
  for _ in $(seq 1 150); do
    if guest_ssh -o ConnectTimeout=2 -o BatchMode=yes true 2>/dev/null; then
      break
    fi
    is_running "$NODE_DIR/qemu.pid" qemu || die "VM stopped during boot (see $NODE_DIR/serial.log)"
    sleep 2
  done
  guest_ssh -o ConnectTimeout=2 -o BatchMode=yes true 2>/dev/null \
    || die "SSH not reachable after 5 minutes (see $NODE_DIR/serial.log)"
  log "waiting for cloud-init"
  if ! guest_ssh cloud-init status --wait >/dev/null; then
    die "cloud-init reported an error; check with: $0 ssh -- sudo cloud-init status --long"
  fi
  log "VM '$NAME' is ready — try: $0 ssh   or   $0 test"
}

stop_swtpm() {
  if is_running "$NODE_DIR/swtpm.pid" swtpm; then
    kill "$(cat "$NODE_DIR/swtpm.pid")" 2>/dev/null || true
  fi
  rm -f "$NODE_DIR/swtpm.pid" "$NODE_DIR/swtpm.sock"
}

# monitor CMD: send one command to the QEMU monitor socket.
monitor() {
  printf '%s\n' "$1" | nc -U -w 1 "$NODE_DIR/monitor.sock" >/dev/null 2>&1 || true
}

# wait_gone SECONDS: wait until QEMU has exited.
wait_gone() {
  local _
  for _ in $(seq 1 "$1"); do
    is_running "$NODE_DIR/qemu.pid" qemu || return 0
    sleep 1
  done
  return 1
}

# stop: shut the guest down cleanly (ACPI power button), force after 60 s.
cmd_stop() {
  require_setup
  if is_running "$NODE_DIR/qemu.pid" qemu; then
    log "shutting down VM '$NAME'"
    monitor system_powerdown
    if ! wait_gone 60; then
      log "guest did not shut down in time; stopping QEMU"
      monitor quit
      wait_gone 10 || kill "$(cat "$NODE_DIR/qemu.pid")" 2>/dev/null || true
    fi
  else
    log "VM '$NAME' is not running"
  fi
  rm -f "$NODE_DIR/qemu.pid" "$NODE_DIR/monitor.sock"
  stop_swtpm
}

cmd_status() {
  require_setup
  local state="stopped"
  is_running "$NODE_DIR/qemu.pid" qemu && state="running"
  printf 'VM:      %s (%s)\n' "$NAME" "$state"
  printf 'SSH:     127.0.0.1:%s (user %s)\n' "$SSH_PORT" "$GUEST_USER"
  printf 'State:   %s\n' "$NODE_DIR"
  printf 'TPM:     %s\n' "$(du -sh "$NODE_DIR/tpm" | cut -f1) state in $NODE_DIR/tpm"
}

# ssh [-- CMD...]: open a shell in the guest, or run a command.
cmd_ssh() {
  require_setup
  require_running
  [ "${1:-}" != "--" ] || shift
  exec ssh "${SSH_OPTS[@]}" -p "$SSH_PORT" "$GUEST_USER@127.0.0.1" "$@"
}

# copy LOCAL [REMOTE]: copy a file into the guest (default: home directory),
# e.g. a binary built with GOOS=linux GOARCH=arm64 CGO_ENABLED=0.
cmd_copy() {
  require_setup
  require_running
  [ $# -ge 1 ] || die "usage: $0 copy LOCAL [REMOTE]"
  scp -q "${SSH_OPTS[@]}" -P "$SSH_PORT" "$1" "$GUEST_USER@127.0.0.1:${2:-}"
}

# test [MODE]: copy the guest smoke test into the VM and run it as root.
cmd_test() {
  require_setup
  require_running
  scp -q "${SSH_OPTS[@]}" -P "$SSH_PORT" "$SCRIPT_DIR/guest-tests/smoke.sh" "$GUEST_USER@127.0.0.1:/tmp/homeos-smoke.sh"
  guest_ssh sudo bash /tmp/homeos-smoke.sh "$@"
}

# reset-tpm: wipe the software TPM's state = "the drives were moved to new
# hardware". Keys sealed to the old TPM can no longer be unsealed.
cmd_reset_tpm() {
  require_setup
  ! is_running "$NODE_DIR/qemu.pid" qemu || die "stop the VM first: $0 stop"
  rm -rf "$NODE_DIR/tpm"
  mkdir -p "$NODE_DIR/tpm"
  log "TPM of VM '$NAME' reset — TPM-bound keys from before are now unusable"
}

# destroy: delete this VM (disks, TPM, keys). The image cache is kept.
cmd_destroy() {
  [ -d "$NODE_DIR" ] || { log "VM '$NAME' does not exist"; return 0; }
  if [ "${1:-}" != "--yes" ]; then
    printf "Delete VM '%s' with all its disks and TPM state? [y/N] " "$NAME"
    local answer
    read -r answer
    [ "$answer" = "y" ] || { log "aborted"; return 0; }
  fi
  cmd_stop
  rm -rf "$NODE_DIR"
  log "VM '$NAME' deleted (image cache kept in $CACHE_DIR)"
}

cmd_log() {
  require_setup
  exec tail -n 50 -f "$NODE_DIR/serial.log"
}

usage() {
  cat <<EOF
Usage: $0 [--name NAME] [--image IMAGE] <command> [args]

Commands:
  setup             download + verify the image, create disks, TPM, SSH key
  start             start swtpm + QEMU, wait until the guest is ready
  stop              shut the guest down (force after 60 s)
  status            show whether the VM runs, its SSH port and state dir
  ssh [-- CMD]      shell in the guest, or run CMD
  copy LOCAL [DST]  copy a file into the guest
  test [MODE]       run guest-tests/smoke.sh as root
                    (MODE: all | after-reboot | expect-tpm-fail)
  reset-tpm         wipe the TPM state (VM must be stopped) = "new hardware"
  destroy [--yes]   delete the VM (keeps the downloaded image)
  log               follow the guest's serial console

Options (or environment variables):
  --name NAME       VM name, default node1        (HOMEOS_VM_NAME)
  --image IMAGE     guest image, default ubuntu   (HOMEOS_VM_IMAGE)
                    HOMEOS_VM_SSH_PORT (2222, fixed at setup), HOMEOS_VM_MEMORY (4096),
                    HOMEOS_VM_CPUS (4), HOMEOS_VM_USB (vendorid:productid), HOMEOS_VM_STATE
EOF
}

# ---------------------------------------------------------------------------
# Main: parse global options, then dispatch the command.
# ---------------------------------------------------------------------------
main() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --name) [ $# -ge 2 ] || die "--name needs a value"; NAME="$2"; shift 2 ;;
      --image) [ $# -ge 2 ] || die "--image needs a value"; IMAGE="$2"; shift 2 ;;
      -h|--help|help) usage; return 0 ;;
      -*) die "unknown option $1" ;;
      *) break ;;
    esac
  done
  [ $# -ge 1 ] || { usage; exit 2; }
  local cmd="$1"
  shift
  load_node
  case "$cmd" in
    setup) cmd_setup "$@" ;;
    start) cmd_start "$@" ;;
    stop) cmd_stop "$@" ;;
    status) cmd_status "$@" ;;
    ssh) cmd_ssh "$@" ;;
    copy) cmd_copy "$@" ;;
    test) cmd_test "$@" ;;
    reset-tpm) cmd_reset_tpm "$@" ;;
    destroy) cmd_destroy "$@" ;;
    log) cmd_log "$@" ;;
    *) usage; die "unknown command '$cmd'" ;;
  esac
}

main "$@"
