#!/usr/bin/env bash
# smoke.sh — runs INSIDE the development VM, as root (vm.sh test does that).
#
# Checks that the emulated hardware works for Phase 1:
#   1. TPM 2.0 is present and answers
#   2. LUKS2 volume on the test data disk, protected by a passphrase
#   3. TPM2 token enrolled with systemd-cryptenroll (bound to PCR 7)
#   4. Unlock with the TPM only, write a file, re-open, read it back
#   5. Wrong passphrase is rejected; the passphrase still works (recovery path)
#   6. FIDO2: reports whether a key is visible (enrollment follows later)
#
# DESTRUCTIVE: formats the test disk $DISK. It refuses to run unless the
# hostname starts with "homeos-dev-". The passphrase is synthetic test data.
#
# Usage: smoke.sh [all|after-reboot|expect-tpm-fail]
#   all              full test (default)
#   after-reboot     after `vm.sh stop` + `vm.sh start`: TPM unlock must still
#                    work and the file from `all` must still be there
#   expect-tpm-fail  after `vm.sh reset-tpm`: TPM unlock must FAIL, the
#                    passphrase must still work

set -euo pipefail

DISK=/dev/disk/by-id/virtio-homeos-data1
MAPPER=homeos-smoke
PASSPHRASE="homeos-dev-synthetic-passphrase" # test data only, never a real secret
PCRS=7                                       # PCR 7 = Secure Boot state

FAILED=0
pass() { printf '  PASS  %s\n' "$*"; }
fail() { printf '  FAIL  %s\n' "$*"; FAILED=$((FAILED + 1)); }
skip() { printf '  SKIP  %s\n' "$*"; }
info() { printf '  info  %s\n' "$*"; }
step() { printf '\n[%s]\n' "$*"; }

# systemd-cryptsetup opens LUKS volumes with tokens (TPM2, FIDO2).
CRYPTSETUP_SYSTEMD=/usr/lib/systemd/systemd-cryptsetup

# Keyfile with the test passphrase, on tmpfs, removed on exit.
KEYFILE="$(mktemp /run/homeos-smoke-key.XXXXXX)"
MOUNTPOINT="$(mktemp -d /run/homeos-smoke-mnt.XXXXXX)"
cleanup() {
  umount "$MOUNTPOINT" 2>/dev/null || true
  "$CRYPTSETUP_SYSTEMD" detach "$MAPPER" 2>/dev/null || true
  rm -f "$KEYFILE"
  rmdir "$MOUNTPOINT" 2>/dev/null || true
}
trap cleanup EXIT
printf '%s' "$PASSPHRASE" > "$KEYFILE"

preflight() {
  [ "$(id -u)" -eq 0 ] || { echo "run as root"; exit 2; }
  case "$(hostname)" in
    homeos-dev-*) ;;
    *) echo "refusing to run: hostname is not homeos-dev-* (this test formats $DISK)"; exit 2 ;;
  esac
  [ -b "$DISK" ] || { echo "test disk $DISK not found"; exit 2; }
  [ -x "$CRYPTSETUP_SYSTEMD" ] || { echo "$CRYPTSETUP_SYSTEMD missing (package systemd-cryptsetup)"; exit 2; }
  "$CRYPTSETUP_SYSTEMD" detach "$MAPPER" 2>/dev/null || true
}

# tpm_attach: open the volume with the TPM only (headless = never ask for a passphrase).
tpm_attach() {
  "$CRYPTSETUP_SYSTEMD" attach "$MAPPER" "$DISK" - tpm2-device=auto,headless=true >/dev/null 2>&1
}

check_tpm() {
  step "TPM 2.0"
  if [ -c /dev/tpmrm0 ]; then pass "/dev/tpmrm0 present"; else fail "/dev/tpmrm0 missing"; return; fi
  if tpm2_getrandom --hex 16 >/dev/null; then pass "TPM returns random bytes"; else fail "tpm2_getrandom"; fi
  local vendor
  vendor="$(tpm2_getcap properties-fixed | awk '/TPM2_PT_MANUFACTURER/{getline; print $2}')" || true
  info "manufacturer: ${vendor:-unknown} (swtpm reports IBM)"
  # Does the firmware measure the boot into the TPM? Then PCR 0 is not all zeros.
  local pcr0
  pcr0="$(tpm2_pcrread sha256:0 | awk '/0 *:/{print $3}')" || true
  if [ -n "$pcr0" ] && [ "$pcr0" != "0x0000000000000000000000000000000000000000000000000000000000000000" ]; then
    info "firmware measures boot (PCR 0 = ${pcr0:0:18}...)"
  else
    info "PCR 0 is zero: the firmware does NOT measure the boot (PCR policies only partly testable)"
  fi
}

