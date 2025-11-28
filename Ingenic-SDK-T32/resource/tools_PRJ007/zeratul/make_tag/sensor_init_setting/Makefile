CC:=gcc
CFLAGS := -Wall $(INC_PATH)
OBJ_DIR := .
PLATFORM = PRJ007
SENSOR_CONFIGS := $(shell awk '/^\#define CONFIG_SENSOR[0-9]*/ {print $$3}' ../config.h | sort)
OBJS := $(foreach config, $(SENSOR_CONFIGS), $(PLATFORM)_$(config)_init)
SRCS := $(OBJS:%=%.c)
BINS := $(OBJS:%=%.bin)

all: $(OBJS)

$(OBJS):$(PLATFORM)_%: $(PLATFORM)_%.c
	$(CC) $(CFLAGS) -o $@ $<
	./$@ $@.bin
	rm -rf $@

print-val:
	@echo "$(SENSOR_CONFIGS)"
	@echo "$(OBJS)"
	@echo "$(SRCS)"
clean:
	rm -rf $(SENSOR_CONFIGS) $(OBJS) $(BINS)
.PHONY: all clean

