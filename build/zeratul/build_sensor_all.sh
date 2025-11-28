#!/bin/bash
dir=`ls $TASSADAR_ENV_DRIVERS_DIR/sensors-PRJ007 -I fpga` #定义遍历的目录
for i in $dir
do
    echo "##build" $TASSADAR_ENV_DRIVERS_DIR/sensors-PRJ007/$i
    cd $TASSADAR_ENV_DRIVERS_DIR/sensors-PRJ007/$i;make -j4;make release;make clean;cd -
done
