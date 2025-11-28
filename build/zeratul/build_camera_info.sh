#!/bin/bash
#Does not support independent compilation.
select_kernel_defconfig()
{
    KERNEL_SOC_TYPE=""
    KERNEL_FLASH_TYPE=""

    if [[ $ZRT_ENV_SOC_TYPE == *"PRJ007"* ]];then
        KERNEL_SOC_TYPE="PRJ007"
    fi

    if [[ $ZRT_ENV_FLASH_TYPE == *"NOR"* ]];then
        KERNEL_FLASH_TYPE="nor"
    fi

    if [[ $ZRT_ENV_FLASH_TYPE == *"NAND"* ]];then
        KERNEL_FLASH_TYPE="nand"
    fi

    if [[ $ZRT_ENV_FLASH_TYPE == *"EMMC"* ]];then
        KERNEL_FLASH_TYPE="emmc"
    fi
    case $ZRT_ENV_SOC_TYPE in
        "PRJ007ZL"|"PRJ007ZN"|"PRJ007ZX")
            DEF_CONFIG_KERNEL="${KERNEL_SOC_TYPE}_zeratul_${KERNEL_FLASH_TYPE}_camera_defconfig"
            ;;
        "PRJ007VN"|"PRJ007VNP"|"PRJ007VL"|"PRJ007VX")
            DEF_CONFIG_KERNEL="${KERNEL_SOC_TYPE}_zeratul_${KERNEL_FLASH_TYPE}_camera_atlas_defconfig"
            ;;
        *)
            logger_info error_info "select kernel defconfig,please check soc type"
            exit 1
            ;;
    esac
    echo "$DEF_CONFIG_KERNEL"
}

