#!/bin/sh
# Runs in the Alpine VM (scripts/build pipes it there): builds the packages in /tmp/devices-apk/devices/
# with abuild, in an Alpine userland made with bubblewrap in a user namespace, for aarch64 and
# x86_64 (a package lists the architectures it is for), and signs them and the index with the key
# in /tmp/devices-apk/. A package found in /tmp/devices-apk/cache/<arch> at the same version is
# reused. The repository lands in /tmp/devices-apk/repo/devices/<arch>/.
set -eu
alpine=${ALPINE:-3.24}
root=$HOME/alpine-$alpine
work=/tmp/devices-apk
command -v bwrap >/dev/null || doas apk add -q bubblewrap
bw() {
  bwrap --unshare-user --uid 0 --gid 0 --bind "$root" / --dev /dev --proc /proc --tmpfs /tmp \
      --ro-bind /etc/resolv.conf /etc/resolv.conf --bind "$work" /work --setenv HOME /root \
      --setenv PATH /usr/sbin:/usr/bin:/sbin:/bin "$@"
}
if [ ! -x "$root/sbin/apk" ]; then
  base=https://dl-cdn.alpinelinux.org/alpine/v$alpine/releases/aarch64
  file=$(curl -fsSL "$base/latest-releases.yaml" | sed -n 's/^ *file: \(alpine-minirootfs-[^ ]*-aarch64.tar.gz\)$/\1/p' | head -1)
  [ -n "$file" ] || { echo "no minirootfs for Alpine $alpine" >&2; exit 1; }
  rm -rf "$root" && mkdir -p "$root"
  curl -fsSL "$base/$file" | tar -xz -C "$root"
fi
[ -x "$root/usr/bin/abuild" ] || bw /bin/sh -c 'apk add -q abuild'
# Sources fetched before (the kernel's tarball, 200 MB) are kept in the VM and used first.
mkdir -p "$HOME/devices-src" "$work/src"
cp -n "$HOME"/devices-src/* "$work/src/" 2>/dev/null || true
bw /bin/sh -euc '
  key=$(ls /work/*.rsa)
  cp "$key.pub" /etc/apk/keys/
  export PACKAGER="carlOS <packages@trycarlos.dev>" PACKAGER_PRIVKEY="$key" REPODEST=/work/repo SRCDEST=/work/src
  for target in aarch64 x86_64; do
    for pkg in $(ls /work/devices); do
      cd /work/devices/$pkg
      case " $(set +u; CARCH=$target; . ./APKBUILD; echo $arch) " in *" all "*|*" noarch "*|*" $target "*) ;; *) continue ;; esac
      # The package and its subpackages (tqftpserv-openrc, ...) at this version.
      apks=$(set +u; CARCH=$target; . ./APKBUILD; for name in $pkgname $subpackages; do echo "${name%%:*}-$pkgver-r$pkgrel.apk"; done)
      mkdir -p /work/repo/devices/$target
      cached=1
      for apk in $apks; do [ -f "/work/cache/$target/$apk" ] || cached=0; done
      if [ "$cached" = 1 ]; then
        for apk in $apks; do cp "/work/cache/$target/$apk" /work/repo/devices/$target/; done
        echo "$pkg: reused from the last build ($(echo $apks | wc -w) packages)"
        continue
      fi
      makedeps=$(set +u; CARCH=$target; . ./APKBUILD; echo $makedepends)
      [ -z "$makedeps" ] || apk add -q build-base $makedeps
      CARCH=$target abuild -F checksum
      CARCH=$target abuild -F -d
    done
    # The index covers every package, the reused ones too, and is signed with the same key.
    cd /work/repo/devices/$target 2>/dev/null || continue
    ls *.apk >/dev/null 2>&1 || continue
    rm -f APKINDEX.tar.gz
    apk index --quiet --output APKINDEX.tar.gz.unsigned --description devices --rewrite-arch $target *.apk
    abuild-sign -q -k "$key" APKINDEX.tar.gz.unsigned
    mv APKINDEX.tar.gz.unsigned APKINDEX.tar.gz
    ls -l /work/repo/devices/$target
  done
'
for file in "$work"/src/*; do cp "$file" "$HOME/devices-src/" 2>/dev/null || true; done
