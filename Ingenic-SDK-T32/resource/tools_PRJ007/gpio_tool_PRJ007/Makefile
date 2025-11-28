
Target = gpiotool
cp_path = ~/shared/

#CC = mips-linux-uclibc-gnu-gcc
CC = mips-linux-gnu-gcc

sources_file = $(wildcard *.c)
object_file = $(patsubst %.c,%.o,$(sources_file))
include_file = $(wildcard *.h)


LDFLAG += -muclibc
# LIBS = -lpthread
CCFLAGS += -Wall #-static #-g

$(Target) : $(object_file)
	$(CC) $^ $(CCFLAGS) $(LDFLAG) ${LIBS} -o $@

%.o : %.c $(include_file)
	$(CC) -c $< -o $@ $(LDFLAG)

.PHONY:clean cleanall cp

clean:
	-rm -rf *.o

cleanall:
	-rm -rf *.o $(Target)

cp:
	cp ./$(Target) $(cp_path)
