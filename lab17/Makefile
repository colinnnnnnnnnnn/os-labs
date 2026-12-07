CC = gcc
CFLAGS = -Wall -Wextra -pthread

PROGS = fire

all: $(PROGS)

fire: fire.c
	$(CC) $(CFLAGS) -o fire fire.c

clean:
	rm -f $(PROGS)

.PHONY: all clean
