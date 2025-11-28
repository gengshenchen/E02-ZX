/*
 * alloc memory method is kmem.
 *
 * Copyright (C) 2014 Ingenic Semiconductor Co.,Ltd
 * Author: Aeolus <weiqing.yan@ingenic.com>
 */

#include <stdio.h>
#include <unistd.h>
#include <string.h>
#include <stdlib.h>
#include <sys/ioctl.h>
#include <sys/fcntl.h>
#include <sys/mman.h>
#include <ctype.h>

#define MEM_DEV "/dev/mem"
#define RMEM_DEV "/dev/rmem"
#define CMD_LINE "/proc/cmdline"
#define RISCV_LOG_ADDR 0x03f80000

static unsigned long kmem_vaddr = 0;
static unsigned long rmem_vaddr = 0;
static unsigned int kmem_paddr = 0;
static int kmem_length = 0;

unsigned long long simple_strtoull(const char *cp, char **endp,
					unsigned int base)
{
	unsigned long long result = 0, value;

	if (*cp == '0') {
		cp++;
		if ((*cp == 'x') && isxdigit(cp[1])) {
			base = 16;
			cp++;
		}

		if (!base)
			base = 8;
	}

	if (!base)
		base = 10;

	while (isxdigit(*cp) && (value = isdigit(*cp) ? *cp - '0'
		: (islower(*cp) ? toupper(*cp) : *cp) - 'A' + 10) < base) {
		result = result * base + value;
		cp++;
	}

	if (endp)
		*endp = (char *) cp;

	return result;
}

static unsigned long long memparse(const char *ptr, char **retptr)
{
	char *endptr;	/* local pointer to end of parsed string */

	unsigned long long ret = simple_strtoull(ptr, &endptr, 0);

	switch (*endptr) {
	case 'G':
	case 'g':
		ret <<= 10;
	case 'M':
	case 'm':
		ret <<= 10;
	case 'K':
	case 'k':
		ret <<= 10;
		endptr++;
	default:
		break;
	}

	if (retptr)
		*retptr = endptr;

	return ret;
}

int main(int argc,char **argv)
{
	int ret = 0;
    int mem_fd=0, rmem_fd=0;
    FILE *cmdline_fd=NULL;
	char *pcCmdline = NULL, *p=NULL;
	int mem_size = 0,rmem_start = 0, rmem_size = 0;
	char *retptr = NULL;
    unsigned char* log_head;
    int log_offset=0;
	pcCmdline = (char *)malloc(1024);
	if(pcCmdline == NULL){
		printf("malloc cmdline failed\n");
		return -1;
	}
	mem_fd	= open(MEM_DEV, O_RDWR | O_SYNC);
	rmem_fd	= open(RMEM_DEV, O_RDWR | O_SYNC);
	if(mem_fd <= 0 || rmem_fd <= 0) {
		printf("open %s %s failed\n", MEM_DEV, RMEM_DEV);
		return -1;
	}
#if 1
	cmdline_fd = fopen(CMD_LINE, "r");
	if(cmdline_fd == NULL) {
		perror("open cmdline failed\n");
		return -1;
	}
	fread(pcCmdline, 1024, 1, cmdline_fd);
	fclose(cmdline_fd);
	/*read kernel*/
	p = strstr(pcCmdline, "mem=");
	if (p == NULL) {
		printf("mem parse error\n");
		return -1;
	}
	mem_size = memparse(p + 4, &retptr);

	p = strstr(pcCmdline, "rmem=");
	if (p == NULL) {
		printf("rmem parse error\n");
		return -1;
	}
	rmem_size = memparse(p + 5, &retptr);
	if (*retptr == '@')
		rmem_start = memparse(retptr + 1, NULL);

	printf("mem_size=0x%x, rmem_start=0x%x rmem_size=0x%x\n", mem_size, rmem_start, rmem_size);
	free(pcCmdline);
#endif
	kmem_vaddr = (unsigned long)mmap(NULL, mem_size, PROT_READ | PROT_WRITE, MAP_SHARED, mem_fd, 0x0);
	if(kmem_vaddr <= 0) {
		printf("mem mmap failed\n");
		return -2;
	}
	rmem_vaddr = (unsigned long)mmap(NULL, rmem_size, PROT_READ | PROT_WRITE, MAP_SHARED, rmem_fd, rmem_start);
	if(rmem_vaddr <= 0) {
		printf("rmem mmap failed\n");
		return -2;
	}

    if (argc == 2) {
        int riscv_log_addr = strtoul(argv[1],0,16);
        if(riscv_log_addr == 0 || riscv_log_addr >= 256*1024*1024){
            return -3;
        }
		if(riscv_log_addr < mem_size){
			log_head = (unsigned char *)(kmem_vaddr+riscv_log_addr);
			printf("log in mem\n");
		}else if(riscv_log_addr >= rmem_start && riscv_log_addr <rmem_start+rmem_size){
			log_head = (unsigned char *)(rmem_vaddr+riscv_log_addr-rmem_start);
			printf("log in rmem\n");
		}else{
			printf("addr error\n");
			return -3;
		}
        printf("LOG_ADDR = 0x%X offset=0x%x\n", riscv_log_addr, riscv_log_addr-rmem_start);
    }else if(argc == 1){
		printf("LOG_ADDR = 0x%x\n", rmem_start+rmem_size-(128*1024));
        log_head = (unsigned char *)(rmem_vaddr+rmem_size-(128*1024));
    }else{
		printf("argc error = %d\n", argc);
        return -4;
    }

	while(1) {
		printf("%c", *(log_head + log_offset));
		fflush(stdout);

		log_offset += 1;

		if( log_offset >= (512 * 1024) || *(log_head + log_offset) == 0xff || *(log_head + log_offset) >= 0x7f || *(log_head + log_offset) < 0)
			break;
	}

	close(mem_fd);
	close(rmem_fd);
	return 0;
}
