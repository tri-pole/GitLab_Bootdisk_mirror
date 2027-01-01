# bootdisk

__News:__
`Petitboot` built with our scripts now runs on ARM64/AARCH64 and RISCV64.
An option for remote mode  (`Petitboot` UI over telnet or ssh) has been added
as well as the ability to boot compressed kernels (e.g. Fedora).

__TL;DR:__
On an single board computer (SBC) or TV-box with working first stage bootloader
(e.g. `u-boot`) you can get a versatile menu driven ("multi-boot") bootloader
by replacing the default Linux initramfs with an initramfs containing
`Petitboot` (provided the default Linux kernel has `kexec` and built-in
capabilities to mount and read the boot media).
Downloads of `Petitboot` initramfs for ARM64/AARCH64 and RISCV64 are provided at the
[GitLab release page](https://gitlab.com/tripole-inc/bootdisk/-/releases).

## Multi-boot

This repo contains material related to the `Petitboot`
[bootloader](https://en.wikipedia.org/wiki/Bootloader) for
[multi-booting](https://en.wikipedia.org/wiki/Multi-booting) with focus on
[SBCs](https://en.wikipedia.org/wiki/Single-board_computer) and
[TV-boxes](https://en.wikipedia.org/wiki/Digital_media_player).

A multi-boot capable bootloader that is able to detect and load kernels from
various forms of attached storage media (SD,USB,eMMC,nvme,CD) is particularly
useful on SBCs and TV-boxes running Linux where testing and experimenting is
often a core use case.
Such a bootloader can itself be set up on removable media, in which case a
traditional [bootdisk](https://en.wikipedia.org/wiki/Boot_disk) is effectively
produced, or can be installed on stationary storage media (a generalized
version of the bootdisk concept).
In both cases the multi-boot capable bootloader is deployed using
[chainloading](https://en.wikipedia.org/wiki/Chain_loading), typically
preceded first stage bootloader such as
[`u-boot`](https://en.wikipedia.org/wiki/Das_U-Boot).

Historically the bootdisk concept applied here (with `Petitboot`) was developed
as a means to enable booting of Linux disk images for TV-boxes that were not
easily bootable by the resident/vendor `u-boot` but were easily bootable with
e.g. `Petitboot` trough the existence of valid [Grub](`grub.cfg`) boot
configurations in [`grub.cfg`](https://wiki.archlinux.org/title/GRUB) on the
images.
Details about setting up `Petitboot` for booting on a TV-box can be found in
the [attic](./attic) area.

This repo also has scripts for building Linux kernels in
[build_kernel](./build_kernel) and for creating Linux OS images in
[create_osimage](./create_osimage).

## Petitboot

`Petitboot` is a multi-boot capable bootloader implemented in the form of an
[initramfs](https://en.wikipedia.org/wiki/Initial_ramdisk) where booting is
done via the Linux [`kexec`](https://en.wikipedia.org/wiki/Kexec)
[system call](https://en.wikipedia.org/wiki/System_call).
The initramfs also contains tools that can be used for OS rescue operations;
these tools are accessible from the shell prompt in `Petitboot`.
When booting with `Petitboot` the first stage bootloader (typically `u-boot`)
is configured to load the initramfs holding `Petitboot` together with a Linux
kernel running it.
The kernel can be fairly generic:
Essentially, all it needs is the functionality for mounting and reading the
target boot media as built-in in the kernel (i.e. not as modules) and to have
the `kexec` boot functionality enabled (in our builds; `kexec_load()` on
ARM64/AARCH64 and `kexec_file_load()` on RISCV64).
More details about how to set up `Petitboot` can be found in the build scripts
listed below.

### Building Petitboot

An initramfs for `Petitboot` can be built manually from the
[`C` source code](https://github.com/open-power/petitboot) together with the
codes for `Busybox` and the other tools needed inside the initramfs; see e.g.
the outline by
[Raptor Engineering.](https://www.raptorengineering.com/content/kb/1.html)
The `Petitboot` initramfs can also be created using our build scripts
[`petitboot_mkinird_aarch64.bash`](petitboot_mkinitrd_aarch64.bash) and
[`petitboot_mkinird_riscv64.bash`](petitboot_mkinitrd_riscv64.bash)
(instructions inside the scripts).
Initramfs created with these scripts provide additional functionality over that
which is normally present in `Petitboot`, such as remote mode.
The build scripts can be executed natively on an ARM64/AARCH64 or RISCV64 build
host, or in a QEMU emulator.
Alternatively, the scripts can be run in a docker environment, for instance
using the wrapper script
[`petitboot_build_wrapper.bash`](petitboot_build_wrapper.bash).
Manual (docker) build using the build scripts is also straightforward, see
[`README_docker_petitboot_mkinitrd.md`](README_docker_petitboot_mkinitrd.md).

### Releases

Releases of initramfs with `Petitboot` built using the native build scripts in
a GitLab CI/CD pipeline are posted at the
[bootdisk release page](https://gitlab.com/tripole-inc/bootdisk/-/releases) and
more downloads can be found
[here](https://mega.nz/folder/WclhUTpJ#jobsjgxDvph2OfXZYwyxOw) (along with some
setup notes).

## Screenshots

Some examples of the boot screen in `Petitboot`.

### Petitboot

`Petitboot` running on VisionFive 2 with serial console display (80x24 window).

![Boot menu in Petitboot](./images/petitboot_riscv64_bootscr.png "Petitboot")*The
boot menu screen in Petitboot running on VisionFive 2 with bootable Linux images
on SD, USB and nvme.*

`Petitboot` running on Radxa Dragon Q6A in remote mode (80x24 window).

![Boot menu in Petitboot](./images/petitboot_q6a_bootscr.png "Petitboot")*The
boot menu screen in Petitboot (chainloaded via EFI/Grub) running on Radxa Dragon
Q6A with bootable Linux images on nvme and eMMC. (The kernels < 7.2.y here
do not have enough support for this board.)*

An older (low resolution) screenshot of `Petitboot` running on Ugoos AM6 plus
with display on HDMI screen (1366x768 resolution).

![Boot menu in Petitboot](./images/petitboot-bootscreen.png "Petitboot")*The
boot menu screen in Petitboot.*

## Acknowledgment

In some later versions of the build scripts here I have used a local instance
of a Qwen LLM to update/produce code. Qwen's contributions are indicated in the
[`CHANGELOG.md`](CHANGELOG.md) and in the headers of the individual files.

## Disclaimer

All information here is to the best of my knowledge.
I take no responsibility for any consequences of its use, so use at your own
risk.
