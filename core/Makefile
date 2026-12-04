CC = ia16-elf-gcc
CFLAGS = -march=v30 -Os -ffreestanding -fno-common -fno-zero-initialized-in-bss -mno-callee-assume-ss-data-segment -Wall -Wextra

ui_scope.bin: ui_scope_v53.S ui_scope.c ui_scope.h ui_scope_v53.ld
	$(CC) $(CFLAGS) -c ui_scope_v53.S -o ui_scope_v53.o
	$(CC) $(CFLAGS) -c ui_scope.c -o ui_scope.o
	ia16-elf-ld -T ui_scope_v53.ld -o $@ ui_scope_v53.o ui_scope.o

clean:
	rm -f *.o ui_scope.bin
