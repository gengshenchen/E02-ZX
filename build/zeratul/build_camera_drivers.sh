#!/bin/bash

if [ -f .env ]; then
    source .env
    source ${ZRT_ENV_BUILD_DIR}/logger_info.sh
    source ${ZRT_ENV_BUILD_DIR}/build_camera_info.sh
else
    echo -e "\033[31m"[ERROR]Please run source at top of zeratul project"\033[0m"
    exit 1
fi

DEF_CONFIG=false
BUILD_JOBS=1
#The default driver to delete
DEFCONFIG_DRIVERS=(jz_sfc.ko lockd.ko nfs.ko nfsv2.ko nfsv3.ko grace.ko sunrpc.ko squashfs.ko jffs2.ko)
while getopts "fj:" arg
do
    case $arg in
	f)
		DEF_CONFIG=true
		;;
	j)
		BUILD_JOBS=$OPTARG
		;;
	?)
		echo "unkonw argument"
		exit 1
		;;
    esac
done

cd ${ZRT_ENV_KERNEL_DIR}

#defconfig
DEF_CONFIG_KERNEL=$(select_kernel_defconfig)
exit_code=$?
if [ $exit_code -ne 0 ]; then
    echo "unkonw argument"
    exit 1
fi

if [ ${DEF_CONFIG} = true ]; then
	if [ -f .config ]; then
		cp .config config_drivers
	fi
    logger_info normal_info "build_camera_drivers :make $DEF_CONFIG_KERNEL"
    make $DEF_CONFIG_KERNEL
else
    logger_info normal_info "Use ${ZRT_ENV_OS_DIR}/kernel/.config configuration"
fi

# build in kernel source drivers
cd ${ZRT_ENV_KERNEL_DIR}

INSTALL_MOD_PATH=${PWD}/_modules
export INSTALL_MOD_PATH=${INSTALL_MOD_PATH}

for i in ${DEFCONFIG_DRIVERS[*]}; do
    find ./ -name $i | xargs rm  > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        logger_info normal_info "Delete existing drivers :$i"
    fi
done

rm -rf ${INSTALL_MOD_PATH}
#start make modules
logger_info normal_info "Start make modules:"
make modules -j${BUILD_JOBS}
if [ $? -ne 0 ]; then
    logger_info normal_info "Camera build in kernel source drivers error"
    exit 1
fi


logger_info normal_info "make modules_install"
make modules_install

if [ ${DEF_CONFIG} = true ]; then
	if [ -f config_drivers ]; then
		cp config_drivers .config
		rm config_drivers
	fi
fi

