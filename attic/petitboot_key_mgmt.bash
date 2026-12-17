#!/bin/bash

# petitboot_key_mgmt.bash
# 26-12-11: v0.1, Qwen3.8
#
# TL;DR: Creation of a server host key for use with Petitboot's
# pb_hostkeypriv= statement on the kernel command line (for the kernel
# running Petitboot) can be as simple as:
#   ./petitboot_key_mgmt.bash hostkey --out pbhostkey
#   ./petitboot_key_mgmt.bash gen --client-pub id_pb.pub --host-priv pbhostkey \
#       --id <ip-or-hostname>
# and then copying the printed lines into the machine's extlinux.conf and
# the client's known_hosts. Likewise, creation of a client key can be as
# simple as: ssh-keygen -t ed25519 -f id_pb
# This script provides more functionality; to check keys, to create kernel
# command line templates, and to generate the known_hosts line and the
# sticker fingerprint (see the commands below and the README).
#
# Key helper for the ssh remote mode of the Petitboot initramfs (see the
# "Remote mode" part of the header of petitboot_mkinitrd_{aarch,riscv}64.bash
# and the README_petitboot_key_mgmt.md).
#
# This script runs on a BUILD machine. Requirements: coreutils (base64) and
# OpenSSH's ssh-keygen. If dropbearconvert is also installed it is used to
# replicate EXACTLY the validation the initramfs performs at boot.
#
# It is NOT part of the initramfs and is NOT needed for building the
# initramfs; it only prepares the per-machine kernel command line options
# (pb_clientkeypub, pb_hostkeypriv) and the client side artifacts.
#
# Usage:
#   ./petitboot_key_mgmt.bash gen     --client-pub FILE [--host-priv FILE] [--id ID]
#   ./petitboot_key_mgmt.bash check   --clientkeypub VALUE [--hostkeypriv VALUE]
#   ./petitboot_key_mgmt.bash hostkey [--out PREFIX]
#
# gen     : create the option values for one machine (stdout), plus the
#           known_hosts line and the sticker fingerprint. The host key is
#           optional (see the README); omit --host-priv for the fallback.
# check   : validate option values that are already in an extlinux.conf
#           (e.g. after hand-editing it). Exits non-zero on any failure.
# hostkey : generate a new ed25519 host key pair (OpenSSH format).
#
# Log messages go to stderr; the RESULT of "gen" goes to stdout, so it can
# be captured/redirected cleanly (the mkinitrd scripts log to stdout; this
# tool is the exception, on purpose).

# --- Logging helpers (kbuild style, cf. petitboot_mkinitrd_aarch64.bash) ----
if [[ -t 2 ]]; then
    c_info=$'\033[94m'
    c_warn=$'\033[93m'
    c_err=$'\033[91m'
    c_ok=$'\033[92m'
    c_reset=$'\033[0m'
else
    c_info=""
    c_warn=""
    c_err=""
    c_ok=""
    c_reset=""
fi

log_info() { printf '[%s Info %s] %s\n' "$c_info" "$c_reset" "$*" >&2; }
log_warn() { printf '[%s Warning %s] %s\n' "$c_warn" "$c_reset" "$*" >&2; }
log_err()  { printf '[%s Error %s] %s\n' "$c_err" "$c_reset" "$*" >&2; }
log_ok()   { printf '[%s OK %s] %s\n' "$c_ok" "$c_reset" "$*" >&2; }

# --- Global error handling (kbuild style) -----------------------------------
# set -e: abort on any unhandled command failure; -E: the ERR trap is
# inherited by functions; -u: abort on unset variables; pipefail: a failing
# command anywhere in a pipeline fails the pipeline. The ERR trap reports
# unexpected failures; the command functions below handle their own
# (expected) failures and return 1, which the dispatch turns into a
# non-zero exit without the trap firing.
set -Eeuo pipefail
on_error() {
    local rc=$?
    log_err " Command failed at line $1 (exit code $rc)."
    exit "$rc"
}
trap 'on_error $LINENO' ERR

# Temp area for decoded key material (secret; 700 perms, removed on exit).
workdir=$(mktemp -d)
chmod 700 "$workdir"
trap 'rm -rf "$workdir"' EXIT

# --- Prerequisites -----------------------------------------------------------
for tool in base64 mktemp ssh-keygen awk; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        log_err " Required tool '$tool' not found, exiting."
        exit 1
    fi
done
have_dropbearconvert=0
if command -v dropbearconvert >/dev/null 2>&1; then
    have_dropbearconvert=1
fi

# --- Small helpers ------------------------------------------------------------

usage() {
    sed -n '/^# Usage:/,/^# hostkey/p' "$0" | sed 's/^# \{0,1\}//' >&2
    echo "See also README_petitboot_key_mgmt.md" >&2
}

is_base64_oneline() {
    # $1 = value. True if it is a non-empty base64 string with no whitespace.
    [[ -n "$1" && ! "$1" =~ [[:space:]] && "$1" =~ ^[A-Za-z0-9+/]+={0,2}$ ]]
}

