# Changelog

This is the changelog for the scripts `petitboot_mkinitrd_{aarch,riscv}64.bash`
for building the Petitboot initramfs for ARM64/AARCH64 and RISVC64.
(Helper scripts are not documented here; see inside the scripts.)
The author is Tripole unless otherwise noted.

# petitboot_mkinitrd_aarch64.bash

## [v0.25] 26-12-29 

### Changed
 - Use kexec_load() syscall on ARM64/AARCH64.

## [v0.24] 26-12-20

### Changed
 - Fix logic flow and handling of defaults in init.

## [v0.23] 26-12-17 (Tripole and Qwen3.8)

### Added
 - ssh host key on disk (option)

## [v0.22] 26-12-11 (Qwen3.8, some assistance by Tripole)

### Added
 - ssh remote mode (dropbear ssh server, static or first-connect generated
   host key).

## [v0.21] 26-11-12 (Qwen3.8, some assistance by Tripole)

### Changed
 - Reference rewrite to improve code quality:
 - Eliminated silent failures (missing files, failed downloads/patches, etc.).
 - Per-step exit code checks.
 - Global safety net w/ `set -Eeuo pipefail` + `shopt -s nullglob`
   and ERR trap (line number) with EXIT trap.
 - Clearer time stamping of results/dirs., no dir. collision.
 - Fixed autoupdate call bug (kexec-tools).
 - ARCH normalized parity with the riscv64 version (i.e. only necessary
   ARCH differences).

## [v0.19] 26-10-14

### Changed
 - Fixed bugs in invocation of remote (telnet) mode.
 - Fixed Petitboot compilation errors with newer ncurses (added patch set).
 - Style and comment cleanup.

## [v0.17] 26-02-10

### Changed
 - Rewrite of kexec wrapper.

## [v0.16] 26-01-11

### Added
 - Remote (telnet) mode.

## [v0.15] 25-12-30

### Added
 - Handling of compressed kernels.

## [v0.14] 24-12-18

### Removed
 - Support for RISCV64
   (moved to separate file; petitboot_mkinitrd_riscv64.bash).

### Changed
 - Renamed
 - Various small code updates.

## [v0.13] 24-11-20

### Added
 - Support for RISCV64.

## [v0.11] 23-10-12

### Added
 - Option to build smaller initrd.

## [v0.1] 23-10-08

### Added
 - First commit.

# petitboot_mkinitrd_riscv64.bash

## [v0.20] 26-12-20

### Changed
 - Fix logic flow and handling of defaults in init.

## [v0.19] 26-12-17 (Tripole and Qwen3.8)

### Added
 - ssh host key on disk (option)

## [v0.18] 26-12-13 (Qwen3.8)

### Added
 - ssh remote mode (dropbear ssh server, static or first-connect generated
   host key); ported from aarch64

## [v0.17] 26-11-12 (Qwen3.8, some assistance by Tripole)

### Changed
 - Reference rewrite to improve code quality:
 - Eliminated silent failures (missing files, failed downloads/patches, etc.).
 - Per-step exit code checks.
 - Global safety net w/ `set -Eeuo pipefail` + `shopt -s nullglob`
   and ERR trap (line number) with EXIT trap.
 - Clearer time stamping of results/dirs., no dir. collision.
 - Fixed autoupdate call bug (kexec-tools).
 - ARCH normalized parity with the aarch64 version (i.e. only necessary
   ARCH differences).

## [v0.15] 26-10-12

### Changed
 - Fixed bugs in invocation of remote (telnet) mode.
 - Fixed Petitboot compilation errors with newer ncurses (added patch set).
 - Style and comment cleanup.

## [v0.13] 26-02-10

### Changed
 - Rewrite of kexec wrapper.

## [v0.12] 26-01-11

### Added
 - Remote (telnet) mode.

## [v0.11] 26-01-01

### Added
 - Handling of compressed kernels.

## [v0.1] 24-12-18

### Added
 - First commit.
