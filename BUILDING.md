# Build the image yourself

The build needs a 64-bit Linux computer, about 20 GB of free disk space, and an internet connection.
Everything runs as a normal user.

## Install the tools

On Debian or Ubuntu:

```sh
sudo apt install build-essential clang flex bison g++ gawk gettext git \
    libncurses-dev libssl-dev python3-setuptools rsync swig unzip \
    zlib1g-dev file wget curl zstd
```

OpenWrt lists the packages for
[other distributions](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem).

## Build

```sh
git clone https://github.com/gregordinary/gl-be3600-firmware.git
cd gl-be3600-firmware
scripts/build.sh
```

The images and their checksums are in `out/` afterwards. To build a release, check out its tag first.

Two scripts do the work, and both are short enough to read first:

- [`scripts/prepare.sh`](scripts/prepare.sh) clones OpenWrt at the version in `source.conf`, applies
  `patches/`, gets the package feeds listed in `feeds.conf`, and loads `gl-be3600.config`.
- [`scripts/build.sh`](scripts/build.sh) runs the first script if needed, downloads the sources,
  builds, and collects the results.

The workflow in [`.github/workflows/build.yml`](.github/workflows/build.yml) runs the same two
scripts on a GitHub runner.

## Compare with a release

Check out the release's tag, build, and compare the checksums:

```sh
cd out
sha256sum -c /path/to/the/release/sha256sums
```

The checksums are expected to match. Two builds on one computer, in different folders and with
different numbers of parallel jobs, gave identical files. A match between two different computers
hasn't been tested yet, so please [open an issue](https://github.com/gregordinary/gl-be3600-firmware/issues)
if yours differs.

## Add packages

Prepare the source, choose the packages, and build:

```sh
scripts/prepare.sh
cd openwrt
make menuconfig
cd ..
scripts/build.sh
```

For WireGuard, select `luci-proto-wireguard` under **LuCI > Protocols**. It brings the kernel module
with it.

## Move to a newer OpenWrt

1. Put the new commit into `source.conf`, and the matching feed commits into `feeds.conf`.
2. Remove the `openwrt` directory and run `scripts/prepare.sh`.
3. If a patch no longer applies, `git am` stops at it. Fix the conflict in the `openwrt` directory
   and run `git am --continue`.
4. Export the series again, and replace the files in `patches/`:

   ```sh
   git format-patch --zero-commit --no-signature --no-stat -N --full-index \
       -o ../patches THE_NEW_COMMIT..HEAD
   ```
