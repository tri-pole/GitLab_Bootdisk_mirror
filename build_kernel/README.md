# Linux kernels for ARM64/AARCH64 and RISCV64

It is often convenient to be able to build a custom kernel, put it in a tarball
and install it ("manually") side-by-side with a packaged kernel.
This procedure can be used for testing out new features but also to create
kernels for special purposes, such as running the initramfs for `Petitboot`.

## RISCV64 Linux kernel

Linux kernels for RISCV64 can be built with the script
[`riscv64_kbuild.bash`](riscv64_kbuild.bash) on an x86_64 or RISCV64 build
host.
The script produces simple gzipped tarballs with boot files (kernel image,
initramfs etc.), the module tree, header files and dtbs, for the board
manufacturers selected.
It can be used to produce the `vf2-3pole` line of kernels (for VisionFive 2)
which have `kexec()` enabled and can be used to run `Petitboot/u-root`.
Downloads of tarballs of `vf2-3pole` kernels can be found
[here](https://mega.nz/folder/jJdTCSQQ#he0JD-96HmJIQDow-QC-VQ).

## ARM64/AARCH64 Linux kernel

Kernels for ARM64/AARCH64 can be built with the script
[`arm64_kbuild.bash`](arm64_kbuild.bash) on an x86_64 or ARM64 build host.
The script produces gzipped tarballs with boot files (kernel image, initramfs
etc.), the module tree, header files and dtbs, for the board manufacturers
selected.
For instance, it can be used to produce the `3pole` line of ARM64 kernels
(which have `kexec()` enabled and can be used to run `Petitboot`/`u-root`).
These kernels are adapted for Amlogic TV-boxes but has support also for
Rockchip and Allwinner.
Downloads of the `3pole` series of kernels can be found
[here](https://mega.nz/folder/GJNjjSAY#Zru4DqCa6hyYnnkGuw02Rw).