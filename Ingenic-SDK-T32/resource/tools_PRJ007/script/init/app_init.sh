#!/bin/sh
ifconfig eth0 10.3.33.151
route add default gw 10.3.33.1

cp /system/init/setir  /tmp/

echo 1 > /proc/sys/vm/overcommit_memory

cd /system/init/
/system/init/start.sh start_param


