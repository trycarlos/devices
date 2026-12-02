# Contributor: carlOS <packages@trycarlos.dev>
# Maintainer: carlOS <packages@trycarlos.dev>
#
# carlOS on the Xiaomi Redmi Note 9 Pro Max (excalibur), on postmarketOS's xiaomi-miatoll port: its
# device tree with the USB-C port dual-role, so USB-C chargers charge it (the family's tree makes
# the port a source only). The tree is made on the phone from the kernel's own, so a kernel update
# keeps it current (xiaomi-excalibur-dtb; phones/xiaomi-excalibur/charging has the background).
pkgname=carlos-xiaomi-excalibur
pkgver=0.1.0
pkgrel=0
pkgdesc="carlOS on the Xiaomi Redmi Note 9 Pro Max: charging from USB-C chargers (experimental)"
url="https://trycarlos.dev"
arch="noarch"
license="MIT"
depends="dtc device-xiaomi-miatoll"
install="$pkgname.post-install $pkgname.post-deinstall"
triggers="$pkgname.trigger=/boot/dtbs/qcom"
source="usb-c.dtso xiaomi-excalibur-dtb carlos-xiaomi-excalibur-dtb.service"
options="!check"

package() {
	install -Dm644 "$srcdir"/usb-c.dtso "$pkgdir"/usr/share/carlos/xiaomi-excalibur/usb-c.dtso
	install -Dm755 "$srcdir"/xiaomi-excalibur-dtb "$pkgdir"/usr/lib/carlos/xiaomi-excalibur-dtb
	install -Dm644 "$srcdir"/carlos-xiaomi-excalibur-dtb.service \
		"$pkgdir"/usr/lib/systemd/system/carlos-xiaomi-excalibur-dtb.service
	mkdir -p "$pkgdir"/usr/lib/systemd/system/multi-user.target.wants
	ln -s ../carlos-xiaomi-excalibur-dtb.service \
		"$pkgdir"/usr/lib/systemd/system/multi-user.target.wants/carlos-xiaomi-excalibur-dtb.service
}
