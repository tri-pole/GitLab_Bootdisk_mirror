# Changelog

This is the changelog for the scripts `{arm,riscv}64_kbuild.bash` for building
Linux kernels for ARM64/AARCH64 and RISVC64.
The author is Tripole unless otherwise noted.

# arm64_kbuild.bash

## [v0.15] 26-10-19 (Qwen)

### Added
 - More robust error handling.

### Changed
 - Restructured code into functions.
 - Fixed several bugs relating to (possible) silent failures.
 - Improved prerequisite checking and parameter handling.

## [v0.13] 24-06-02

### Added
 - Allow for kernel with 2 digit version number.

### Changed
 - Updated paths to rootfs.

## [v0.12] 23-11-12

### Changed
 - Bump version.

## [v0.11] 23-08-27

### Changed
 - Bump version.

## [v0.1] 23-03-20

### Added
 - First commit.

# riscv64_kbuild.bash

## [v0.15] 26-10-20 (Qwen)

### Added
 - More robust error handling.

### Changed
 - Restructured code into functions.
 - Fixed several bugs relating to (possible) silent failures.
 - Improved prerequisite checking and parameters handling.
 - Mostly aligned with arm64_kbuild.bash

## [v0.1] 24-11-19

### Added
 - First version.
