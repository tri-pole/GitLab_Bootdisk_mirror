# u-root bootdisk

[`u-root`](https://u-root.org) is name of a collection of tools for booting
using the kexec (warm boot) mechanism in the Linux kernel.
With `u-root` as a second stage bootloader, following e.g.
[`u-boot`](https://en.wikipedia.org/wiki/Das_U-Boot), one can add multi-booting
(different partitions/OS installs) capabilities to computers that do not have
this natively, e.g. TV-boxes.
A simple way to add a second bootloader to the boot chain is to dedicate a disk
partition (e.g. on removable media) to the task and thus create a
[bootdisk](https://en.wikipedia.org/wiki/Boot_disk).

This document gives some background to multi-booting with `u-root` and in the
companion document [README_diy-bootdisk.md](README_diy-bootdisk.md) details
for setting up a bootdisk for Amlogic SoC based TV-boxes are described.

_Note added in Dec. 2026:_ The information here is slightly dated and is mostly
for historical context but could still be useful for TV-boxes.

## Function

`u-root` is implemented in the form on an initramfs which is run by the first
Linux kernel booted.
The first bootloader can be any bootloader that can boot a Linux kernel but
for simplicitly we assume that it is `u-boot` (standard on TV boxes).
This means that the first kernel must have all the module capabilities built
into the kernel for handling all the candidate boot media, as well as for the
kexec mechanism (on ARM64AARCH64 the default is currently the syscall
`kexec_file_load()`).

### Steps in boot chain

The board resident `u-boot` starts and scans storage devices for bootable
configurations, as described by the boot scripts and configuration files
known to `u-boot`.
It will detect and load a default first Linux kernel and initramfs on the
`u-root` based bootdisk.
This kernel and initramfs combination are crafted to run (a subset of) the
tools from `u-root`.
These tools will initiate a scan for for bootable grub (or syslinux)
configurations on the attached media and the results of the scan will be
presented in a boot menu (see below).
When an entry is selected, a function of `u-root` loads the new kernel and
initramfs from the final boot target Linux image, and then executes a
kexec reboot into the new kernel (and its associated initramfs).
The boot process is also described in
[`README_diy-bootdisk.md`](./README_diy-bootdisk.md).

It should be noted that since `u-root` scans also for bootable syslinux
configurations (e.g. `extlinux.conf`) bootdisk with `u-root` can boot also disk
images that are set up for `u-boot` chainloading with `u-boot.ext` (simply
because `u-root` bypasses `u-boot.ext` on the image to be booted). Therefore, a
bootdisk with `u-root` implements a unified boot solution for the final stages
of booting and provides a separating layer between the SoC/board specific parts
of the boot process and the parts shared among Linux distributions.

More information about `u-root` can be found at `u-root`'s
[homepage](https://u-root.org) and the general purpose commands
available at the `u-root` shell prompt are listed at `u-root`'s GitHub page
[here](https://github.com/u-root/u-root/tree/main/cmds/core).

The information provided here is directly applicable to Amlogic based
TV-boxes/SBCs but but should also be applicable to other SOCs with the
proper modifications of the usage of `u-boot` in the boot process.

## Variants

A `u-root` bootdisk can be set up in two variants; one with the chainloader
`u-boot.ext` and one without the chainloader (which boots using board
resident/vendor `u-boot` together with boot scripts on the `u-root-bootdisk`).
The latter non chainloaded version enables a faster boot process but may not
work for all TV-boxes/SBCs (this depends on the, typically older,
resident/vendor version of `u-boot` and the kernel used to boot `u-root`)
whereas the bootdisk using chainloading can probably be made to work for most
(Amlogic based) TV-boxes/SBCs. The non chainloaded disk is the easiest to set
up, however.

_Remark:_ The term chainloading is used to describe two different things here.
First, the bootdisk itself which is chainloaded by the board resident/vendor
`u-boot`.
Second, on one of the bootdisks the binary `u-boot.ext` is used to chainload
the kernel and initramfs that runs `u-boot`.

It should be noted also that the bootdisks were developed for booting on
TV-boxes with a rather old code base for the resident/vendor `u-boot` (often
dating back to 2015) when `u-boot` was lacking some modern booting concepts.
More recent versions of (e.g. resident/vendor) `u-boot` implement
[`u-boot` Standard Boot](https://u-boot.readthedocs.io/en/latest/develop/bootstd.html)
and should e.g. be able to directly detect and parse `extlinux.conf` files.
Therefore, newer resident/vendor `u-boot` should be able to directly boot a
non chainloaded bootdisk with an added `extlinux/extlinux.conf` (provided it
is configured correctly, see e.g.
[the `u-boot` reference](https://u-boot.readthedocs.io/en/latest/develop/distro.html#boot-configuration-files)).

More info about the internals of `u-root` and how to build and customize it
can be found in [`README_diy-bootdisk.md`](./README_diy-bootdisk.md).

## Downloads

Builds of the initramfs for `u-root` can be found
[here](https://mega.nz/folder/SMt1VLSY#VTR2-eZv4jC7PH4hASp0tg).

## Caveats

At present, the following four caveats exist for booting Linux ARM64 with
`u-root` (loaded by `u-boot`):

- The device tree (dtb) blob present on the target image (as indicated in the
`grub.cfg` or `extlinux.conf` file) is not picked up and loaded along with the
target kernel and initramfs.
Instead, the dtb residing on the u-root-bootdisk (and used by the `u-root`
kernel) is inherited.
This is due to `u-root` implementing the `kexec_file_load()` call which, on
ARM64/AARCH64, ignores the dtb load parameter (a design decision), see e.g.
[this LWN.net article](https://lwn.net/Articles/772126/).

- The file system where the target kernel and initramfs reside must be one of
the following four types; FAT16, FAT32, EXT4 or XFS.
(The file system type is detected by `u-root` by using magic numbers during
scan so e.g. an EXT4 file system on a partition inside a hybrid iso image is
permitted.)

- The `grub.cfg` file must reside in one of a few standard locations:
On each partition searched, the `u-root` function `grub()` used in
`localboot()` searches to a depth of 4 all subdirectories of
`boot,EFI,efi,grub,grub2` for the file `grub.cfg`.

- The kernel running `u-root` must be able to boot from the target media
(SD, USB, etc) without help of modules so all required functionality must be
present in the kernel as built-in.

Part of the bootdisk idea for TV-boxes was originally to be able to have the
bootdisk on SD and have several different USBs with boot target Linux distros
attached during boot, and then simply use the bootdisk as a boot selection
tool.
This works as intended on the two platforms tested (see below) but for other
boxes some experimentation may be needed with e.g. the bootdisk on USB, with
different `u-boot.ext` etc.

The above assumes that the boot order of `u-boot` is set up so that external
media is searched first, typically starting with SD (this is sometimes called
multiboot also for `u-boot`).
If this is not enabled by default, a "toothpick" reset (a.k.a. "user reset"
or "update") with an appropriate Linux image attached (such as one of the
bootdisks) can in general be used to alter the boot order on TV-boxes (see
also [`README_diy-bootdisk.md`](./README_diy-bootdisk.md)).


## Platforms tested

The `u-root` bootdisk concept has been tested on two Amlogic s922x TV-boxes;
the Beelink GT King Pro and the Ugoos Am6 plus, booting a large number of
Linux distributions.
The initramfs that implements `u-root` is generic and should work with any
other SoC but the kernel on the bootdisk that runs `u-root` might only work
with Amlogic boxes (although the kernel on the bootdisk has been compiled
with support also for Allwinner and Rockchip SoCs).

## Screenshot

An older (low resolution) screenshot of `u-root` running on Ugoos AM6 plus
with display on HDMI screen (1366x768 resolution).

![Boot menu in u-root](../images/u-root-bootmenu.png "u-root boot")*The menu
of bootable images displayed after u-root has scanned the attached devices
(here three USB sticks attached via a USB hub).*

## Authorship

Nothing of what is presented here is my original work.
Detailed descriptions of the sources of my material can be found in
[`README_diy-bootdisk.md`](./README_diy-bootdisk.md).
In some cases, such as boot script files, the material has been used and
evolved, with small modifications, in several projects or by several people.
To properly trace the origin of various ideas/concepts one has to follow the
links backwards from my sources. Two projects that have produced many of the
original versions of scripts are [LibreElec](https://libreelec.tv) and
[Armbian](https://www.armbian.com).

## Acknowledgement

Many thanks to user JFL at e.g. the Beelink and Manjaro forums for helping me
test, debug and develop bootdisks.
