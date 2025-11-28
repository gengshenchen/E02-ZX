#!/bin/sh

#fsck.fat -awy /dev/$MDEV
mkdir -p /tmp/mnt/sdcard/
mount -t exfat /dev/$MDEV /tmp/mnt/sdcard/
