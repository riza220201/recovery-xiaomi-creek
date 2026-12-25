#!/bin/bash
# build.sh [<OrangeFox tree>] -- build this recovery in a synced fox_12.1 tree (default: ~/fox_12.1).
# This repository must be at <tree>/device/xiaomi/creek. Safe to run again.
set -eo pipefail
TREE=$(realpath "${1:-$HOME/fox_12.1}")
cd "$TREE"
die() { echo "!! $*" >&2; exit 1; }
[ -f device/xiaomi/creek/twrp_creek.mk ] || die "no device/xiaomi/creek in $TREE"
[ ! -e device/xiaomi/topaz ] || die "move device/xiaomi/topaz out of the tree: its vendorsetup.sh would claim this build"

# ALLOW_MISSING_DEPENDENCIES drops missing modules without a word, so check for the erofs tools here
grep -q '"mkfs.erofs.recovery"' external/erofs-utils/Android.bp ||
  die "external/erofs-utils has no recovery targets: replace it with AOSP's 1.8.3 or newer"

# 1. envsetup.sh saves the FOX_* settings in /tmp/<device>. On a shared server that folder can belong to someone
#    else, and if the packaging script does not find the file it goes on without any of them.
sed -i 's#/tmp/\$DEVICE#$HOME/fox_env/$DEVICE#g' build/make/envsetup.sh
sed -i --follow-symlinks 's#^FOXENV=/tmp/#FOXENV=$HOME/fox_env/#' vendor/recovery/OrangeFox_vendor.sh
grep -q 'HOME/fox_env/$DEVICE/fox_env.sh' build/make/envsetup.sh || die "envsetup.sh changed upstream: check fox_env.sh"
grep -q '^FOXENV=$HOME/fox_env/' vendor/recovery/OrangeFox_vendor.sh || die "OrangeFox_vendor.sh changed upstream: check FOXENV"
# 2. The theme is copied to $OUT, which can be relative to another folder, and the files get mode 0, which the
#    next build step cannot read.
GO=bootable/recovery/gui/libguitwrp_defaults.go
sed -i -e 's#outDir := ctx.Config().Getenv("OUT")#outDir := getBuildAbsDir(ctx) + "out/target/product/" + ctx.Config().DeviceName()#' \
  -e 's#\[\]byte(newFile), 0)#[]byte(newFile), 0644)#' "$GO"
[ "$(grep -c 'getBuildAbsDir(ctx) + "out/target/product/"' "$GO")" = 2 ] || die "$GO changed upstream"

export ALLOW_MISSING_DEPENDENCIES=true FOX_BUILD_DEVICE=creek LC_ALL=C
unset OUT OUT_DIR
set +e   # envsetup.sh and lunch are not written for set -e
source build/envsetup.sh
lunch twrp_creek-eng
[ "$TARGET_PRODUCT" = twrp_creek ] || die "lunch chose '$TARGET_PRODUCT'"
grep -q 'TARGET_DEVICE_ALT="creek"' "$HOME/fox_env/creek/fox_env.sh" || die "the FOX_* settings were not saved"
mka adbd recoveryimage || die "the build failed"

O=out/target/product/creek
for f in system/bin/{mkfs,fsck,dump}.erofs system/bin/{lptools,dmctl,bootctl} twres/ui.xml system/etc/flashlight/max_brightness; do
  [ -s "$O/recovery/root/$f" ] || die "missing from the recovery: $f"
done
ls -l "$O"/OrangeFox-*
