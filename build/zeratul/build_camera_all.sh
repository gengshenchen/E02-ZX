#!/bin/bash

if [ -f .env ]; then
    source .env
    source ${ZRT_ENV_BUILD_DIR}/logger_info.sh
else
    echo "Please run source at top of zeratul project"
    exit 1
fi


# Setup the variables
typeset -u NAME

for i in $(seq 0 $ZRT_ENV_SENSOR_NUM); do
	eval "config_value=\$ZRT_ENV_SENSOR${i}"
	if [ -n "$config_value" ]; then
		if [ -n "${NAME}" ]; then
			NAME="${NAME}_$config_value"
		fi
    else
		if [ ! -n "${NAME}" ]; then
		    NAME="ZRT_"$ZRT_ENV_SOC_TYPE"_"$ZRT_ENV_SENSOR""
        fi
	fi
done


BIN_NAME="$NAME".bin


if [ ${ZRT_ENV_FLASH_TYPE} = NOR ]; then
        BOOT_SIZE_KBYTES=256
        TAG_SIZE_KBYTES=512
        KERNEL_SIZE_KBYTES=$((4*1024))
        ROOTFS_KBYTES=$((14*1024))
        RECOVERY_KBYTES=$((4*1024))
	SYSTEM_SIZE_KBYTES=$((7*1024))
        CONFIG_SIZE_KBYTES=$((2*1024))
        FLASH_TOTAL_SIZE=$((32*1024))
elif [ ${ZRT_ENV_FLASH_TYPE} = EMMC ]; then
        BOOT_SIZE_KBYTES=$((1*1024))
        TAG_SIZE_KBYTES=512
        KERNEL_SIZE_KBYTES=$((4*1024))
        ROOTFS_KBYTES=$((3*1024))
        RECOVERY_KBYTES=$((3*1024))
        SYSTEM_SIZE_KBYTES=$((3*1024))
        CONFIG_SIZE_KBYTES=512
        FLASH_TOTAL_SIZE=$((16*1024))
else
        BOOT_SIZE_KBYTES=$((1*1024))
        TAG_SIZE_KBYTES=$((1*1024))
        KERNEL_SIZE_KBYTES=$((4*1024))
        ROOTFS_KBYTES=$((4*1024))
        RECOVERY_KBYTES=$((5*1024))
        SYSTEM_SIZE_KBYTES=$((20*1024))
        CONFIG_SIZE_KBYTES=$((8*1024))
        FLASH_TOTAL_SIZE=$((128*1024))
fi

BOOT_OFFSET=0
TAG_OFFSET=$(( ${BOOT_OFFSET} + ${BOOT_SIZE_KBYTES} ))
KERNEL_OFFSET=$(( ${TAG_OFFSET} + ${TAG_SIZE_KBYTES} ))
ROOTFS_OFFSET=$(( ${KERNEL_OFFSET} + ${KERNEL_SIZE_KBYTES} ))
RECOVERY_OFFSET=$(( ${ROOTFS_OFFSET} + ${ROOTFS_KBYTES} ))
SYSTEM_OFFSET=$(( ${RECOVERY_OFFSET} + ${RECOVERY_KBYTES} ))
CONFIG_OFFSET=$(( ${SYSTEM_OFFSET} + ${SYSTEM_SIZE_KBYTES} ))

# check root permission
#sudo echo
#if [ $? -ne 0 ]; then
#    logger_info error_info "please check root permission."
#    exit 1
#fi

#check toolchain
${ZRT_ENV_BUILD_DIR}/check_toolchain.sh
if [ $? -ne 0 ]; then
    logger_info error_info "check toolchain error"
    exit 1
fi

#check env
${ZRT_ENV_BUILD_DIR}/check_env.sh
if [ $? -ne 0 ]; then
    logger_info error_info "check env error"
    exit 1
fi

#find build jobs
ALL_BUILD_JOBS="1"
while getopts "j:" arg
do
    case $arg in
    j)
    	ALL_BUILD_JOBS=$OPTARG
    	;;
    ?)
    	echo "unkonw argument"
    	exit 1
    	;;
    esac
done
if [ ${ALL_BUILD_JOBS} = "1" ]; then
    ALL_BUILD_JOBS=${ZRT_ENV_BUILD_JOBS}
fi
logger_info normal_info "build all jobs is ${ALL_BUILD_JOBS}"

#build step by step
if [ -f ${ZRT_ENV_OUT_CAMERA_BOOT_FILE_PATH} ]; then
    logger_info normal_info "Camera boot have already been built"
else
    ${ZRT_ENV_BUILD_DIR}/build_camera_boot.sh
    if [ $? -ne 0 ]; then
	    logger_info error_info "Camera build boot error"
	#    exit 1
    fi
fi

if [ -f ${ZRT_ENV_OUT_CAMERA_TAG_FILE_PATH} ]; then
    logger_info normal_info "Camera tag have already been built"
else
    ${ZRT_ENV_BUILD_DIR}/build_camera_tag.sh
    if [ $? -ne 0 ]; then
		logger_info error_info "Camera build tag error"
		exit 1
    fi
fi



if [ -f ${ZRT_ENV_OUT_CAMERA_KERNEL_FILE_PATH} ]; then
    logger_info normal_info "Camera kernel have already been built"
