#!/bin/sh
# Pack the files into gl-be3600-screen-status.tar.gz, which LuCI's "Restore backup" installs.
# Usage: screen-status/make-archive.sh [OUT]  default: the current directory
set -eu

out=$(cd "${1:-.}" && pwd)/gl-be3600-screen-status.tar.gz
cd "$(dirname "$0")/files"

# Files only, no folders, so the router's own folders keep their permissions. The order,
# dates, owner and permissions are fixed, so every build gives the same archive.
find . ! -type d | sed 's,^\./,,' | LC_ALL=C sort |
	tar --format=gnu --owner=0 --group=0 --numeric-owner --mode=u=rwX,go=rX \
		--mtime='2026-12-28 00:00:00 UTC' -T - -cf - | gzip -n -9 > "$out"
