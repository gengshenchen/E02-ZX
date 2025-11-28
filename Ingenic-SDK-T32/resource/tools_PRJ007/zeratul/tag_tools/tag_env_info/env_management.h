#ifndef __ENV_MANAGEMENT_H__
#define __ENV_MANAGEMENT_H__

int cmdline_init_env(void);
int cmdline_init_cmd(void);
int cmdline_exit_env(void);
int cmdline_update_env(void);
int cmdline_update_cmd(void);
int cmdline_get_env(char *token, char *param, char *result);
int cmdline_get_cmd(void);
int cmdline_set_env(char *token, char *param, char *value);

#endif

