# Development VM (QEMU + swtpm)

A local test bench for Phase 1: a Linux VM with **emulated hardware**
(UEFI firmware, TPM 2.0, extra data disks), so we can test LUKS2, TPM unlock
and later FIDO2 without real hardware.

It is not HomeOS yet. Until the image builder ADR exists, the guest is a stock
Ubuntu, and we copy our own Go binaries (`keyd`, …) into it. Later the same
script boots the HomeOS image (`--image homeos`), and several VMs side by side
stand in for friends' boxes (Phase 3).

Host: **macOS on Apple Silicon**. The arm64 guest runs at native speed through
Apple's Hypervisor.framework. No root needed.

## Install once

```sh
brew install qemu swtpm
```

## Use

```sh
dev/vm/vm.sh setup     # download + verify the image, create disks, TPM, SSH key (~1 min)
dev/vm/vm.sh start     # start swtpm + QEMU, wait until ready (~20–60 s)
dev/vm/vm.sh test      # smoke test inside the guest (see below)
dev/vm/vm.sh ssh       # shell in the guest (user "dev", sudo without password)
dev/vm/vm.sh stop      # clean shutdown
dev/vm/vm.sh help      # all commands and options
```

Run your own Go code in the VM:

```sh
GOOS=linux GOARCH=arm64 CGO_ENABLED=0 go build -o bin/linux-arm64/ ./cmd/keyd
dev/vm/vm.sh copy bin/linux-arm64/keyd
dev/vm/vm.sh ssh -- ./keyd
```

## What the smoke test checks

`guest-tests/smoke.sh` runs inside the guest as root. It **formats the test
disk** `/dev/disk/by-id/virtio-homeos-data1` and refuses to run on any host not
named `homeos-dev-*`. The passphrase is synthetic test data.

| Mode | When | Checks |
|---|---|---|
| `test` (= `all`) | any time | TPM present; LUKS2 with passphrase; TPM2 token (PCR 7); unlock by TPM only; file survives re-open; wrong passphrase rejected, right one works; FIDO2 key visible |
| `test after-reboot` | after `stop` + `start` | TPM still unlocks after a reboot, file still there |
| `test expect-tpm-fail` | after `stop` + `reset-tpm` + `start` | TPM unlock **fails** ("drives moved to new hardware"); passphrase still works (recovery path) |

Full cycle:

```sh
dev/vm/vm.sh test
dev/vm/vm.sh stop && dev/vm/vm.sh start && dev/vm/vm.sh test after-reboot
dev/vm/vm.sh stop && dev/vm/vm.sh reset-tpm && dev/vm/vm.sh start && dev/vm/vm.sh test expect-tpm-fail
```

## Files

| File | Purpose |
|---|---|
| `vm.sh` | Host script: setup, start/stop, SSH, tests. Comments explain every QEMU option. |
| `cloud-init/user-data`, `meta-data` | First-boot setup of the guest: hostname, user `dev` with a VM-only SSH key, packages (cryptsetup, tpm2-tools, libfido2, …). |
| `guest-tests/smoke.sh` | Runs inside the guest: the checks above. |
| `.state/` (git-ignored) | Image cache, and per VM: disks, UEFI variables, TPM state, SSH key, logs. |

## How it fits together

```
macOS ── vm.sh ──┬── swtpm (software TPM, state in .state/<vm>/tpm)
                 │        ▲ unix socket
                 └── qemu-system-aarch64 (hvf)
                        ├── UEFI firmware (edk2, measures boot into the TPM)
                        ├── tpm-tis-device ─── guest /dev/tpmrm0
                        ├── root disk (overlay on the cached Ubuntu image)
                        ├── data1, data2 (empty test disks)
                        ├── seed.iso (cloud-init)
                        └── network: user mode, SSH on 127.0.0.1:2222 only
```

## Options

| Variable / flag | Default | Meaning |
|---|---|---|
| `--name`, `HOMEOS_VM_NAME` | `node1` | several VMs side by side |
| `HOMEOS_VM_SSH_PORT` | `2222` | host SSH port; fixed at `setup`; use a different one per VM |
| `--image`, `HOMEOS_VM_IMAGE` | `ubuntu` | guest image (pinned release + checksum in `vm.sh`) |
| `HOMEOS_VM_MEMORY`, `HOMEOS_VM_CPUS` | `4096`, `4` | guest size |
| `HOMEOS_VM_USB` | – | `vendorid:productid` of a USB device to pass through |
| `HOMEOS_VM_STATE` | `dev/vm/.state` | state directory (keep the path short: unix socket limit) |

## Known limits and findings

- **Debian 13 does not work** as the guest: its arm64 kernel is built without
  `CONFIG_TCG_TIS`, and QEMU's only arm64 TPM device is a TIS device. The guest
  then sees no TPM. Ubuntu 26.04's kernel has the driver.
- **`ppi=off`** on the TPM device: with the default, Apple's hypervisor rejects
  QEMU's 1 KiB PPI memory region (`HV_BAD_ARGUMENT`, 16 KiB pages). PPI is not
  needed for our tests.
- **cryptsetup ≥ 2.4 tries tokens first**: `cryptsetup open --test-passphrase`
  succeeds via the TPM2 token even with a wrong passphrase. Passphrase checks
  must use `--disable-external-tokens --key-slot N`.
- **Secure Boot is off** (QEMU's edk2 build has no enrolled keys). PCR 7 then
  only reflects "Secure Boot disabled". The firmware does measure the boot
  (PCR 0 ≠ 0), so PCR policies are testable, but not identical to real
  hardware.
- **Not real hardware**: x86 reference hardware, real TPM chips and their
  quirks are tested on hardware later (Phase 5).
- **No CI run**: GitHub's runners have no Apple hypervisor. CI only runs
  `shellcheck` on these scripts. Run the smoke test locally before a PR that
  touches unlock code.

## FIDO2 (open)

macOS keeps USB security keys for itself, so passing one through to QEMU is
**best effort**:

```sh
system_profiler SPUSBDataType   # find Vendor ID / Product ID of the key
dev/vm/vm.sh stop
HOMEOS_VM_USB=1050:0407 dev/vm/vm.sh start   # example: YubiKey 5
dev/vm/vm.sh ssh -- fido2-token -L
```

QEMU's built-in `u2f-emulated` device is not an option: it speaks U2F only,
without the CTAP2 `hmac-secret` extension that `systemd-cryptenroll --fido2`
needs. A software FIDO2 authenticator inside the guest (via usbip) is the
planned fallback; it is a follow-up spike.
