#!/system/bin/sh
# Sync OS release version from installed ROM so Samsung SKeyMint TA
# does not reject key blobs with key_os_version > vl->os_version.

SYSMNT=/tmp/sys_prop_mnt
REL=""

mkdir -p "$SYSMNT"
if [ -e /dev/block/mapper/system ]; then
    mount -t erofs -o ro /dev/block/mapper/system "$SYSMNT" 2>/dev/null || \
    mount -t ext4 -o ro /dev/block/mapper/system "$SYSMNT" 2>/dev/null
    if [ -f "$SYSMNT/system/build.prop" ]; then
        REL=$(grep -m1 '^ro\.build\.version\.release=' "$SYSMNT/system/build.prop" | cut -d= -f2 | tr -d '\r\n')
    fi
    umount "$SYSMNT" 2>/dev/null
fi
rmdir "$SYSMNT" 2>/dev/null

if [ -n "$REL" ]; then
    resetprop ro.build.version.release "$REL"
    resetprop ro.build.version.release_or_codename "$REL"
fi