extract_clientkeypub() {
    # $1 = the client PUBLIC key file (authorized_keys format). Prints the
    # base64 part (field 2) of the first "ssh-ed25519" line.
    local line
    line=$(awk '$1 == "ssh-ed25519" { print $2; exit }' "$1")
    if [[ -z "$line" ]]; then
        log_err " No 'ssh-ed25519' public key line found in $1 (expected the"
        echo "          .pub file, e.g. id_pb.pub)." >&2
        return 1
    fi
    printf '%s\n' "$line"
}

check_clientkeypub() {
    # $1 = a pb_clientkeypub value. Returns 0 if it is a valid ed25519 client
    # public key (the initramfs hardcodes the "ssh-ed25519 " prefix in
    # authorized_keys, so any other key type is rejected here).
    local value=$1
    if ! is_base64_oneline "$value"; then
        log_err " pb_clientkeypub is not a one-line base64 string (no"
        echo "          whitespace is allowed on the kernel command line)." >&2
        return 1
    fi
    # The value is the base64 text of the key blob (field 2 of an
    # authorized_keys line); re-adding the "ssh-ed25519 " prefix gives a
    # valid public key line that ssh-keygen can check.
    local pubfile="$workdir/client.pub"
    printf 'ssh-ed25519 %s\n' "$value" > "$pubfile"
    # ssh-keygen -l output: "256 SHA256:xxx [comment] (TYPE)" - field 2 is
    # the fingerprint, the last field the type (in parens).
    local desc fp type
    if ! desc=$(ssh-keygen -lf "$pubfile" 2>/dev/null); then
        log_err " pb_clientkeypub does not form a valid public key line (corrupt,"
        echo "          or a different key type - the initramfs hardcodes the"
        echo "          ssh-ed25519 type)." >&2
        return 1
    fi
    fp=$(awk '{ print $2 }' <<< "$desc")
    type=$(awk '{ print $NF }' <<< "$desc")
    if [[ "$type" != "(ED25519)" ]]; then
        log_err " pb_clientkeypub decodes to a ${type#(} public key, but"
        echo "          the initramfs hardcodes the ssh-ed25519 type; use an"
        echo "          ed25519 client key." >&2
        return 1
    fi
    log_ok " pb_clientkeypub: valid ed25519 client public key (${fp} ${type})."
    return 0
}

# Globals filled by check_hostkeypriv on success (used by "gen").
HOSTKEY_PUB_B64=""
HOSTKEY_FP=""

check_hostkeypriv() {
    # $1 = a pb_hostkeypriv value. Returns 0 if it decodes to a valid
    # OpenSSH-format private key (any type dropbear supports; ed25519
    # recommended). If dropbearconvert is installed, it is run as well -
    # that is EXACTLY what /init does at boot.
    local value=$1
    if ! is_base64_oneline "$value"; then
        log_err " pb_hostkeypriv is not a one-line base64 string (no"
        echo "          whitespace is allowed on the kernel command line)." >&2
        return 1
    fi
    local keyfile="$workdir/hostkey"
    if ! printf '%s' "$value" | base64 -d > "$keyfile" 2>/dev/null; then
        log_err " pb_hostkeypriv does not base64-decode." >&2
        return 1
    fi
    chmod 600 "$keyfile"
    local first last
    first=$(head -1 "$keyfile")
    last=$(tail -1 "$keyfile")
    if [[ "$first" != "-----BEGIN OPENSSH PRIVATE KEY-----" || \
          "$last" != "-----END OPENSSH PRIVATE KEY-----" ]]; then
        log_err " pb_hostkeypriv does not decode to an OpenSSH-format"
        echo "          private key file (bad header/footer, or truncated)." >&2
        return 1
    fi
    local pub
    # -P '' : no interactive passphrase prompt (an encrypted key fails fast)
    if ! pub=$(ssh-keygen -y -P '' -f "$keyfile" 2>/dev/null); then
        log_err " ssh-keygen cannot parse the decoded key (corrupt, or"
        echo "          passphrase-protected - the initramfs cannot use that)." >&2
        return 1
    fi
    if [[ $have_dropbearconvert -eq 1 ]]; then
        if ! dropbearconvert openssh dropbear "$keyfile" \
               "$workdir/hostkey_dropbear" >/dev/null 2>&1; then
            log_err " dropbearconvert (what /init runs at boot) REJECTS this"
            echo "          key; the boot would fall back to a generated key." >&2
            return 1
        fi
        rm -f "$workdir/hostkey_dropbear"
        log_info " validated with dropbearconvert (the exact boot-time check)."
    else
        log_info " (dropbearconvert not installed here; the boot-time"
        echo "              conversion check was skipped)" >&2
    fi
    HOSTKEY_PUB_B64=$(awk '{ print $2 }' <<< "$pub")
    local desc fp type
    desc=$(ssh-keygen -lf <(printf '%s\n' "$pub") 2>/dev/null)
    fp=$(awk '{ print $2 }' <<< "$desc")
    type=$(awk '{ print $NF }' <<< "$desc")
    if [[ "$type" != "(ED25519)" ]]; then
        log_warn " the host key is ${type#(}, not ED25519; it will work"
        echo "          (dropbear supports it) but ed25519 is the recommended type." >&2
    fi
    HOSTKEY_FP="${fp} ${type}"
    log_ok " pb_hostkeypriv: valid OpenSSH private key (${HOSTKEY_FP})."
    return 0
}

