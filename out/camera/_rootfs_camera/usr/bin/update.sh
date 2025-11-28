
if [ ! $1 ]; then
    UPDATE_PACK_DIR_PATH=/tmp/mnt/sdcard
else
    UPDATE_PACK_DIR_PATH=$1
fi
UPDATE_PACK_FILE_PATH=${UPDATE_PACK_DIR_PATH}/update.zip
UPDATE_DIR_PATH=/tmp/update
UPGRADE_PACK_MD5_NAME=md5.txt
rm -rf /config/app_init.sh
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
echo "Try to verify..." > /dev/console
openssl dgst -sha256 -verify ${UPDATE_DIR_PATH}/public_key.pem -signature ${UPDATE_DIR_PATH}/signature_upgrade.bin ${UPDATE_DIR_PATH}/upgrade.zip

if [ $? -ne 0 ]; then
    echo "Verification Failure" > /dev/console
    #rm -rf ${UPDATE_PACK_FILE_PATH}
    exit 3
else
    echo "upgrade.zip Verified OK" > /dev/console
    cd ${UPDATE_DIR_PATH}
    md5sum -c ${UPGRADE_PACK_MD5_NAME}

   if [ $? -ne 0 ]; then
      echo "upgrade.zip damaged." > /dev/console
      cd -
      exit 4
   else
      echo "copy upgrade.zip to ${UPDATE_PACK_DIR_PATH}" > /dev/console
      cp -rf ${UPDATE_DIR_PATH}/upgrade.zip ${UPDATE_PACK_DIR_PATH}
      sync
      #rm -rf ${UPDATE_PACK_FILE_PATH}
      tag_env_info --set HW recovery 1
      sleep 1
      tag_env_info --get HW recovery
      sleep 2
      reboot
   fi

fi

exit 0
