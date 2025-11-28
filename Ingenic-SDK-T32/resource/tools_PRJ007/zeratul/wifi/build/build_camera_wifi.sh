#!/bin/bash

#Top directory path
ZRT_ENV_DIR=${PWD}/../../../../../
ZRT_ENV_WIFI_DIR=${PWD}/../
ZRT_ENV_TOOL_CHAIN="5.4.0"
KERNEL_VERSION=""
WIFI_CHIP=""
WIFI_CHIP_DRIVER=""
BUILD_TYPE_BIN=""
sudo echo
if [ $? -ne 0 ]; then
	echo "please check root permission."
	exit 1
fi

if [ -f ${ZRT_ENV_DIR}.env ]; then
	source ${ZRT_ENV_DIR}.env
else
	echo "please check if the .env path is correct"
	exit 1
fi


if [ ! -d ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera ]; then
	echo "No ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera "
	exit 1
fi

function print_kernel_version() 
{
	echo "Chose kernel version"
	echo "  [1]3.10"
	# echo "  [2]4.4.94"
}

function print_wifi_chip() 
{
	echo "Support wifi chip"
	echo "  [1]atbm6441"
	# echo "  [2]inp1015"
	# echo "  [3]mt7682"
}

function add_atbm6441_wifi()
{

	ATBM6441_DRIVER="atbm6041_wifi_sdio.ko"
	ATBM6441_SUPPLICANT="atbm_iot_supplicant_demo"
	ATBM6441_CLI="atbm_iot_cli"
	cd ${ZRT_ENV_WIFI_DIR}/drivers/camera/${ZRT_ENV_TOOL_CHAIN}/${WIFI_CHIP}/${KERNEL_VERSION}
	# copy prebuilt ko
	cp ${ATBM6441_SUPPLICANT}	${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin
	cp ${ATBM6441_CLI}	${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin
	cp ${ATBM6441_DRIVER} ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/lib/modules
	#copy insmod shell
	cp ${ZRT_ENV_WIFI_DIR}/insmod_wifi/insmod_wifi_${WIFI_CHIP} ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin/insmod_wifi
}

function add_inp1015_wifi()
{

	INP1015_DRIVER="inp-t41-sdio.ko"
	INP1015_CONMGR="conmgr"
	INP1015_TUNADAPTER="tunadapter"
	cd ${ZRT_ENV_WIFI_DIR}/drivers/camera/${ZRT_ENV_TOOL_CHAIN}/${WIFI_CHIP}/${KERNEL_VERSION}
	# copy prebuilt ko
	cp ${INP1015_TUNADAPTER}	${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin
	cp ${INP1015_CONMGR}	${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin
	cp ${INP1015_DRIVER} ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/lib/modules
	#copy insmod shell
	cp ${ZRT_ENV_WIFI_DIR}/insmod_wifi/insmod_wifi_${WIFI_CHIP} ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin/insmod_wifi
}

function add_mt7682_wifi()
{
	MT7682_DRIVER="z7682inf.ko"
	MT7682_LINK="link_listen"
	cd ${ZRT_ENV_WIFI_DIR}/drivers/camera/${ZRT_ENV_TOOL_CHAIN}/${WIFI_CHIP}/${KERNEL_VERSION}
	# copy prebuilt ko
	cp ${MT7682_LINK}   ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin
	cp ${MT7682_DRIVER} ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/lib/modules
	#copy insmod shell
	cp ${ZRT_ENV_WIFI_DIR}/insmod_wifi/insmod_wifi_${WIFI_CHIP} ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera/usr/bin/insmod_wifi
}

function add_wifi()
{
	case $WIFI_CHIP in
		"atbm6441" )
				add_atbm6441_wifi
				;;
		"inp1015" )
				add_inp1015_wifi
				;;
		"mt7682" )
				add_mt7682_wifi
                ;;
		* )
				echo "enter error,please check!!!"
				exit 1
				;;
	esac

	echo "add ${WIFI_CHIP} WIFI"
}

if [ "${KERNEL_VERSION}" = "" ]; then
	print_kernel_version
	echo -n "Please select kernel version  "
	read KERNEL_VERSION
	if [ "${KERNEL_VERSION}" = "1" ]; then
		KERNEL_VERSION=3.10
	elif [ "${KERNEL_VERSION}" = "2" ]; then
		KERNEL_VERSION=4.4.94
	else
		KERNEL_VERSION=3.10
	fi
fi

if [ "${WIFI_CHIP}" = "" ]; then
	print_wifi_chip
	echo -n "Please select wifi chip model  "
	read WIFI_CHIP
	if [ "${WIFI_CHIP}" = "1" ]; then
		WIFI_CHIP=atbm6441
		WIFI_CHIP_DRIVER=atbm6041_wifi_sdio.ko
	elif [ "${WIFI_CHIP}" = "2" ]; then
		WIFI_CHIP=inp1015
		WIFI_CHIP_DRIVER=inp-t41-sdio.ko
	elif [ "${WIFI_CHIP}" = "3" ]; then
		WIFI_CHIP=mt7682
		WIFI_CHIP_DRIVER=z7682info.ko
	else
		WIFI_CHIP=atbm6441
		WIFI_CHIP_DRIVER=atbm6041_wifi_sdio.ko
	fi
	#add wifi need
	add_wifi
fi


echo -e "*\n*Recompress out/camera/_rootfs_camera\n*"
if [ -d ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera ]; then
	# pack and compress
	cd ${ZRT_ENV_OUT_CAMERA_DIR}
	rm -f rootfs_camera.cpio.lzma
	cd ${ZRT_ENV_OUT_CAMERA_DIR}/_rootfs_camera
	find . | cpio -H newc -o > ../rootfs_camera.cpio
	cd ..

    ${ZRT_ENV_TOOLS_DIR}/mark_rootfs/lzma_enc.sh rootfs_camera.cpio rootfs_camera.cpio.jzlzma
	rm rootfs_camera.cpio
	ls -hl ${ZRT_ENV_OUT_CAMERA_ROOTFS_FILE_PATH}
	echo "Generate Camera rootfs: "${ZRT_ENV_OUT_CAMERA_ROOTFS_FILE_PATH}
	exit 0
else
	echo "No out/camera/_rootfs_camera ,build fail"
	exit 1
fi


