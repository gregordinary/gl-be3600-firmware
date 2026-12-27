#!/bin/sh
# Move source.conf and feeds.conf to the latest OpenWrt.
# Usage: scripts/update.sh
set -eu

cd "$(dirname "$0")/.."
. ./source.conf

latest() {
	commit=$(git ls-remote "$1" HEAD < /dev/null | cut -f1)
	if [ "${#commit}" -ne 40 ]; then
		echo "Could not get the latest commit of $1" >&2
		exit 1
	fi
	echo "$commit"
}

# Get every commit first, so that a failure leaves both files as they were
openwrt=$(latest "$OPENWRT_URL")
feeds=$(while read -r type name source; do
	commit=$(latest "${source%^*}") || exit 1
	echo "$type $name ${source%^*}^$commit"
done < feeds.conf)

sed -i "s/^OPENWRT_COMMIT=.*/OPENWRT_COMMIT=$openwrt/" source.conf
echo "$feeds" > feeds.conf
cat source.conf feeds.conf
