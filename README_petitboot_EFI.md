# Petitboot on EFI

__Rationale:__
Also on a computer that boots via EFI, for instance with `Grub`, it can be
useful add also `Petitboot` built with our scripts in order to be able to do
remote multi-boot (over telnet or ssh).

__Work needed for setup:__
To an existing EFI partition one only needs to add four files; a Linux kernel
for running `Petitboot`, the `Petitboot` initramfs, a dtb file and a grub
binary crafted for the purpose.

## The EFI partition structure

The EFI layout to be used is the following. The top two directories are `EFI`
and `petitboot`

```
.
├── EFI
└── petitboot
```

where the `EFI` and `petitboot` file hierarchies are

```
EFI/
├── BOOT
│    └── BOOTAA64.EFI
└── grub
    ├── arm64-efi     <- Here be grub modules
    ├── grubaa64.efi  <- Just a convenience copy of BOOTAA64.EFI above
    └── grub.cfg      <- Make sure the paths in here to /petitboot are correct
```

and

```
petitboot/
├── initrd-pb-v1.15-aarch64-3p-261112
├── qcs6490-radxa-dragon-q6a.dtb <- can be commented out in grub.cfg
└── vmlinuz-7.3.7-q6a-3p
```

The kernel image `vmlinuz-7.3.7-q6a-3p` indicated here can be any kernel that
can boot the initramfs holding `Petitboot`, such as
`initrd-pb-v1.15-aarch64-3p-261112` above.

## Generic EFI binary

Make a generic aarch64 grub EFI binary with path `/EFI/grub`:
It must be done on a box where the command `grub-mkimage` (from the package
`grub2-common`) is installed, e.g. a QEMU box.

```
grub-mkimage -o grubaa64.efi \
  -O arm64-efi \
  -p "(,gpt1)/EFI/grub" \
  -d /usr/lib/grub/arm64-efi \
  --compression=xz \
  efi_gop efinet linux \
  configfile echo eval search search_fs_uuid search_label \
  part_gpt fat ext2 gzio normal terminal terminfo
```

Copy this binary (`grubaa64.efi`) to the generic EFI binary name;
`/EFI/BOOT/BOOTAA64.EFI`
Also, copy over all the contents from another EFI box in the grub/arm64-efi
dir (a lot of grub modules).

That's it.
