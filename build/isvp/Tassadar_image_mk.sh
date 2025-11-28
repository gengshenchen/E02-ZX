#!/bin/bash

NAME_PRJ007=PRJ007
CONFIG_PRJ007=PRJ007_goat_defconfig

DEFAULT_TOOL=gcc540
DEFAULT_MODEL=NQ
DEFAULT_LIBC=uclibc
DEFAULT_SIZE=16M
SENSOR_LIST=(gc2063)

TOOLCHAIN=$1
MODEL=$2
ROOTFS_LIBC=$3
FLASH_SIZE=$4
#CMAKE=/usr/local/bin/cmake
CMAKE=cmake
ROOTFS_TOOLCHAIN=toolchain540
TOOLCHAIN540=${TASSADAR_ENV_TOOLCHAIN_DIR}/mips-gcc540-glibc222-r3.3.7.mxu2.cve/bin
IMAGE_PATH=$(pwd)/_release/isvp/image_PRJ007
OUT=$(pwd)/_release/isvp/image_PRJ007/.tmp
ROOTFS_PATH=${TASSADAR_ENV_RESOURCE_DIR}/rootfs/isvp/rootfs_540_r337_mxu2_cve
INIT_PATH=${TASSADAR_ENV_RESOURCE_DIR}/tools_PRJ007/script/init
CARRIER_SERVER_PATH=${TASSADAR_ENV_RESOURCE_DIR}/tools_PRJ007/bin/
UBOOT_PART_SIZE=$((256 * 1024))
KERNEL_PART_SIZE=$((2560 * 1024))
ROOTFS_PART_SIZE=$((2048 * 1024))
SIZE_8M=$((8192 * 1024))
SIZE_16M=$((16384 * 1024))
SYSTEMFS_8M=$((${SIZE_8M}-${UBOOT_PART_SIZE}-${KERNEL_PART_SIZE}-${ROOTFS_PART_SIZE}))
SYSTEMFS_16M=$((${SIZE_16M}-${UBOOT_PART_SIZE}-${KERNEL_PART_SIZE}-${ROOTFS_PART_SIZE}))
SYSTEMFS_PART_SIZE=

show_help(){
	echo "Useage:"
	echo " $0 -toolchain -model -rootfs_libc -flash_size"
	echo " -toolchain: gcc540"
	echo " -model: N; XP; A"
	echo " -rootfs_libc: uclibc; glibc"
	echo " -flash_size: 8M; 16M"
	echo "Exp:"
	echo " $0 -gcc540 -N -uclibc -8M"
	echo "Remark:"
	echo " If no parameters, defaut: $0 -gcc540 -N -uclibc -16M"
}

checkreturn(){
	if [ $? -ne 0 ]
	then
		echo error $1
		exit 1;
	fi
}

set_isvpenv(){
	echo "set env!!!!!!!"
	export TASSADAR_ENV_TOP=$(pwd)
	export TASSADAR_SOC_TYPE=T32
	export TASSADAR_ENV_SDK_DIR=${ISVP_ENV_TOP}/SDK
	export TASSADAR_ENV_RESOURCE_DIR=${ISVP_ENV_SDK_DIR}/resource
	export TASSADAR_ENV_KERNEL_DIR=${ISVP_ENV_SDK_DIR}/opensource/kernel-4.4.94
	export TASSADAR_ENV_BUSYBOX_DIR=${ISVP_ENV_SDK_DIR}/opensource/busybox
	export TASSADAR_ENV_UBOOT_DIR=${ISVP_ENV_SDK_DIR}/opensource/uboot
	export TASSADAR_ENV_DRIVERS_DIR=${ISVP_ENV_SDK_DIR}/opensource/drivers
	export TASSADAR_ENV_TOOLCHAIN_DIR=${ISVP_ENV_TOP}/../pc/toolchain/
	export PATH=${TASSADAR_ENV_TOOLCHAIN_DIR}/mips-gcc540-glibc226/bin:${PATH}
}

set_gcc540(){
	export PATH=${TOOLCHAIN540}:$PATH
	GCC_VERSION=`mips-linux-gnu-gcc -v 2>&1 | sed -r 's/\s+$//g' | sed	-n '/gcc version/p'`
	WANT_VERSION="gcc version 5.4.0 (Ingenic r3.3.7.mxu2.cve-gcc540 memcpy memset memcmp memmove strcpy strlen only on mxu2 simd core and uclibc CVE-2021-43523 fix03. 2025.05-08)"
	echo "$WANT_VERSION"
	if [ "${GCC_VERSION}" != "${WANT_VERSION}" ];then
		echo toolchain error
		echo want:${WANT_VERSION}
		echo real:${GCC_VERSION}
		exit 1;
	fi
}
make_uboot(){
	echo make uboot
	cd ${TASSADAR_ENV_UBOOT_DIR}
	make distclean
	make PRJ007_$1_sfcnor -j8
	checkreturn "make uboot"
	cp u-boot-with-spl.bin $OUT
}

