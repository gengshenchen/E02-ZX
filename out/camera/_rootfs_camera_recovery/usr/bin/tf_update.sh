

if [ ! $1 ]; then
    UPDATE_PACK_DIR_PATH=/tmp/mnt/sdcard
else
    UPDATE_PACK_DIR_PATH=$1
fi
UPDATE_PACK_FILE_PATH=${UPDATE_PACK_DIR_PATH}/upgrade.zip
UPDATE_DIR_PATH=/tmp/upgrade
#UPDATE_PACK_BIN_FILE_PATH=${UPDATE_DIR_PATH}/UPDATE.zip
#UPDATE_DIR_BIN_PATH=/tmp/update/UPDATE
UPDATE_RECOVERY_FILE_PATH=${UPDATE_DIR_PATH}/recovery.bin
#UPDATE_FW_NAME=ZRT_CAMERA_FW.bin
#UPDATE_FW_MD5_NAME=FW.md5

## Step.1 find and unzip the pack
if [ ! -f "${UPDATE_PACK_FILE_PATH}" ] ; then
    echo "No update file found." > /dev/console
    exit 1
fi

echo "Update file found, try to unpack..." > /dev/console

if [ ! -d "${UPDATE_DIR_PATH}" ]; then
	mkdir -p $UPDATE_DIR_PATH
	echo "update folder is created" > /dev/console
fi

unzip ${UPDATE_PACK_FILE_PATH} -d ${UPDATE_DIR_PATH}

if [ $? -ne 0 ]; then
    echo "unzip update pack failed" > /dev/console
    exit 2
fi

## Step.2 verify the pack
#echo "Try to verify..." > /dev/console
#openssl dgst -sha256 -verify ${UPDATE_DIR_PATH}/public_key.pem -signature ${UPDATE_DIR_PATH}/signature_update.bin ${UPDATE_DIR_PATH}/UPDATE.zip

#if [ $? -ne 0 ]; then
#    echo "Verification Failure" > /dev/console
#    exit 3
#else
#    echo "UPDATE.zip Verified OK" > /dev/console
#    mkdir -p ${UPDATE_DIR_BIN_PATH}
#    echo "${UPDATE_DIR_BIN_PATH} is created" > /dev/console
#    unzip ${UPDATE_PACK_BIN_FILE_PATH} -d ${UPDATE_DIR_BIN_PATH}
#    if [ $? -ne 0 ]; then
#    echo "unzip ${UPDATE_PACK_BIN_FILE_PATH} failed" > /dev/console
#    exit 4
#    fi
#fi

## Step.3 check if need update
#if [ ! -f "VERSION" ] ; then
#    echo "No version file found."
#    exit 4
#fi

#FWINFO_CURRENT=$(get_fwinfo /dev/mtdblock1)
#FWINFO_TO=$(cat VERSION)

#echo "Current version: "${FWINFO_CURRENT}
#echo "Target version: "${FWINFO_TO}

#if [ "${FWINFO_CURRENT}" = "${FWINFO_TO}" ] ; then
#    echo "Already updated. Exit"
#    exit 0
#fi

## Step.4 run the run.sh to update

if [ -f "${UPDATE_DIR_PATH}/boot.bin" ]; then
    echo "update boot start" > /dev/console
    flashcp ${UPDATE_DIR_PATH}/boot.bin /dev/mtd0
    if [ $? -ne 0 ]; then
        echo "update boot failed." > /dev/console
        exit 5
    fi
    sync
    echo "update boot done" > /dev/console
fi

if [ -f "${UPDATE_DIR_PATH}/tag.bin" ]; then


    echo "update tag start" > /dev/console
    flashcp ${UPDATE_DIR_PATH}/tag.bin /dev/mtd1
    if [ $? -ne 0 ]; then
        echo "update tag failed." > /dev/console
        exit 6
    fi
    sync
    echo "update tag done" > /dev/console
    tag_env_info --get HW recovery > /dev/console 
    sleep 1
    tag_env_info --set HW recovery 1
fi

if [ -f "${UPDATE_DIR_PATH}/uImage.jzlzma" ]; then
    echo "update kernel start" > /dev/console
    flashcp ${UPDATE_DIR_PATH}/uImage.jzlzma /dev/mtd2
    if [ $? -ne 0 ]; then
        echo "update kernel failed." > /dev/console
        exit 7
    fi
    sync
    echo "update kernel done" > /dev/console
fi

if [ -f "${UPDATE_DIR_PATH}/rootfs_camera.cpio.jzlzma" ]; then
    echo "update rootfs start" > /dev/console
    flashcp ${UPDATE_DIR_PATH}/rootfs_camera.cpio.jzlzma /dev/mtd3
    if [ $? -ne 0 ]; then
        echo "update rootfs failed." > /dev/console
        exit 8
    fi
    sync
    echo "update rootfs done" > /dev/console
fi

if [ -f "${UPDATE_DIR_PATH}/system.bin" ]; then
    echo "update system start" > /dev/console
    flashcp ${UPDATE_DIR_PATH}/system.bin /dev/mtd5
    if [ $? -ne 0 ]; then
        echo "update system failed." > /dev/console
        exit 9
    fi
    sync
    echo "update system done" > /dev/console
fi



echo "Update to new version: "${FWINFO_NEW} > /dev/console

if [ -f "${UPDATE_DIR_PATH}/recovery.bin" ]; then
     echo "copy recovery.bin to ${UPDATE_PACK_DIR_PATH}" > /dev/console
     cp -rf ${UPDATE_RECOVERY_FILE_PATH} ${UPDATE_PACK_DIR_PATH}
     sync
     sleep 1
     rm -rf ${UPDATE_PACK_FILE_PATH}
     sync 
fi

#sleep 2

exit 0
