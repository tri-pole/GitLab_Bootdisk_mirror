# Changelog

This is the changelog for the scripts `debuntu_dbstrap_{aarch,riscv}64.bash` for
building bootable Linux disk images.
The author is Tripole unless otherwise noted.

# debuntu_dbstrap_aarch64.bash

## [v0.18] 26-10-31

### Added
 - Option to build Devuan.

## [v0.17] 26-10-30 (Qwen)

### Changed
 - Restructured code into functions.
 - Bug fixes.
 - Improved error handling
.
## [v0.15] 25-12-08

### Changed
 - Reorg, cleanup, bugfixes.

## [v0.13] 23-06-12

### Changed
 - Names of wired network interfaces and non-free repos.

## [v0.12] 22-11-22

### Changed
 - More available editions/releases.
 - Fixed sources.list for multiple eds./rels.

## [v0.11] 22-10-10

### Changed
 - Better sources.list for Debian.

## [v0.1] 22-10-09

### Added
 - First commit.

# debuntu_dbstrap_riscv64.bash

## [v0.18] 26-10-29 (Qwen)

### Changed
 - Restructured code into functions.
 - Bug fixes.
 - Improved error handling.

### Added
 - Switch (conditional) to nspawn so that tee (of script stdout/stderr) works.

## [v0.16] 26-02-10

### Added
 - Support for Devuan.

## [v0.15] 25-12-12

### Changed
 - Refactoring, rewrite, many small fixes and improvements.

## [v0.13] 24-12-10

### Changed
 - Use PARTUUID in extlinux.conf and grub.cfg
 - Various fixes and improvements.

## [v0.12] 24-12-06

### Added
 - Automatic update of extlinux.conf

### Changed
 - Boot partition now mounted directly under /boot
 - Refactoring, partial rewrite and many small fixes.

## [v0.1] 24-11-30

### Added
 - First commit.
