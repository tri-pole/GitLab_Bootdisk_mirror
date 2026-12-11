# Linux images for RISCV64 and ARM64

Linux, e.g. Ubuntu, Debian or Devuan, can generally be installed to SBCs using
the standard installer to produce an EFI/Grub setup that can be booted with
on-board `u-boot`, at least if `u-boot` is a recent upstream/mainline version.
However, there are situations where such a version of `u-boot` is not available
(or not desirable) to install (e.g. many TV-boxes).
For these situations it is useful to have premade Linux images that can be
booted with existing `u-boot` and run-as is, only relying on `u-boot`'s ability
to do do `sysboot` via `extlinux.conf` (either directly or via chainloading of
another stage of `u-boot`).

# Image creation using scripts

Linux images with Debian, Devuan or Ubuntu for RISCV64 and ARM64/AARCH64 can
be created with the scripts
[`debuntu_dbstrap_aarch64.bash`](debuntu_dbstrap_aarch64.bash)
and [`debuntu_dbstrap_riscv64.bash`](debuntu_dbstrap_riscv64.bash).
Images built with these script can be downloaded from
[here (aarch64)](https://mega.nz/folder/CBM0hCTD#GDw2iXQpfeoqgWJ45E2Seg) and
[here (riscv64)](https://mega.nz/folder/PAtXyRgA#SI9z7Hgz2n-S7BLk2SuM2A).

## Image creation using QEMU

A convenient way to create an RISCV64/ARM64 Linux image is to run a native
ARM64/RISCV64 installer (e.g. in iso file format) in QEMU on e.g. an x86_64
host and install directly onto an SD/USB attached to the host.
These images will typically be EFI images and can be booted on a
SBC/TV-box using e.g. `Petitboot`/`u-root`.
A short description of how use QEMU for image creation like this
is given in [`README_QEMU_inst.md`](README_QEMU_inst.md).