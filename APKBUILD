# Contributor: Nikroks <nikroks@mainlining.org>
# Maintainer: carlOS <packages@trycarlos.dev>
#
# postmarketOS's kernel for SM7125 phones (device/testing/linux-postmarketos-qcom-sm7125, the same
# source and config) with what the Redmi Note 9 Pro Max's cameras need, as
# phones/xiaomi-excalibur/camera explains: the CSIPHY fix in qcom-camss, a retry in the macro's
# s5k5e9 probe, the ultrawide's GC8034 driver (ported from Rockchip's), and the phone's own device
# tree (sm7125-xiaomi-excalibur.dts: the cameras and the USB-C port dual-role), and a call or a text
# waking the phone from suspend (qrtr-wake.patch: messages from the modem's voice and SMS services
# wake the system; the modem's link interrupt is never a wake source, and its other indications,
# every few seconds, would keep the phone awake), and a call's sound (q6voice.patch: the q6voice
# drivers for the DSP's voice services, from msm8916-, msm8953- and sdm670-mainline's series for
# 6.14, with the codec-DMA ports this phone's microphone and earpiece use; the device tree adds
# the MVM, CVS and CVP services and the VoiceMMode1 link, the card's PCM 6; q6voice-reroute.patch: a
# call under way follows the route the mixer sets, the earpiece or the loudspeaker). Its higher release
# replaces postmarketOS's r0 from carlOS's repository; when postmarketOS moves to a newer kernel,
# this follows it with the same changes.
_flavor="postmarketos-qcom-sm7125"
pkgname=linux-$_flavor
pkgver=6.14.7
pkgrel=13
pkgdesc="Mainline Kernel fork for SM7125 devices, with carlOS's camera support for the Redmi Note 9 Pro Max"
arch="aarch64"
_carch="arm64"
url="https://github.com/sm7125-mainline/linux"
license="GPL-2.0-only"
options="!strip !check !tracedeps"
makedepends="
	bash
	bc
	bison
	findutils
	flex
	gmp-dev
	linux-headers
	mpc1-dev
	mpfr-dev
	openssl-dev
	perl
	python3
	"

_tag="sm7125-$pkgver"

source="
	linux-$_tag.tar.gz::$url/archive/$_tag/linux-$_tag.tar.gz
	config-$_flavor.$arch
	camss-csiphy-fix.patch
	s5k5e9-probe-retry.patch
	qrtr-wake.patch
	q6voice.patch
	q6voice-reroute.patch
	gc8034.c
	gc8034-tables.inc
	sm7125-xiaomi-excalibur.dts
"
builddir="$srcdir/linux-$_tag"

prepare() {
	default_prepare
	cp "$srcdir/config-$_flavor.$arch" .config
	# The GC8034 driver, built as a module beside the other camera sensors.
	cp "$srcdir"/gc8034.c "$srcdir"/gc8034-tables.inc drivers/media/i2c/
	echo 'obj-m += gc8034.o' >> drivers/media/i2c/Makefile
	# The phone's own device tree, built with the family's.
	cp "$srcdir"/sm7125-xiaomi-excalibur.dts arch/arm64/boot/dts/qcom/
	echo 'dtb-$(CONFIG_ARCH_QCOM) += sm7125-xiaomi-excalibur.dtb' >> arch/arm64/boot/dts/qcom/Makefile
}

build() {
	unset LDFLAGS
	make ARCH="$_carch" CC="${CC:-gcc}" \
		KBUILD_BUILD_VERSION="$((pkgrel + 1 ))-$_flavor"
}

package() {
	# What postmarketOS's installkernel does for `make zinstall`, without needing it to build: the
	# image (an EFI zboot one, vmlinuz.efi, with this config) as /boot/vmlinuz.
	image=arch/arm64/boot/vmlinuz.efi
	[ -f "$image" ] || image=arch/arm64/boot/Image.gz
	install -Dm644 "$image" "$pkgdir"/boot/vmlinuz
	install -Dm644 System.map "$pkgdir"/boot/System.map
	install -Dm644 .config "$pkgdir"/boot/config
	make modules_install dtbs_install \
		ARCH="$_carch" \
		INSTALL_MOD_PATH="$pkgdir" \
		INSTALL_MOD_STRIP=1 \
		INSTALL_DTBS_PATH="$pkgdir"/boot/dtbs
	rm -f "$pkgdir"/lib/modules/*/build "$pkgdir"/lib/modules/*/source

	install -D "$builddir"/include/config/kernel.release \
		"$pkgdir"/usr/share/kernel/$_flavor/kernel.release
}

sha512sums="
11c619335ee39c73f7a67d890f3fa1e4b80836e0223bb406f82dec1c81e154384b6093af48ce280e51d4927b14cf0f8f2736cb49ea56fd751981ac6b3c693d37  linux-sm7125-6.14.7.tar.gz
efde0578e85dff8f09704c9dde7c35b8482c4429ade475eb0774a10062d7424de61920b42143daea76c8df732d8830bde168d98c9cf9652ec70dfb0bb63ec932  config-postmarketos-qcom-sm7125.aarch64
"
