#!/bin/bash

if [ -f .env ]; then
    source .env
else
    echo "Please run source at top of zeratul project"
    exit 1
fi

if [ ! -d ${ZRT_ENV_TOP_DIR} ]; then
    echo "Please source env_setup.sh at first"
    exit 1
fi

7z > /dev/null

if [ $? -ne 0 ]; then
    echo "7z run failed, please check the command"
    exit 1
fi

TOP_DIR=${ZRT_ENV_TOP_DIR}/Ingenic-SDK-T32-${ENV_SDK_VERSION}-${ENV_SDK_DATE}-${ENV_SDK_LANGUAGE}
OS_DIR=${ZRT_ENV_OS_DIR}
RES_DIR=${ZRT_ENV_RES_DIR}

if [ ! -d ${OS_DIR} ]; then
    7z x ${TOP_DIR}.7z
fi

if [ ! -d ${OS_DIR}/uboot ]; then
    7z x ${OS_DIR}/uboot.7z -o${OS_DIR}
fi

if [ ! -d ${OS_DIR}/kernel-3.10.14 ]; then
    7z x ${OS_DIR}/kernel-3.10.14.7z -o${OS_DIR}
fi

if [ ! -d ${OS_DIR}/kernel-4.4.94 ]; then
    7z x ${OS_DIR}/kernel-4.4.94.7z -o${OS_DIR}
fi

if [ ! -d ${OS_DIR}/busybox ]; then
    7z x ${OS_DIR}/busybox.7z -o${OS_DIR}
fi

if [ ! -d ${OS_DIR}/drivers ]; then
    7z x ${OS_DIR}/drivers.7z -o${OS_DIR}
fi

if [ ! -d ${RES_DIR}/toolchain/mips-gcc540-glibc222-r3.3.5 ]; then
    tar -xvjf ${RES_DIR}/toolchain/mips-gcc540-glibc222-r3.3.5.tar.bz2 -C ${RES_DIR}/toolchain/
fi

echo "Unpack archive done."
