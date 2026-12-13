
# bootdisk

__News:__
`Petitboot` built with our scripts now runs on both on ARM64/AARCH64 and
RISCV64, e.g. on VisionFive 2 (on UART/serial console, and on HDMI if the
kernel supports it). For both architectures the ability to boot compressed
kernels (e.g. recent Fedora) has also been added as well as an option for
remote mode (Petitboot UI over telnet or ssh).

__TL;DR:__
On an single board computer (SBC) or TV-box with working u-boot you can get
a versatile menu driven ("multi-boot") bootloader by simply replacing the
default Linux initramfs with an initramfs containing the `Petitboot` or
`u-root` bootloader (provided your default Linux kernel has `kexec` and
built in capabilities to read the boot media).
Downloads of Petitboot initramfs for AARCH64 and RISCV64 are provided at the
[GitLab release page](https://gitlab.com/tripole-inc/bootdisk/-/releases) and
more download options are given below.

__Bootloaders with menu driven UI:__
This repo contains, mostly, information about some
[bootloaders](https://en.wikipedia.org/wiki/Bootloader) and
[bootdisks](https://en.wikipedia.org/wiki/Boot_disk) for
[SBCs](https://en.wikipedia.org/wiki/Single-board_computer) and
[TV-boxes](https://en.wikipedia.org/wiki/Digital_media_player).
With a bootdisk using one of these bootloaders you can e.g. boot many
("generic") ARM64 or RISCV64 Linux images from major distributions that have
grub boot configurations, such as Fedora, Ubuntu, Debian and openSuse.
Booting can be done without any EFI capabilities (e.g. using old u-boot) and
the bootloader offers a menu of bootable configurations found on attached media.
An example of a use case for SBCs/TV-boxes is to have a bootdisk installed on
SD and have several Linux distros installed on USBs or to choose from.
Another example of use case is to set up a bootdisk on non-removable media such
as eMMC to boot e.g. several different distros installed on different partitions
on an nvme or SATA SSD.
The term bootdisk should thus here be interpreted in a generalized sense to
mean either a bootdisk in the traditional sense or simply a dedicated boot
partition (used early in the boot chain) that holds one of these bootloaders
to act as a new intermediate stage in the boot process.

__Setting up a bootdisk:__
A bootdisk can be set up using one of the two bootloaders
[`Petitboot`](https://open-power.github.io/petitboot/)
and [`u-root`](https://u-root.org/), both of which employ a
[chainloading](https://en.wikipedia.org/wiki/Chain_loading) mechanism
utilizing the Linux [`kexec`](https://en.wikipedia.org/wiki/Kexec)
[system call](https://wiki.archlinux.org/title/Kexec).
(The repo contains two main scripts for building `Petitboot` as well as
helper scripts and documentation, see below.)
The two bootloaders provide the same basic functionality and both are
implemented in the form of an initramfs.
`Petitboot` provides a somewhat nicer UI (cf. screenshots below) and can boot
[grub](https://wiki.archlinux.org/title/GRUB) configurations defined in
`grub.cfg`, and works for both ARM64 and RISCV64 (including `bzImage`).
`Petitboot` can also operate in remote mode where the UI is served over telnet
or ssh, enabling completely headless multiboot.
On the other hand, `u-root` (which recently got support for RISCV64) can boot
(simple) grub configurations as well as a subset of
[syslinux](https://wiki.syslinux.org/wiki/index.php?title=SYSLINUX)
configurations,
[including](https://github.com/u-root/u-root/blob/main/pkg/boot/syslinux/syslinux.go)
the `extlinux.conf` configurations used by
[`u-boot`](https://en.wikipedia.org/wiki/Das_U-Boot).
(The bootloader components of `u-root` are known by other names, one of them
being `Linuxboot`; we use the collective name `u-root`.)

__History:__
The bootdisk concept discussed here was originally utilized as an aid for
booting on ARM64 SBCs/TV-boxes where an older resident/vendor `u-boot` was
installed that typically did not support booting using `extlinux.conf` and
therefore needed various scripts/tricks (such as `u-boot` chainloading) for
booting.
In case a modern `u-boot` is used which is capable of using `extlinux.conf`
it is straightforward to set up a bootdisk since this essentially amounts to
installing an appropriate kernel and dtb to work with the initramfs that
holds either `Petitboot` or `u-root`.
(This is typically all that is needed on a RISCV64 box.)
Some (mostly outdated) info about the bootdisk concept in the older (`u-boot`)
boot script setting for ARM64 can be found in the [attic](attic) area.

## Building Petitboot and u-root

An initramfs for `Petitboot` can be built from source, either manually using
the C source at [Github](https://github.com/open-power/petitboot) or using the
scripts [`petitboot_mkinird_riscv64.bash`](petitboot_mkinitrd_riscv64.bash)
and [`petitboot_mkinird_aarch64.bash`](petitboot_mkinitrd_aarch64.bash).
Initramfs built with these scripts provide additional functionality over that
which is present in the `Petitboot` code at Github, such as remote mode.
The build scripts can be executed natively on an RISCV64/ARM64 host or an
RISCV64/ARM64 build host run in a QEMU emulator.
Alternatively, the scripts can be run in a docker environment and there is a
wrapper for this,
[`petitboot_build_wrapper.bash`](petitboot_build_wrapper.bash), but manually is
also straightforward, see
[`README_docker_petitboot_mkinitrd.md`](README_docker_petitboot_mkinitrd.md).
Initramfs with `Petitboot` built using a CI/CD pipeline with the native build
scripts are released here at the
[GitLab release page](https://gitlab.com/tripole-inc/bootdisk/-/releases) and
more downloads can be found at
[here](https://mega.nz/folder/WclhUTpJ#jobsjgxDvph2OfXZYwyxOw) (along with some
setup notes).

An initramfs for `u-root` can be built from the `Go` source using a recent
version of (the toolchain) `Go`, see
[u-root at Github](https://github.com/u-root/u-root).
Initramfs with `u-root` built like this can be found
[here](https://mega.nz/folder/SMt1VLSY#VTR2-eZv4jC7PH4hASp0tg).

## Screenshots

Some examples of the boot screen in `Petitboot` and `u-root`.

### Petitboot

`Petitboot` running on VisionFive 2 with serial console display (80x24 window).

![Boot menu in Petitboot](/images/petitboot_riscv64_bootscr.png "petitboot")*The
boot menu screen in Petitboot running on VisionFive 2 with bootable Linux images
on SD, USB and nvme.*

An older (low resolution) screenshot of `Petitboot` running on Ugoos AM6 plus
with display on HDMI screen (1366x768 resolution).

![Boot menu in Petitboot](/images/petitboot-bootscreen.png "petitboot")*The
boot menu screen encountered after boot with a Petitboot bootdisk.*

### u-root

An older (low resolution) screenshot of `u-root` running on Ugoos AM6 plus
with display on HDMI screen (1366x768 resolution).

![Boot menu in u-root](/images/u-root-bootmenu.png "u-root boot")*The menu
of bootable images displayed after u-root has scanned the attached devices
(here three USB sticks attached via a USB hub).*

## Acknowledgment

In some later versions of the build scripts here I have used a local instance
of a Qwen LLM to update/produce code. Qwen's contributions are indicated in the
[`CHANGELOG.md`](CHANGELOG.md) and in the headers of the individual files.

## Disclaimer

All information here is to the best of my knowledge.
I take no responsibility for any consequences of its use, so use at your own
risk.
