# petitboot_key_mgmt.bash

Key management helper for the **ssh remote mode** of the Petitboot
initramfs (see the "Remote mode" part of the header of
`petitboot_mkinitrd_aarch64.bash`).

**TL;DR:** creating a host key for `pb_hostkeypriv=` can be as simple as

```sh
./petitboot_key_mgmt.bash hostkey --out pbhostkey
./petitboot_key_mgmt.bash gen --client-pub id_pb.pub --host-priv pbhostkey --id <ip-or-hostname>
```

and copying the printed lines into the machine's `extlinux.conf` and the
client's `~/.ssh/known_hosts`. Likewise, a client key is just
`ssh-keygen -t ed25519 -f id_pb`. The script adds checking of existing
values, the `known_hosts` line, and the sticker fingerprint.

It runs on a **build machine** (needs `coreutils` + OpenSSH's
`ssh-keygen`; if `dropbearconvert` is installed it is used to replicate
exactly what the initramfs validates at boot). It is **not** part of the
initramfs and not needed for building it.

## The options (recap)

| option | what it is |
| --- | --- |
| `pb_clientkeypub` | base64 part (only) of your client **public** key line — not secret, freely rotatable |
| `pb_hostkeypriv` | base64 (one line, no whitespace) of the whole OpenSSH-format **private** key file (the ssh host key) — **optional**; if absent (or invalid) dropbear generates a host key at boot instead |

Both values contain **no whitespace** (kernel command line requirement).
The client key must be **ed25519** (the initramfs hardcodes the
`ssh-ed25519` prefix in `authorized_keys`). The host key may be any type
dropbear supports, ed25519 recommended.

## Commands

### `gen` — create the values for one machine

```sh
./petitboot_key_mgmt.bash gen --client-pub id_pb.pub \
    [--host-priv pbhostkey] [--id <ip-or-hostname>]
```

Validates the keys and prints (stdout, copy-pasteable):

- the `pb_clientkeypub=...` and `pb_hostkeypriv=...` lines for the
  `extlinux.conf` append of that machine,
- the `known_hosts` line for your client (with `--id`),
- the sticker fingerprint.

Omit `--host-priv` for the fallback mode (server-generated host key; the
fingerprint can only be determined on first connect — verify it then).

### `check` — validate values already in an extlinux.conf

```sh
./petitboot_key_mgmt.bash check --clientkeypub <value> [--hostkeypriv <value>]
```

Same checks as `gen` (plus, if `dropbearconvert` is available, the exact
boot-time conversion). Exits non-zero on any failure. Handy after
hand-editing an `extlinux.conf`.

### `hostkey` — generate a new host key pair

```sh
./petitboot_key_mgmt.bash hostkey [--out PREFIX]
```

Makes `PREFIX` (private, mode 600) + `PREFIX.pub` (OpenSSH-format
ed25519). Refuses to overwrite. One host key can be shared by a fleet of
machines; one per machine is the more private choice.

## Per-machine workflow (typical)

1. (Once) create a client key on your laptop: `ssh-keygen -t ed25519 -f id_pb`
   (one client key may serve all machines).
2. Per machine (or fleet): `./petitboot_key_mgmt.bash hostkey --out pbhostkey-<box>`
3. `./petitboot_key_mgmt.bash gen --client-pub id_pb.pub --host-priv pbhostkey-<box> --id 192.168.1.50`
4. Copy the two `pb_*` lines into that machine's `extlinux.conf` append
   line (together with `pb_ipstr`/`pb_hostname`, etc.).
5. On the client: add the printed `known_hosts` line (or pin by fingerprint
   from the sticker) and `ssh root@192.168.1.50` → the PB UI.

## Threat model (frank)

- The host key is in **plain view** on the boot partition (kernel command
  line, `dmesg`, console `exec sh`). Accepted by design — this protects
  against network sniffing/MITM only, not against hardware/console access.
- `pb_clientkeypub` is a public key; rotating it is trivial (new value in
  the conf, no client changes).
- Rotating the host key = new `pb_hostkeypriv` in the conf + updated
  `known_hosts`/sticker on the client.
