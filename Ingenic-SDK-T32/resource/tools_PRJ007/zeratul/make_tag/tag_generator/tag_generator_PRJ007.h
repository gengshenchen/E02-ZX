#ifndef __TAG_GENERA_T23_H
#define __TAG_GENERA_T23_H
/**
 *
 * TAG INFO:Start position contains the first 4 bytes
 * ENV INFO:The end position contains the last 4 bytes
 *
 *  /iterm Primary partition\
 *  |    |---------|0KB     |-->TAG_HEAD
 *  |    | TAG INFO|        |
 *  |    |---------|3KB     |
 *  |    |---------|3KB     |
 *  |    | SFC INFO|        |
 *  |    |---------|4KB     |
 *  |    |---------|4KB     |
 *  |    | Sensor  |        |
 *  |    |---------|8KB     |
 *  |    |---------|8KB     |
 *  |    | CMDLINE |        |
 *  |    |---------|12KB    |
 *  |    |---------|12KB    |
 *  |    |Boot INFO|        |
 *  |    |---------|16KB    |
 *  |    |---------|16KB    |
 *  |    |  USER0  |        |
 *  |    |---------|20KB    |
 *  |    |---------|20KB    |
 *  |    | AE Table|        |
 *  |    |---------|24KB    |
 *  |    |---------|24KB    |
 *  |    | FW INFO |        |
 *  |    |---------|28KB    |
 *  |    |---------|28KB    |
 *  |    |   ENV   |        |
 *  |    |---------|32KB    |-->TAG_END
 *  / iterm Backup partition\
 *  |    |---------|32KB    |-->TAG_HEAD
 *  |    | TAG INFO|        |
 *  |    |---------|36KB    |
 *  |    |---------|36KB    |
 *  |    | Sensor  |        |
 *  |    |---------|40KB    |
 *  |    |---------|40KB    |
 *  |    | CMDLINE |        |
 *  |    |---------|44KB    |
 *  |    |---------|44KB    |
 *  |    |Boot INFO|        |
 *  |    |---------|48KB    |
 *  |    |---------|48KB    |
 *  |    |  USER0  |        |
 *  |    |---------|52KB    |
 *  |    |---------|52KB    |
 *  |    | AE Table|        |
 *  |    |---------|56KB    |
 *  |    |---------|56KB    |
 *  |    | FW INFO |        |
 *  |    |---------|60KB    |
 *  |    |---------|60KB    |
 *  |    |   ENV   |        |
 *  |    |---------|64KB    |-->TAG_END
 *  /-----RISCV&SENSOR------\
 *  |                       |
 *  | RISCV和效果文件区域， |
 *  | 可定义长度可压缩。用户|
 *  | 自定义                |
 *  | Riscv and effect file |
 *  | area, which can be    |
 *  | defined and compressed|
 *  | in length.            |
 *  | User defined          |
 *  |-----------------------|
 * */
/*****************************User configurable*************************************/
#define TAG_BACKUP_NUM                      0
#define SEGMENT_SIZE                        (4 * 1024)
/*default:0KB ~ 4KB*/
#define TAG_INFO_OFFSET                     0
#define TAG_INFO_SIZE                       SEGMENT_SIZE /* 4K bytes */
/*default:2KB ~ 3KB*/
#define VERSION_SAVE_OFFSET                 (TAG_INFO_OFFSET + 2 * 1024)
#define VERSION_SAVE_SIZE                   (1 * 1024)
/*default:3KB ~ 4KB*/
#define SFC_INIT_OFFSET                     (TAG_INFO_OFFSET + 3 * 1024)
#define SFC_INIT_SIZE                       (1 * 1024)
/*default:4KB ~ 8KB*/
#define SENSOR_INIT_OFFSET                  (TAG_INFO_OFFSET + TAG_INFO_SIZE)
#define SENSOR_INIT_MAX_SIZE                SEGMENT_SIZE /* 4K bytes */
/*default:8KB ~ 12KB*/
#define CMDLINE_OFFSET                      (SENSOR_INIT_OFFSET + SENSOR_INIT_MAX_SIZE)
#define CMDLINE_MAX_SIZE                    SEGMENT_SIZE /* 4K bytes */
/*default:12KB ~ 16KB*/
#define BOOTINFO_OFFSET                     (CMDLINE_OFFSET + CMDLINE_MAX_SIZE)
#define BOOTINFO_MAX_SIZE                   SEGMENT_SIZE /* 4K bytes */
/*default:16KB ~ 20KB*/
#define AE_TABLE_OFFSET                     (BOOTINFO_OFFSET + BOOTINFO_MAX_SIZE)
#define AE_TABLE_MAX_SIZE                   SEGMENT_SIZE /* 4K bytes */
/*default:20KB ~ 24KB*/
#define USER0_OFFSET                        (AE_TABLE_OFFSET + AE_TABLE_MAX_SIZE)
#define USER0_MAX_SIZE                      SEGMENT_SIZE /* 4K bytes */
/*default:24KB ~ 28KB*/
#define FWINFO_OFFSET                       (USER0_OFFSET + USER0_MAX_SIZE)
#define FWINFO_MAX_SIZE                     SEGMENT_SIZE /* the last 4K bytes */
/*default:28KB ~ 32KB*/
#define ENV_OFFSET                          (FWINFO_OFFSET + FWINFO_MAX_SIZE)
#define ENV_MAX_SIZE                        SEGMENT_SIZE /* 4K bytes */
/*calibration bin offset in flash*/
#define CALIBRATION_WITHOUT_IS_ENABLE		1
#define CALIBRATION_BIN_LZMA_COMPRESS		1
#define CALIBRATION_PART_OFFSET			(64 * 1024)
/*Maximum space per IQ file.*/
#define DECOMP_CALIBRATION_PER_SIZE		(384 * 1024)
/*jzlzma compression maximum*/
#define COMP_CALIBRATION_PART_SIZE		(200 * 1024)
/*RISCV fw offset in flash*/
#define RISCV_FW_WITHOUT_IS_ENABLE		1
#define RISCV_FW_LZMA_COMPRESS			1
#define RISCV_FW_OFFSET				(COMP_CALIBRATION_PART_SIZE + CALIBRATION_PART_OFFSET)
#define RISCV_FW_SIZE				(180 * 1024)
/*Mask uboot control logic, 1 means masked, 0 means not masked*/
#define ENABLE_MASK_BOOT_FUNC	1
#endif
