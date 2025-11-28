#!/bin/sh

mount -t configfs none /sys/kernel/config
cd /sys/kernel/config/usb_gadget
mkdir g1
cd g1
echo 0x18d1 > idVendor
echo 0x4ee2 > idProduct
mkdir strings/0x409
echo "F1" > strings/0x409/serialnumber
echo "Ingenic" > strings/0x409/manufacturer
echo "Mass Storage ADB" > strings/0x409/product

mkdir configs/c.1
mkdir configs/c.1/strings/0x409
echo "mass_storage" > configs/c.1/strings/0x409/configuration
echo "adb666" > configs/c.1/strings/0x409/configuration

mkdir functions/mass_storage.0

mkdir functions/ffs.adb
echo "/dev/mmcblk0p1" > functions/mass_storage.0/lun.0/file
ln -s functions/mass_storage.0 configs/c.1

ln -s functions/ffs.adb configs/c.1
mkdir -p /dev/usb-ffs/adb
mount -o uid=2000,gid=2000 -t functionfs adb /dev/usb-ffs/adb
adbd &
#insmod_wifi &
sleep 1
ls /sys/class/udc > UDC
if [ ! -d /config/adb ]; then
	hecsion-http-daemon &
	qmi8658 &
	updater &
else
	insmod_wifi &
	echo "start adb"
	camera-factory 10 &
fi
