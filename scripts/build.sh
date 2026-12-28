#!/bin/sh
# Build the image and collect it in OUT.
# Usage: scripts/build.sh [DIR] [OUT]  defaults: ./openwrt and ./out
# JOBS sets the number of parallel jobs. It defaults to the number of CPUs.
set -eu

# File permissions end up in the image, so don't take them from the user's setting
umask 022

repo=$(cd "$(dirname "$0")/.." && pwd)
dir=${1:-$repo/openwrt}
out=${2:-$repo/out}
jobs=${JOBS:-$(nproc)}

if [ "$(id -u)" = 0 ]; then
	echo "OpenWrt does not build as root. Use a normal user." >&2
	exit 1
fi
[ -d "$dir" ] || "$repo/scripts/prepare.sh" "$dir"
mkdir -p "$out"
out=$(cd "$out" && pwd)

cd "$dir"
# Some servers refuse requests that come too quickly, so try a second time
make -j"$jobs" download || { sleep 90; make -j1 download; }
if ! make -j"$jobs"; then
	echo "The build failed. Repeating the failing step with its output:" >&2
	make -j1 V=s
fi

cd bin/targets/qualcommbe/ipq53xx
cp ./*-squashfs-factory.bin ./*-squashfs-sysupgrade.bin ./*.manifest \
	config.buildinfo feeds.buildinfo version.buildinfo "$out/"
cd "$dir/dl"
cp ath12k-firmware-*-LICENSE.qca_firmware "$out/LICENSE.qca_firmware"
tar -xOf ath12k-firmware-*-IPQ5332.tar --wildcards '*/Notice.txt' > "$out/NOTICE.qca_firmware.txt"
"$repo/screen-status/make-archive.sh" "$out"
cd "$out"
sha256sum ./*.bin ./*.manifest ./*.buildinfo ./*qca_firmware* ./*.tar.gz | sed 's, \./, ,' > sha256sums
cat sha256sums
