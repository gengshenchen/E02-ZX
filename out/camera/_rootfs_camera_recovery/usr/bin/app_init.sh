#!/bin/sh

echo "Hello Recovery" > /dev/console

echo "start update ..." > /dev/console

tf_update.sh
if [ $? -ne 0 ]; then
    echo "update failure !" > /dev/console
else
    echo "update success !" > /dev/console
fi

echo "update done" > /dev/console

#sync
#
### reset wifi
#MODULE_DIR=$(uname -r)
#mkdir -p /tmp/modules/${MODULE_DIR}
#mkdir -p /lib/modules
#cd /lib/modules/
#ln -s /tmp/modules/*
#
#rmmod bcmdhd
#rmmod cywdhd
#reset_wifi
#
tag_env_info --set HW recovery 0
sleep 1
tag_env_info --get HW recovery > /dev/console
sleep 2 
reboot
