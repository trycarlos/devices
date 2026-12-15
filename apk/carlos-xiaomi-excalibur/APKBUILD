# Contributor: carlOS <packages@trycarlos.dev>
# Maintainer: carlOS <packages@trycarlos.dev>
#
# carlOS on the Xiaomi Redmi Note 9 Pro Max (excalibur), on postmarketOS's xiaomi-miatoll port: its
# device tree named in the boot entry (xiaomi-excalibur-dtb), the one carlOS's kernel ships with the
# cameras and the USB-C port dual-role (so USB-C chargers charge it), or on a Tianma panel the
# kernel's own tree with the USB-C change made on the phone; a first boot restarts once into it.
# And the cameras probed again when they miss their first try (camera-reprobe); the ADSP's audio
# service loaded late enough to find its clocks (carlos-q6afe.conf); the sound card opened in 16-bit,
# as 24-bit plays silence (50-carlos-xiaomi-excalibur.conf, a WirePlumber rule), and the bottom
# microphone switched on as the card appears (91-carlos-xiaomi-excalibur-mic.rules). And Bluetooth
# set up once Wi-Fi is up (carlos-bluetooth): set up at its first chance, it failed on about one boot
# in three. And the modem's data path kept from its runtime suspend, which could hang and take mobile
# data and every network change with it (92-carlos-xiaomi-excalibur-ipa.rules).
# And a call's sound: q6voiced opening the q6voice stream (the card's PCM 6, VoiceMMode1, from
# carlOS's kernel) while a call is under way; the backend sets the mixer's routes.
# phones/xiaomi-excalibur/camera and charging have the background.
pkgname=carlos-xiaomi-excalibur
pkgver=0.1.6
pkgrel=4
pkgdesc="carlOS on the Xiaomi Redmi Note 9 Pro Max: its device tree, cameras and sound (experimental)"
url="https://trycarlos.dev"
arch="noarch"
license="AGPL-3.0-or-later"
depends="alsa-utils dtc device-xiaomi-miatoll openrc q6voiced q6voiced-openrc wireplumber"
install="$pkgname.post-install $pkgname.post-upgrade $pkgname.post-deinstall"
triggers="$pkgname.trigger=/boot/dtbs/qcom"
source="usb-c.dtso xiaomi-excalibur-dtb carlos-xiaomi-excalibur-dtb.initd camera-reprobe carlos-camera-reprobe.initd carlos-q6afe.conf
	50-carlos-xiaomi-excalibur.conf 91-carlos-xiaomi-excalibur-mic.rules 92-carlos-xiaomi-excalibur-ipa.rules
	carlos-hci-uart.conf bluetooth-after-wifi carlos-bluetooth.initd xiaomi,excalibur.json q6voiced.conf"
options="!check"

package() {
	install -Dm644 "$srcdir"/usb-c.dtso "$pkgdir"/usr/share/carlos/xiaomi-excalibur/usb-c.dtso
	install -Dm755 "$srcdir"/xiaomi-excalibur-dtb "$pkgdir"/usr/lib/carlos/xiaomi-excalibur-dtb
	install -Dm755 "$srcdir"/carlos-xiaomi-excalibur-dtb.initd "$pkgdir"/etc/init.d/carlos-xiaomi-excalibur-dtb
	install -Dm755 "$srcdir"/camera-reprobe "$pkgdir"/usr/lib/carlos/camera-reprobe
	install -Dm755 "$srcdir"/carlos-camera-reprobe.initd "$pkgdir"/etc/init.d/carlos-camera-reprobe
	install -Dm644 "$srcdir"/carlos-q6afe.conf "$pkgdir"/etc/modprobe.d/carlos-q6afe.conf
	install -Dm644 "$srcdir"/50-carlos-xiaomi-excalibur.conf \
		"$pkgdir"/usr/share/wireplumber/wireplumber.conf.d/50-carlos-xiaomi-excalibur.conf
	install -Dm644 "$srcdir"/91-carlos-xiaomi-excalibur-mic.rules \
		"$pkgdir"/usr/lib/udev/rules.d/91-carlos-xiaomi-excalibur-mic.rules
	install -Dm644 "$srcdir"/92-carlos-xiaomi-excalibur-ipa.rules \
		"$pkgdir"/usr/lib/udev/rules.d/92-carlos-xiaomi-excalibur-ipa.rules
	install -Dm644 "$srcdir"/carlos-hci-uart.conf "$pkgdir"/etc/modprobe.d/carlos-hci-uart.conf
	install -Dm644 "$srcdir"/q6voiced.conf "$pkgdir"/etc/conf.d/q6voiced
	install -Dm755 "$srcdir"/bluetooth-after-wifi "$pkgdir"/usr/lib/carlos/bluetooth-after-wifi
	install -Dm755 "$srcdir"/carlos-bluetooth.initd "$pkgdir"/etc/init.d/carlos-bluetooth
	# feedbackd's theme for this phone's haptics (a DRV2624): carlOS's tap, a 100 ms rumble, since
	# the default theme's 7 ms button pulse is too faint for this motor to move. Silent mode keeps
	# it still, as it does every vibration of the quiet profile.
	install -Dm644 "$srcdir"/xiaomi,excalibur.json "$pkgdir"/usr/share/feedbackd/themes/xiaomi,excalibur.json
}
