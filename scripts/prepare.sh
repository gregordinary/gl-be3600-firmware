#!/bin/sh
# Get the pinned OpenWrt source, apply the patches, and configure the build.
# Usage: scripts/prepare.sh [DIR]      DIR defaults to ./openwrt
set -eu

# File permissions end up in the image, so don't take them from the user's setting
umask 022

repo=$(cd "$(dirname "$0")/.." && pwd)
dir=${1:-$repo/openwrt}
. "$repo/source.conf"

if [ -e "$dir" ]; then
	echo "$dir exists already. Remove it, or name another directory." >&2
	exit 1
fi

git clone --filter=blob:none --no-checkout "$OPENWRT_URL" "$dir"
cd "$dir"
git checkout -q -b gl-be3600 "$OPENWRT_COMMIT"

# A fixed committer and a fixed date give everyone the same commits. The date of
# the OpenWrt version becomes the build date inside the image.
GIT_COMMITTER_NAME=builder GIT_COMMITTER_EMAIL=builder@buildhost TZ=UTC \
	GIT_COMMITTER_DATE="$(git log -1 --format=%cI)" \
	git -c commit.gpgsign=false -c core.autocrlf=false \
	am --quiet --whitespace=nowarn "$repo"/patches/*.patch

cp "$repo/feeds.conf" feeds.conf
./scripts/feeds update -a

# LuCI puts the name of its branch in the image. It finds that name only while the
# pinned commit is the newest one, so name the branch here to get the same image later.
git -C feeds/luci update-ref refs/remotes/origin/master HEAD

./scripts/feeds install -a

cp "$repo/gl-be3600.config" .config
make defconfig

# Catch options that OpenWrt renamed or dropped
missing=$(grep -E '^CONFIG_' "$repo/gl-be3600.config" | grep -vxFf .config || true)
if [ -n "$missing" ]; then
	echo "These options did not survive 'make defconfig':" >&2
	echo "$missing" >&2
	exit 1
fi
