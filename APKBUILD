# Contributor: carlOS <packages@trycarlos.dev>
# Maintainer: carlOS <packages@trycarlos.dev>
#
# carlOS on the Xiaomi Redmi Note 9 Pro Max (excalibur), on postmarketOS's xiaomi-miatoll port: its
# device tree named in the boot entry (xiaomi-excalibur-dtb), the one carlOS's kernel ships with the
# cameras and the USB-C port dual-role (so USB-C chargers charge it), or on a Tianma panel the
# kernel's own tree with the USB-C change made on the phone; a first boot restarts once into it.
# And the cameras probed again when they miss their first try (camera-reprobe).
# phones/xiaomi-excalibur/camera and charging have the background.
pkgname=carlos-xiaomi-excalibur
pkgver=0.1.4
pkgrel=0
pkgdesc="carlOS on the Xiaomi Redmi Note 9 Pro Max: its device tree (cameras, USB-C charging) and the cameras' probe (experimental)"
url="https://trycarlos.dev"
arch="noarch"
license="MIT"
depends="dtc device-xiaomi-miatoll openrc"
install="$pkgname.post-install $pkgname.post-upgrade $pkgname.post-deinstall"
triggers="$pkgname.trigger=/boot/dtbs/qcom"
source="usb-c.dtso xiaomi-excalibur-dtb carlos-xiaomi-excalibur-dtb.initd camera-reprobe carlos-camera-reprobe.initd carlos-q6afe.conf"
options="!check"

package() {
	install -Dm644 "$srcdir"/usb-c.dtso "$pkgdir"/usr/share/carlos/xiaomi-excalibur/usb-c.dtso
	install -Dm755 "$srcdir"/xiaomi-excalibur-dtb "$pkgdir"/usr/lib/carlos/xiaomi-excalibur-dtb
	install -Dm755 "$srcdir"/carlos-xiaomi-excalibur-dtb.initd "$pkgdir"/etc/init.d/carlos-xiaomi-excalibur-dtb
	install -Dm755 "$srcdir"/camera-reprobe "$pkgdir"/usr/lib/carlos/camera-reprobe
	install -Dm755 "$srcdir"/carlos-camera-reprobe.initd "$pkgdir"/etc/init.d/carlos-camera-reprobe
	install -Dm644 "$srcdir"/carlos-q6afe.conf "$pkgdir"/etc/modprobe.d/carlos-q6afe.conf
}