check_luks_and_tpm() {
  step "LUKS2 + TPM2 enrollment ($DISK)"
  if cryptsetup luksFormat --type luks2 --batch-mode --key-file "$KEYFILE" "$DISK"; then
    pass "LUKS2 volume created (passphrase keyslot)"
  else
    fail "luksFormat"; return
  fi
  if systemd-cryptenroll --unlock-key-file="$KEYFILE" --tpm2-device=auto --tpm2-pcrs="$PCRS" "$DISK" >/dev/null 2>&1; then
    pass "TPM2 token enrolled (PCR $PCRS)"
  else
    fail "systemd-cryptenroll --tpm2-device=auto"; return
  fi
  local header
  header="$(cryptsetup luksDump "$DISK")"
  if [[ "$header" == *systemd-tpm2* ]]; then pass "LUKS header lists systemd-tpm2 token"; else fail "no systemd-tpm2 token in header"; fi

  step "unlock with TPM only"
  if tpm_attach; then pass "opened without passphrase"; else fail "TPM unlock"; return; fi
  mkfs.ext4 -q "/dev/mapper/$MAPPER"
  mount "/dev/mapper/$MAPPER" "$MOUNTPOINT"
  echo "synthetic test data" > "$MOUNTPOINT/hello.txt"
  umount "$MOUNTPOINT"
  "$CRYPTSETUP_SYSTEMD" detach "$MAPPER"
  if tpm_attach && mount "/dev/mapper/$MAPPER" "$MOUNTPOINT" && grep -q "synthetic test data" "$MOUNTPOINT/hello.txt"; then
    pass "file survives close + TPM re-open"
  else
    fail "re-open and read back"
  fi
  umount "$MOUNTPOINT" 2>/dev/null || true
  "$CRYPTSETUP_SYSTEMD" detach "$MAPPER" 2>/dev/null || true
}

# test_passphrase KEYFILE: check a passphrase against keyslot 0 ONLY.
# Without --disable-external-tokens, cryptsetup (>= 2.4) first tries the
# systemd TPM2 token and would "open" the volume with any passphrase.
test_passphrase() {
  cryptsetup open --test-passphrase --disable-external-tokens --key-slot 0 \
    --key-file "$1" "$DISK" 2>/dev/null
}

check_passphrases() {
  step "passphrase (recovery path)"
  if printf 'wrong' | test_passphrase -; then
    fail "wrong passphrase accepted"
  else
    pass "wrong passphrase rejected"
  fi
  if test_passphrase "$KEYFILE"; then pass "correct passphrase opens"; else fail "correct passphrase"; fi
}

require_luks() {
  cryptsetup isLuks "$DISK" || { echo "  no LUKS volume on $DISK; run 'vm.sh test' first"; exit 2; }
}

check_tpm_after_reboot() {
  step "TPM unlock after reboot"
  require_luks
  if tpm_attach && mount "/dev/mapper/$MAPPER" "$MOUNTPOINT" && grep -q "synthetic test data" "$MOUNTPOINT/hello.txt"; then
    pass "opened by TPM after reboot, file still there"
  else
    fail "TPM unlock after reboot (PCR $PCRS changed?)"
  fi
  umount "$MOUNTPOINT" 2>/dev/null || true
  "$CRYPTSETUP_SYSTEMD" detach "$MAPPER" 2>/dev/null || true
}

check_tpm_must_fail() {
  step "TPM unlock after TPM reset"
  require_luks
  if tpm_attach; then
    fail "TPM unlock still works — the key should be bound to the old TPM"
  else
    pass "TPM unlock fails on the new TPM (as it must)"
  fi
}

check_fido2() {
  step "FIDO2"
  local devices
  devices="$(fido2-token -L 2>/dev/null || true)"
  if [ -n "$devices" ]; then
    pass "FIDO2 device visible: $devices"
  else
    skip "no FIDO2 device in the VM (see dev/vm/README.md, FIDO2)"
  fi
}

main() {
  local mode="${1:-all}"
  preflight
  case "$mode" in
    all)
      check_tpm
      check_luks_and_tpm
      check_passphrases
      check_fido2
      ;;
    after-reboot)
      check_tpm
      check_tpm_after_reboot
      ;;
    expect-tpm-fail)
      check_tpm
      check_tpm_must_fail
      check_passphrases
      ;;
    *) echo "usage: $0 [all|after-reboot|expect-tpm-fail]"; exit 2 ;;
  esac
  echo
  if [ "$FAILED" -eq 0 ]; then echo "smoke test: OK"; else echo "smoke test: $FAILED check(s) FAILED"; exit 1; fi
}

main "$@"