make_kernel(){
	echo make kernel
	echo ${TASSADAR_ENV_KERNEL_DIR}
	cd ${TASSADAR_ENV_KERNEL_DIR}
	make ${CONFIG_PRJ007}
	checkreturn "make kernel"
	make uImage -j8
	checkreturn "make kernel"
	cp arch/mips/boot/uImage $OUT
}

make_driver(){
	echo make isp driver
	cd ${TASSADAR_ENV_DRIVERS_DIR}/isp-${NAME_PRJ007}/tx-isp-${NAME_PRJ007}
	make clean;make
	checkreturn "make isp driver"
	mkdir -p $OUT/driver
	cp tx-isp-${NAME_PRJ007}.ko $OUT/driver/

	echo make sensor driver
	cd ${TASSADAR_ENV_DRIVERS_DIR}/sensors-${NAME_PRJ007}
	checkreturn "make sensor driver"

	for i in ${SENSOR_LIST[*]}; do
		find $i > /dev/null 2>&1
		if [ $? -eq 0 ]; then
			cd $i/
			make clean;make
			checkreturn "make sensor driver"
			cp *.ko $OUT/driver/
			checkreturn "make sensor driver"
			cd ../
		else
			echo $i not found!
			exit 1
		fi
	done

	echo make audio driver
	cd ${TASSADAR_ENV_DRIVERS_DIR}/audio/oss3
	make clean;make
	checkreturn "make audio driver"
	cp *.ko $OUT/driver/

	echo make sinfo driver
	cd ${TASSADAR_ENV_DRIVERS_DIR}/misc/sensor_info
	make clean;make
	checkreturn "make sinfo driver"
	cp *.ko $OUT/driver/

	COPY_SRC=${TASSADAR_ENV_RESOURCE_DIR}/sensor_settings_${NAME_PRJ007}/
	mkdir -p $OUT/sensor_settings_${NAME_PRJ007}
	cd $COPY_SRC
	for i in ${SENSOR_LIST[*]}; do
		find *$i*
		if [ $? -eq 0 ]; then
			cp *$i* $OUT/sensor_settings_${NAME_PRJ007}
			checkreturn "copy sensor setting"
		else
			echo $i not found!
			exit 1
		fi
	done
}

