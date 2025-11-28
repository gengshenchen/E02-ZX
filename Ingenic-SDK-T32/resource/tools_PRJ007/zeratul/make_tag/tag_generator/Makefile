HOST_CC = gcc
HOST_CFLAGS = -O2 -Wall

CROSS_CC = mips-linux-gnu-gcc
CROSS_STRIP = mips-linux-gnu-strip
CROSS_CFLAGS = -O2 -Wall -muclibc
CROSS_LDFLAG = -muclibc
PROGS = tag_generator_PRJ007 tag_generator_PRJ007_host get_fwinfo get_fwinfo_host

all: $(PROGS)

tag_generator_PRJ007: tag_generator_PRJ007.cross.o
	$(CROSS_CC) $(CROSS_LDFLAG) -o $@ $^
	$(CROSS_STRIP) $@

tag_generator_PRJ007_host: tag_generator_PRJ007.host.o
	$(HOST_CC) $(HOST_LDFLAG) -o $@ $^

get_fwinfo: get_fwinfo.cross.o
	$(CROSS_CC) $(CROSS_LDFLAG) -o $@ $^
	$(CROSS_STRIP) $@

get_fwinfo_host: get_fwinfo.host.o
	$(HOST_CC) $(HOST_LDFLAG) -o $@ $^

%.host.o:%.c
	$(HOST_CC) -c $(HOST_CFLAGS) $< -o $@

%.cross.o:%.c
	$(CROSS_CC) -c $(CROSS_CFLAGS) $< -o $@

clean:
	rm -f *.o *~

distclean: clean
	rm -f $(PROGS)