# --- Commands ------------------------------------------------------------------

do_gen() {
    local client_pub="" host_priv="" id=""
    while [[ $# -gt 0 ]]; do
        case $1 in
            --client-pub)  client_pub=${2:?}; shift 2 ;;
            --host-priv)   host_priv=${2:?};  shift 2 ;;
            --id)          id=${2:?};         shift 2 ;;
            *) log_err " Unknown option '$1' for gen (see the header)."; return 1 ;;
        esac
    done
    if [[ -z "$client_pub" ]]; then
        log_err " gen requires --client-pub FILE (the client .pub file)."
        return 1
    fi
    if [[ ! -f "$client_pub" ]]; then
        log_err " Client public key file not found: $client_pub"
        return 1
    fi

    local cl hk=""
    cl=$(extract_clientkeypub "$client_pub")
    check_clientkeypub "$cl"

    if [[ -n "$host_priv" ]]; then
        if [[ ! -f "$host_priv" ]]; then
            log_err " Host key file not found: $host_priv"
            return 1
        fi
        hk=$(base64 -w0 "$host_priv")
        check_hostkeypriv "$hk"
    fi

    # The RESULT (what the user copies): stdout, plain.
    echo "# --- kernel command line (append to the extlinux.conf entry) ---"
    echo "pb_clientkeypub=${cl}"
    if [[ -n "$hk" ]]; then
        echo "pb_hostkeypriv=${hk}"
    fi
    echo
    if [[ -n "$hk" ]]; then
        echo "# --- client side ---"
        if [[ -n "$id" ]]; then
            echo "# known_hosts line (pin the machine's IP or its DHCP hostname):"
            echo "${id} ssh-ed25519 ${HOSTKEY_PUB_B64}"
        else
            echo "# (no --id given; the known_hosts line is:"
            echo "#   <ip-or-hostname> ssh-ed25519 ${HOSTKEY_PUB_B64})"
        fi
        echo "# sticker fingerprint:"
        echo "  ${HOSTKEY_FP}   (pb host key, ${id:-<this machine>})"
    else
        echo "# --- client side ---"
        echo "# (no host key given: dropbear will generate one at boot, so the"
        echo "#  known_hosts line/fingerprint can only be determined on the"
        echo "#  first connect - verify the presented fingerprint then)"
    fi
}

do_check() {
    local ck="" hk=""
    while [[ $# -gt 0 ]]; do
        case $1 in
            --clientkeypub) ck=${2:?}; shift 2 ;;
            --hostkeypriv)  hk=${2:?};  shift 2 ;;
            *) log_err " Unknown option '$1' for check (see the header)."; return 1 ;;
        esac
    done
    if [[ -z "$ck" && -z "$hk" ]]; then
        log_err " check needs --clientkeypub VALUE and/or --hostkeypriv VALUE."
        return 1
    fi
    local failed=0
    if [[ -n "$ck" ]]; then
        check_clientkeypub "$ck" || failed=1
    fi
    if [[ -n "$hk" ]]; then
        check_hostkeypriv "$hk" || failed=1
    fi
    if [[ $failed -eq 0 ]]; then
        log_ok " All checks passed."
    else
        log_err " One or more checks FAILED (see above)."
        return 1
    fi
}

do_hostkey() {
    local prefix="pbhostkey"
    while [[ $# -gt 0 ]]; do
        case $1 in
            --out) prefix=${2:?}; shift 2 ;;
            *) log_err " Unknown option '$1' for hostkey (see the header)."; return 1 ;;
        esac
    done
    if [[ -e "$prefix" || -e "${prefix}.pub" ]]; then
        log_err " Refusing to overwrite an existing key pair: ${prefix}{,.pub}"
        return 1
    fi
    log_info " Generating a new ed25519 host key pair (OpenSSH format) ..."
    ssh-keygen -t ed25519 -N '' -C "pb-host-$(hostname)" -f "$prefix" >/dev/null
    chmod 600 "$prefix"
    log_ok " Done: $prefix (private) + ${prefix}.pub (public)."
    echo
    log_info " Next: ./petitboot_key_mgmt.bash gen --client-pub <id_pb.pub>"
    echo "             --host-priv ${prefix} --id <ip-or-hostname>" >&2
}

# --- Main -----------------------------------------------------------------------

if [[ $# -lt 1 ]]; then
    usage
    exit 1
fi
cmd=$1
shift
case $cmd in
    gen)     do_gen "$@" || exit 1 ;;
    check)   do_check "$@" || exit 1 ;;
    hostkey) do_hostkey "$@" || exit 1 ;;
    *)
        log_err " Unknown command '$cmd' (expected gen, check or hostkey)."
        usage
        exit 1
        ;;
esac
exit 0