cp_system(){
	if [ -d $OUT/system ]; then
		echo found system!
	else
		mkdir $OUT/system
	fi
	cd $OUT/system/
	mkdir -p bin init etc/sensor lib/firmware lib/modules
	cp $INIT_PATH/* init/
	chmod 755 init/*
	touch .system
	cp $OUT/driver/* lib/modules/
	if [ "$DEFAULT_LIBC" = "uclibc" ]; then
		cp ${CARRIER_SERVER_PATH}/uclibc/carrier-server/* bin/
	elif [ "$DEFAULT_LIBC" = "glibc" ]; then
		cp ${CARRIER_SERVER_PATH}/glibc/carrier-server/* bin/
	else
		echo "This libs not support,we copy uclibc!!!!!!!!"
	fi
	cp -r $OUT/sensor_settings_${NAME_PRJ007}/* etc/sensor/
}

make_system(){
	cd $OUT
	if [ "$1" = "8M" ]; then
		SYSTEMFS_PART_SIZE=$SYSTEMFS_8M
	else
		SYSTEMFS_PART_SIZE=$SYSTEMFS_16M
	fi

	mkfs.jffs2 -o system.jffs2 -r system -e 0x8000 -s 0x1000 -n -l -X zlib --pad=${SYSTEMFS_PART_SIZE}
	checkreturn "make_system"
	REAL_SIZE=`ls -l system.jffs2 | awk -F ' ' '{print $5}'`
	if [ ${REAL_SIZE} -gt ${SYSTEMFS_PART_SIZE} ]; then
		echo "error: file system is too large!"
		exit 1
	fi
}

make_img(){
	cd $OUT
	IMG_NAME=PRJ007${MODEL}_${TOOLCHAIN}_${ROOTFS_LIBC}_$1_$(date +%Y%m%d%H%M).img

	SEEK_SIZE=1
	dd if=u-boot-with-spl.bin of=${IMG_NAME} obs=${SEEK_SIZE} seek=0

	SEEK_SIZE=${UBOOT_PART_SIZE}
	dd if=uImage of=${IMG_NAME} obs=${SEEK_SIZE} seek=1

	SEEK_SIZE=$((${UBOOT_PART_SIZE}+${KERNEL_PART_SIZE}))
	dd if=root-${ROOTFS_LIBC}-${ROOTFS_TOOLCHAIN}-r337-mxu2-cve.squashfs of=${IMG_NAME} obs=${SEEK_SIZE} seek=1

	SEEK_SIZE=$((${UBOOT_PART_SIZE}+${KERNEL_PART_SIZE}+${ROOTFS_PART_SIZE}))
	dd if=system.jffs2 of=${IMG_NAME} obs=${SEEK_SIZE} seek=1

	echo The ${IMAGE_PATH}/${IMG_NAME} is ok!
}

make_txt(){
	cd $OUT
	TXT_NAME=PRJ007${MODEL}_${TOOLCHAIN}_${ROOTFS_LIBC}_$1_$(date +%Y%m%d%H%M).txt
	if [ "$TOOLCHAIN" = "gcc540" ]; then
		WANT_VERSION="gcc version 5.4.0 (Ingenic r3.3.7.mxu2.cve-gcc540 memcpy memset memcmp memmove strcpy strlen only on mxu2 simd core and uclibc CVE-2021-43523 fix03. 2025.05-08)"
	fi
	echo gcc_version: ${WANT_VERSION} > ${TXT_NAME}
	echo uboot_model: t32_${MODEL} >> ${TXT_NAME}
	echo roofs_libc : ${ROOTFS_LIBC} >> ${TXT_NAME}
	echo driver		: >> ${TXT_NAME}
	for file in $(ls driver/); do
		sed -i "$ s/$/	${file%.*}/" ${TXT_NAME}
	done
}

if [ ! -f ./build/isvp/Tassadar_image_mk.sh ];then
	echo -e "\033[5;31m Please use: source ./build/Tassadar_env_setup.sh first!!!\033[0m"
	echo -e "\033[5;31m Please use: source ./build/Tassadar_env_setup.sh first!!!\033[0m"
	echo -e "\033[5;31m Please run: source ./build/isvp/Tassadar_image_mk.sh after!!!\033[0m"
	echo -e "\033[5;31m Please run: source ./build/isvp/Tassadar_image_mk.sh after!!!\033[0m"
	exit
fi
#source build/isvp/t32_env_setup_zh.sh
checkreturn "enter isvp dir"

if [ -d _release/isvp ]; then
	rm -rf _release/isvp
fi

if [ ! -d ${IMAGE_PATH} ]; then
	mkdir -p ${IMAGE_PATH}
fi

cd $IMAGE_PATH
rm -rf .tmp
mkdir $OUT
if [ -d $OUT ]; then
	echo $OUT ok!
else
	echo not found $OUT!
	exit 1
fi

#set_isvpenv

if [ 4 -eq $# ]; then
	if [ "$TOOLCHAIN" = "-gcc540" ]; then
		TOOLCHAIN="gcc540"
		ROOTFS_TOOLCHAIN="toolchain540"
		set_gcc540
	else
		echo "unsupport the toolchain!"
		show_help
		exit 1
	fi

	if [ "$MODEL" = "-NQ" ]; then
		MODEL="NQ"
		make_uboot "nq"
	elif [ "$MODEL" = "-LQ" ]; then
		MODEL="LQ"
		make_uboot "lq"
	elif [ "$MODEL" = "-XQ" ]; then
		MODEL="XQ"
		make_uboot "xq"
	elif [ "$MODEL" = "-ZL" ]; then
		MODEL="ZL"
		make_uboot "zl"
	elif [ "$MODEL" = "-ZN" ]; then
		MODEL="ZN"
		make_uboot "zn"
	elif [ "$MODEL" = "-ZX" ]; then
		MODEL="ZX"
		make_uboot "zx"
	elif [ "$MODEL" = "-A" ]; then
		MODEL="A"
		make_uboot "a"
	else
		echo "unsupport the model!"
		show_help
		if [ -d $OUT ]; then
			cd $IMAGE_PATH
			rm -rf .tmp
		else
			echo not found $OUT!
		fi
		exit 1
	fi

	make_kernel

	make_driver

	if [ "$TOOLCHAIN" = "gcc540" ]; then
		if [ "$ROOTFS_LIBC" = "-uclibc" ]; then
			cp $ROOTFS_PATH/root-uclibc-toolchain540-r337-mxu2-cve.squashfs $OUT
			checkreturn "cp root-uclibc-toolchain540-r337-mxu2-cve.squashfs"
			cp_system "uclibc"
			ROOTFS_LIBC="uclibc"
		elif [ "$ROOTFS_LIBC" = "-glibc" ]; then
			cp $ROOTFS_PATH/root-glibc-toolchain540-r337-mxu2-cve.squashfs $OUT
			checkreturn "cp root-glibc-toolchain540-r337-mxu2-cve.squashfs"
			cp_system "glibc"
			ROOTFS_LIBC="glibc"
		else
			echo "unsupport the rootfs_libc!"
			show_help
			if [ -d $OUT ]; then
				cd $IMAGE_PATH
				rm -rf .tmp
			else
				echo not found $OUT!
			fi
			exit 1
		fi
	else
		echo "unsupport the toolchain!"
		exit 1
	fi

	if [ "$FLASH_SIZE" = "-8M" ]; then
		make_system "8M"
		make_img "8M"
		make_txt "8M"
	elif [ "$FLASH_SIZE" = "-16M" ]; then
		make_system "16M"
		make_img "16M"
		make_txt "16M"
	else
		echo "unsupport the flash_size!"
		show_help
		if [ -d $OUT ]; then
			cd $IMAGE_PATH
			rm -rf .tmp
		else
			echo not found $OUT!
		fi
		exit 1
	fi

elif [ 0 -eq $# ]; then
	echo "defaut: $0 -gcc540 -N -uclibc -16M"

	if [ "$DEFAULT_TOOL" = "gcc540" ]; then
		TOOLCHAIN="gcc540"
		ROOTFS_TOOLCHAIN="toolchain540"
		set_gcc540
	else
		echo "unsupport the toolchain!"
		echo "DEFAULT_TOOL set error!"
		if [ -d $OUT ]; then
			cd $IMAGE_PATH
			rm -rf .tmp
		else
			echo not found $OUT!
		fi
		exit 1
	fi

	if [ "$DEFAULT_MODEL" = "NQ" ]; then
		MODEL="NQ"
		make_uboot "nq"
	elif [ "$DEFAULT_MODEL" = "LQ" ]; then
		MODEL="LQ"
		make_uboot "lq"
	elif [ "$DEFAULT_MODEL" = "XQ" ]; then
		MODEL="XQ"
		make_uboot "xq"
	elif [ "$DEFAULT_MODEL" = "ZL" ]; then
		MODEL="ZL"
		make_uboot "zl"
	elif [ "$DEFAULT_MODEL" = "ZN" ]; then
		MODEL="ZN"
		make_uboot "zn"
	elif [ "$DEFAULT_MODEL" = "ZX" ]; then
		MODEL="ZX"
		make_uboot "zx"
	elif [ "$DEFAULT_MODEL" = "A" ]; then
		MODEL="A"
		make_uboot "a"
	else
		echo "unsupport the model!"
		echo "DEFAULT_MODEL set error!"
		if [ -d $OUT ]; then
			cd $IMAGE_PATH
			rm -rf .tmp
		else
			echo not found $OUT!
		fi
		exit 1
	fi

	make_kernel

	make_driver

	if [ "$TOOLCHAIN" = "gcc540" ]; then
		if [ "$DEFAULT_LIBC" = "uclibc" ]; then
			cp $ROOTFS_PATH/root-uclibc-toolchain540-r337-mxu2-cve.squashfs $OUT
			checkreturn "cp root-uclibc-toolchain540-r337-mxu2-cve.squashfs"
			cp_system "uclibc"
			ROOTFS_LIBC="uclibc"
		elif [ "$DEFAULT_LIBC" = "glibc" ]; then
			cp $ROOTFS_PATH/root-glibc-toolchain540-r337-mxu2-cve.squashfs $OUT
			checkreturn "cp root-glibc-toolchain540-r337-mxu2-cve.squashfs"
			cp_system "glibc"
			ROOTFS_LIBC="glibc"
		else
			echo "unsupport the rootfs_libc!"
			show_help
			if [ -d $OUT ]; then
				cd $IMAGE_PATH
				rm -rf .tmp
			else
				echo not found $OUT!
			fi
			exit 1
		fi
	else
		echo "unsupport the toolchain!"
		exit 1
	fi

	if [ "$DEFAULT_SIZE" = "8M" ]; then
		make_system "8M"
		make_img "8M"
		make_txt "8M"
	elif [ "$DEFAULT_SIZE" = "16M" ]; then
		make_system "16M"
		make_img "16M"
		make_txt "16M"
	else
		echo "unsupport the flash_size!"
		echo "DEFAULT_SIZE set error!"
		if [ -d $OUT ]; then
			cd $IMAGE_PATH
			rm -rf .tmp
		else
			echo not found $OUT!
		fi
		exit 1
	fi

else
	echo "set parameters is error!"
	show_help
	exit 1
fi

if [ -d $OUT ]; then
	cd $OUT
	cp *.img $IMAGE_PATH/
	cp *.txt $IMAGE_PATH/
	rm -f driver/tx-isp-PRJ007.ko
	rm -f driver/audio.ko
	rm -f driver/sinfo.ko
	echo "The img sensor driver has:"
	echo `ls driver/`
	cd $IMAGE_PATH
	rm -rf .tmp
else
	echo not found $OUT!
	exit 1
fi
