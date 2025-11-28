#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "env_management.h"

static void usage(char *exec)
{
	printf("Version: %s %s T32 V1.0\n", __DATE__, __TIME__);
	printf("Usage:\n");
	printf("  %s [options] token param value\n", exec);
	printf("\n");
	printf("supported options:\n");
	printf("  --set set env info\n");
	printf("  --get get env info\n");
	printf("\n");
	printf("\n");
}

int main(int argc, char **argv)
{
	int ret = 0;
	char value[1024] = "";

	if(!((argc == 3) || (argc == 4) || (argc == 5))) {
		usage(argv[0]);
		return -1;
	}

	ret = cmdline_init_env();
	if(ret < 0) {
		printf("ENV Init Failed\n");
		return -1;
	}
        #if 0
	if((argc == 3) && (strcmp(argv[1], "--get") == 0 ) && (strcmp(argv[2], "cmd") == 0)) {
			ret = cmdline_init_cmd();
			ret = cmdline_get_cmd();
	}else if((argc == 3) && (strcmp(argv[1], "--set") == 0 ) && (strcmp(argv[2], "cmd") == 0)) {
			ret = cmdline_update_cmd();
	}
	#endif

	if((argc == 4) && (strcmp(argv[1], "--get") == 0)) {
		ret = cmdline_get_env(argv[2], argv[3], value);
		if(ret < 0) {
			printf("ENV get info failed, token:%s, param:%s\n", argv[2], argv[3]);
			/*
			 *return -1;
			 */
		}

		printf("Token=%s Param=%s Value=%s\n", argv[2], argv[3], value);
	} else if((argc == 5) && (strcmp(argv[1], "--set") == 0)) {
		ret = cmdline_set_env(argv[2], argv[3], argv[4]);
		if(ret < 0) {
			printf("ENV set info failed, token:%s, param:%s value:%s\n", argv[2], argv[3], argv[4]);
			return -1;
		}

		ret = cmdline_update_env();
		if(ret < 0) {
			printf("ENV Update Failed\n");
			return -1;
		}
	}
        else if(argc == 3)
	{
		if((argc == 3) && (strcmp(argv[1], "--get") == 0 ) && (strcmp(argv[2], "cmd") == 0)) {
                        ret = cmdline_init_cmd();
                        ret = cmdline_get_cmd();
        	}else if((argc == 3) && (strcmp(argv[1], "--set") == 0 ) && (strcmp(argv[2], "cmd") == 0)) {
                        ret = cmdline_update_cmd();
       	 	}

	}	
	else {
		usage(argv[0]);
		return -1;
	}

	cmdline_exit_env();

	return 0;
}
