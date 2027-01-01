# Petitboot bootdisk

With [`Petitboot`](https://github.com/open-power/petitboot) as a second stage
bootloader, following e.g. [`u-boot`](https://en.wikipedia.org/wiki/Das_U-Boot),
one can add multi-booting (different partitions/OS installs) capabilities to
computers that do not have this natively, e.g. TV-boxes or SBCs.
A simple way to add a second bootloader to the boot chain is to dedicate a
disk partition (e.g. on removable media) to the task and thus create a
[bootdisk](https://en.wikipedia.org/wiki/Boot_disk).

The information provided here is directly applicable to Amlogic based TV-boxes
and SBCs but should also be applicable to other SoCs with the proper
modifications of the usage of `u-boot` in the boot process.
In the companion document [README_diy-bootdisk.md](README_diy-bootdisk.md)
details for setting up a bootdisk with `Petitboot` for Amlogic based TV-boxes
are described.

_Note added in Dec. 2026:_ The material here is a reworked version of some
slightly dated information.

## Function

`Petitboot` is implemented in the form of an initramfs which is used by the
first Linux kernel booted.
The first bootloader can be any bootloader that can boot a Linux kernel but for
simplicity we assume that it is `u-boot` (standard on TV-boxes and SBCs).
This means that the first kernel must have all the module capabilities built
into the kernel for handling all the candidate boot media, as well as the
kexec mechanism (the kexec_load() or kexec_file_load() syscall).

### Steps in the boot chain

The board resident `u-boot` starts and scans storage devices for bootable
configurations, as described by the boot scripts and configuration files
known to `u-boot`.
It will detect and load a default first Linux kernel and initramfs on the
`Petitboot` based bootdisk.
This kernel and initramfs combination are crafted to run `Petitboot` which
will initiate a scan for bootable configurations as described in e.g.
`grub.cfg` files on the attached media (a few other boot configuration formats
are recognized, see below).
`Petitboot` will then present a menu where a list of the boot configurations
found will be displayed.
When a boot configuration entry is selected, `Petitboot` loads the new kernel
and initramfs from the configuration entry, and then executes a kexec reboot
into the new kernel (with associated initramfs).
The boot process is also described in
[`README_diy-bootdisk.md`](./README_diy-bootdisk.md).

`Petitboot` is capable of reading and parsing several different boot
[configuration file formats](https://open-power.github.io/petitboot/func/parsers.html),
such as `grub.cfg`, syslinux and `Petitboot`'s own
[native format.](https://lists.ozlabs.org/pipermail/petitboot/2022-January/001516.html)
More documentation about `Petitboot` can be found at the
[docs page](https://open-power.github.io/petitboot).
`Petitboot` has a built-in shell from which the commands of
[BusyBox](https://www.busybox.net/downloads/BusyBox.html)
are available so a bootdisk with `Petitboot` also can serve as a rescue disk.

## Variants

A `Petitboot` bootdisk can be set up in two variants; one with the chainloader
`u-boot.ext` and one without the chainloader (which boots using board
resident/vendor `u-boot` together with boot scripts).
The non chainloaded variant enables a faster boot process but may not work for
all TV-boxes/SBCs (depending on the resident/vendor version of `u-boot` and
kernel used to load `Petitboot`) whereas the bootdisk using chainloading can
probably be made to work for most (Amlogic based) TV-boxes/SBCs.
The non chainloaded disk is the easiest to set up, however.

_Remark:_ The term chainloading is used to describe two different things here.
First, the bootdisk itself which is chainloaded by the board resident/vendor
`u-boot`.
Second, on the so called chainloaded bootdisks the binary `u-boot.ext` is used
to chainload the kernel and initramfs that runs `Petitboot`.

It should be noted also that the bootdisks were developed for booting on
TV-boxes with a rather old code base for the resident/vendor `u-boot` (often
dating back to 2015) when `u-boot` was lacking some modern booting concepts.
More recent versions of (e.g. resident/vendor) `u-boot` implement
[Standard Boot](https://u-boot.readthedocs.io/en/latest/develop/bootstd.html)
and should e.g. be able to directly detect and parse `extlinux.conf` files.
Therefore, newer resident/vendor `u-boot` should be able to directly boot a
non chainloaded bootdisk with an added `extlinux/extlinux.conf`
(provided it is configured correctly, see e.g. the
[`u-boot` reference](https://u-boot.readthedocs.io/en/latest/develop/distro.html#boot-configuration-files)).

More info about how to set up a bootdisk with `Petitboot` can be found in
[`README_diy-bootdisk.md`](./README_diy-bootdisk.md).

## Downloads

Builds of the initramfs for `Petitboot` can be found at the bootdisk repo
[release page](https://gitlab.com/tripole-inc/bootdisk/-/releases).

## Caveats

At present, the following four caveats exist for booting Linux ARM64 with a
bootdisk using our builds of `Petitboot`:

- The standard kexec system call used on ARM64/AARCH64 for loading a new
kernel is `kexec_file_load()` and one reason for this is that the classic
`kexec_load()` syscall does not support secure boot.
When the ARM64/AARCH64 implementation of `kexec_file_load()` was merged into
the Linux kernel source it was moreover decided (see e.g.
[this LWN.net article](https://lwn.net/Articles/772126))
that any device tree binary (dtb) supplied with the kexec load command should
be ignored (otherwise security could be compromised via the dtb).
`Petitboot` follows this convention and uses the `kexec -l` command from
kexec-tools for loading the kernel and this command defaults (in modern
versions of kexec-tools) to trying the `kexec_file_load()` syscall first.
Therefore, the default behavior of `Petitboot` on ARM64/AARCH64 is to
effectively ignore the dtb listed in the target boot configuration (as
indicated e.g. in a `grub.cfg` file).
However, there may be instances where it is motivated to load an entirely new
dtb file and therefore we have implemented a workaround in the wrapper to the
kexec command used by `Petitboot` so that the classic `kexec_load()` syscall
is used instead and the dtb listed on the target boot configuration is loaded
along with the target kernel and initramfs __if the dtb entry is present__.
To get the otherwise default ARM64/AARCH64 behavior one simply has to omit the
dtb entry for the target boot configuration(s).

- We have configured `Petitboot` to have only USB, DISK and OPTICAL as default
boot target types.
Despite this, `Petitboot` sets up network interfaces for netbooting and tries
to establish network connections.
Since this is not desirable for everyone we have added an option to run
`Petitboot` in a network namespace where only the loopback interface `lo` can
be brought up.

- `Petitboot` searches the following locations for a Grub boot configuration
(cf. Petitboot source `discover/grub2/grub2.c`):

```
    "/grub.cfg",
    "/menu.lst",
    "/grub/grub.cfg",
    "/grub2/grub.cfg",
    "/grub/menu.lst",
    "/boot/grub/grub.cfg",
    "/boot/grub2/grub.cfg",
    "/boot/grub/menu.lst",
    "/efi/boot/grub.cfg",
    "/GRUB.CFG",
    "/MENU.LST",
    "/GRUB/GRUB.CFG",
    "/GRUB2/GRUB.CFG",
    "/GRUB/MENU.LST",
    "/BOOT/GRUB/GRUB.CFG",
    "/BOOT/GRUB/MENU.LST",
    "/EFI/BOOT/GRUB.CFG",
    "/EFI/BOOT/grub.cfg"
```

- Autobooting is enabled with a 60s delay but can be controlled via a kernel
  command line argument.

- The kernel running `u-root` must be able to boot from the target media
(SD, USB, etc) without help of modules so all required functionality must be
present in the kernel as built-in.

Our builds of `Petitboot` have a number of configuration options (apart from
those mentioned above) that are passed as parameters on the command line for
the kernel running `Petitboot`.
These, and other properties, are documented in the build scripts
[`petitboot_mkinitrd_aarch64.bash`](../petitboot_mkinitrd_aarch64.bash)
and [`petitboot_mkinitrd_riscv64.bash`](../petitboot_mkinitrd_riscv64.bash).

## Platforms tested

Our builds of `Petitboot` have been tested tested on several SBCs, such as
Libre Computer Le Potato, Radxa Dragon Q6A (chainloaded by EFI/Grub) and
Starfive's VisionFive 2 (v1.3b).
The builds have have also been tested on Amlogic s922x TV-boxes; the Beelink GT
King Pro and the Ugoos Am6 plus, and on one Rockchip rk3318 box; the h96max v11.
In this process a number of Linux distributions have been tested; multiple
versions of Ubuntu and Debian/Devuan, openSUSE and Fedora.

## Authorship

The C-language source codes for the `Petitboot` core functionality, and the
tools used in the `Petitboot` initramfs (`Busybox`,`kexec-tools`, `eudev`
etc.), are due to their respective authors; I have no part in that.
My contribution lies in providing the scripts
[`petitboot_mkinitrd_aarch64.bash`](../petitboot_mkinitrd_aarch64.bash)
and [`petitboot_mkinitrd_riscv64.bash`](../petitboot_mkinitrd_riscv64.bash)
for building the initramfs, with specially crafted scripts inside.
The build scripts makes the deployment on ARM64/AARCH64 and RISCV64 easy and
adds functionality (such as remote mode) through the scripts inside the
initramfs (e.g. `/init`, `/sbin/kexec_wrapper.sh`).

## Acknowledgment

Many thanks to user JFL at e.g. the Beelink and Manjaro forums for helping me
test, debug and develop early versions of bootdisks using `Petitboot`.