else
    ${ZRT_ENV_BUILD_DIR}/build_camera_uImage.sh -f -j${ALL_BUILD_JOBS}
	if [ $? -ne 0 ]; then
	    logger_info error_info "Camera build kernel error"
	    exit 1
    fi
fi


if [ -f ${ZRT_ENV_OUT_CAMERA_ROOTFS_FILE_PATH} ]; then
    logger_info normal_info "Camera rootfs have already been built"
else
    ${ZRT_ENV_BUILD_DIR}/build_camera_rootfs.sh -f -c -b
    if [ $? -ne 0 ]; then
	    logger_info error_info "Camera build rootfs error"
	    exit 1
    fi
fi

if [ -f ${ZRT_ENV_OUT_CAMERA_SYSTEM_FILE_PATH} ]; then
    logger_info normal_info "Camera system have already been built"
else
    ${ZRT_ENV_BUILD_DIR}/build_camera_system.sh -f
    if [ $? -ne 0 ]; then
	    logger_info error_info "Camera build system error"
	    exit 1
    fi
fi


if [ -f ${ZRT_ENV_OUT_CAMERA_RECOVERY_FILE_PATH} ]; then
    logger_info normal_info "Camera recovery have already been built"
else
    ${ZRT_ENV_BUILD_DIR}/build_camera_recovery.sh -f -j${ALL_BUILD_JOBS}
    if [ $? -ne 0 ]; then
 	    logger_info error_info "Camera build recovery error"
 	    exit 1
    fi
fi

if [ ${ZRT_ENV_FLASH_TYPE} = NOR ] || [ ${ZRT_ENV_FLASH_TYPE} = NOR_NAND ]; then
	logger_info normal_info "Nor does not require build config"
else
	if [ -f ${ZRT_ENV_OUT_CAMERA_CONFIG_FILE_PATH} ]; then
		logger_info normal_info "Camera config have already been built"
	else
		${ZRT_ENV_BUILD_DIR}/build_camera_config.sh
		if [ $? -ne 0 ]; then
    		logger_info error_info "Camera build config error"
    		exit 1
		fi
	fi
fi


#Check the startup related primary partition size
BOOT_FILE_SIZE="`stat -c %s ${ZRT_ENV_OUT_CAMERA_BOOT_FILE_PATH}`"
TAG_FILE_SIZE="`stat -c %s ${ZRT_ENV_OUT_CAMERA_TAG_FILE_PATH}`"
KERNEL_FILE_SIZE="`stat -L -c %s ${ZRT_ENV_OUT_CAMERA_KERNEL_FILE_PATH}`"
ROOTFS_FILE_SIZE="`stat -L -c %s ${ZRT_ENV_OUT_CAMERA_ROOTFS_FILE_PATH}`"

logger_info normal_info "${ZRT_ENV_OUT_CAMERA_BOOT_FILE_PATH}   Data size :$BOOT_FILE_SIZE Bytes = `echo "scale=2;$BOOT_FILE_SIZE/1024"|bc`KiB"
logger_info normal_info "${ZRT_ENV_OUT_CAMERA_TAG_FILE_PATH}    Data size :$TAG_FILE_SIZE Bytes = `echo "scale=2;$TAG_FILE_SIZE/1024"|bc`KiB"
logger_info normal_info "${ZRT_ENV_OUT_CAMERA_KERNEL_FILE_PATH} Data size :$KERNEL_FILE_SIZE Bytes = `echo "scale=2;$KERNEL_FILE_SIZE/1024"|bc`KiB"
logger_info normal_info "${ZRT_ENV_OUT_CAMERA_ROOTFS_FILE_PATH} Data size :$ROOTFS_FILE_SIZE Bytes = `echo "scale=2;$ROOTFS_FILE_SIZE/1024"|bc`KiB"



# pack each part
mkdir -p ${ZRT_ENV_OUT_DIR}
tr '\000' '\377' < /dev/zero | dd of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K count=${FLASH_TOTAL_SIZE} > /dev/null

dd if=${ZRT_ENV_OUT_CAMERA_BOOT_FILE_PATH} of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K seek=${BOOT_OFFSET}
dd if=${ZRT_ENV_OUT_CAMERA_TAG_FILE_PATH} of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K seek=${TAG_OFFSET}
dd if=${ZRT_ENV_OUT_CAMERA_KERNEL_FILE_PATH} of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K seek=${KERNEL_OFFSET}
dd if=${ZRT_ENV_OUT_CAMERA_ROOTFS_FILE_PATH} of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K seek=${ROOTFS_OFFSET}
dd if=${ZRT_ENV_OUT_CAMERA_RECOVERY_FILE_PATH} of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K seek=${RECOVERY_OFFSET}
dd if=${ZRT_ENV_OUT_CAMERA_SYSTEM_FILE_PATH} of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K seek=${SYSTEM_OFFSET}

if [ ${ZRT_ENV_FLASH_TYPE} = NOR ] || [ ${ZRT_ENV_FLASH_TYPE} = NOR_NAND ]; then
    logger_info normal_info  "Nor flash does not require dd config"
else
	dd if=${ZRT_ENV_OUT_CAMERA_CONFIG_FILE_PATH} of=${ZRT_ENV_OUT_DIR}/${BIN_NAME} bs=1K seek=${CONFIG_OFFSET}
fi

logger_info normal_info "Generate Camera firmware at: "${ZRT_ENV_OUT_DIR}/${BIN_NAME}
