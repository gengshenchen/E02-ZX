#!/bin/bash

if [ -f .env ]; then
    source .env
    source ${ZRT_ENV_BUILD_DIR}/logger_info.sh
else
    echo -e "\033[31m"[ERROR]Please run source at top of zeratul project"\033[0m"
    exit 1
fi

if [ ! -d ${ZRT_ENV_OUT_CAMERA_DIR} ]; then
    mkdir -p ${ZRT_ENV_OUT_CAMERA_DIR}
fi

logger_info normal_info "Start build camera boot"

LOAD_BOOT=""
if [ "${ZRT_ENV_FLASH_SIZE-}" = "32M" ]; then
    LOAD_BOOT=${BOOT_PATH}/boot_${ZRT_ENV_SOC_TYPE}_${ZRT_ENV_FLASH_TYPE}_${ZRT_ENV_BOARD_VERSION}_${ZRT_ENV_FLASH_SIZE}.bin
else
    LOAD_BOOT=${BOOT_PATH}/boot_${ZRT_ENV_SOC_TYPE}_${ZRT_ENV_FLASH_TYPE}_${ZRT_ENV_BOARD_VERSION}.bin
fi
BOOT_FILE=${LOAD_BOOT}


if [ -f ${BOOT_FILE} ]; then
    cp ${BOOT_FILE} ${ZRT_ENV_OUT_CAMERA_BOOT_FILE_PATH}

    logger_info normal_info "Generate Camera boot: ${ZRT_ENV_OUT_CAMERA_BOOT_FILE_PATH}"
    exit 0

else
    logger_info error_info "${BOOT_FILE} is not found"
    exit 1
fi
