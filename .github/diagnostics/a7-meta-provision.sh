#!/system/bin/sh
set -eu
umask 077

state=/data/adb/.a7-meta-provisioned-v1
archive=/proc/ksu_a7_meta_zip

[ -d /data/adb ] && [ -x /data/adb/ksud ] || exit 0
[ ! -e "$state" ] && [ ! -L "$state" ] || exit 0
[ "$(getprop persist.sys.safemode)" != 1 ] || exit 0
[ "$(getprop ro.sys.safemode)" != 1 ] || exit 0

if [ -e /data/adb/metamodule ] || [ -L /data/adb/metamodule ] ||
   [ -d /data/adb/modules/meta-overlayfs ] ||
   [ -d /data/adb/modules_update/meta-overlayfs ]; then
    mkdir "$state"
    log -t a7-meta-provision "Existing metamodule preserved"
    exit 0
fi

work=$(mktemp -d /data/adb/a7-meta.XXXXXX)
trap 'rm -f "$work/meta-overlayfs.zip"; rmdir "$work"' EXIT
cat "$archive" > "$work/meta-overlayfs.zip"
printf '%s  %s\n' 3e3a274f8991ce542241032c74b77534b18fb310be4457884af9c011f85c4148 "$work/meta-overlayfs.zip" | sha256sum -c -
if /data/adb/ksud module install "$work/meta-overlayfs.zip"; then
    mkdir "$state"
    log -t a7-meta-provision "Metamodule staged; it will apply on next boot"
else
    log -t a7-meta-provision "Metamodule install failed"
    exit 1
fi
