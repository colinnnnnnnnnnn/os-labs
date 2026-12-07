# Laboratory Work 18 Notes: Build a User-Level Thread Switch (xv6)
**Course:** Operating Systems  
**Institution:** Universitatea Tehnică a Moldovei (FCIM / FAF)  
**Author:** Poiata Calin (gr. FAF-243)  
**Instructor:** Patricia Reițman  
**Date:** Autumn Semester 2026  

---

## Part 1. The Switch

### Edits Summary
1. `user/uthread.c`:
   - Completed `struct context` with the 14 RISC-V 64-bit (`uint64`) callee-saved registers: `ra`, `sp`, and `s0`–`s11`.
   - Completed `thread_schedule()`: marked `next_thread->state = RUNNING`, saved the outgoing thread pointer `t = current_thread`, updated `current_thread = next_thread`, and invoked `thread_switch(&t->ctx, &next_thread->ctx)`.
   - Completed `thread_create(void (*func)())`: initialized `t->ctx.ra = (uint64)func` (entry point on first switch) and `t->ctx.sp = (uint64)(t->stack + STACK_SIZE)` (top of the thread's 16-byte-aligned 8192-byte private stack, since stacks grow downward).
   - Implemented `thread_b` and `thread_c` mirroring `thread_a`, each signaling its started flag, yielding until both peer threads have started, counting `0..99` with `thread_yield()`, printing its exit count, marking `current_thread->state = FREE`, and calling `thread_schedule()`.
2. `user/uthread_switch.S`:
   - Implemented `thread_switch(struct context *old, struct context *new)` in RISC-V assembly: stores `ra`, `sp`, `s0`–`s11` to offsets `0(a0)`–`104(a0)`, loads `ra`, `sp`, `s0`–`s11` from offsets `0(a1)`–`104(a1)`, and executes `ret`.
3. `Makefile`:
   - Added `$U/_uthread\` to `UPROGS`.
   - Added the link/disassembly rule for `$U/_uthread` depending on `$U/uthread.o`, `$U/uthread_switch.o`, `$(ULIB)`, and `$U/user.ld`.

---

## Part 2. Run It

### Build & Execution Output
```bash
$ make kernel/kernel fs.img
...
riscv64-linux-gnu-gcc ... -c -o user/uthread.o user/uthread.c
riscv64-linux-gnu-gcc    -c -o user/uthread_switch.o user/uthread_switch.S
riscv64-linux-gnu-ld -z max-page-size=4096 -T user/user.ld -o user/_uthread user/uthread.o user/uthread_switch.o user/ulib.o user/usys.o user/printf.o user/umalloc.o
riscv64-linux-gnu-objdump -S user/_uthread > user/uthread.asm
mkfs/mkfs fs.img README ... user/_uthread
```

Running `uthread` inside xv6 on QEMU:
```bash
$ uthread
thread_a started
thread_b started
thread_c started
thread_c 0
thread_a 0
thread_b 0
thread_c 1
thread_a 1
thread_b 1
thread_c 2
thread_a 2
thread_b 2
...
thread_c 99
thread_a 99
thread_b 99
thread_c: exit after 100
thread_a: exit after 100
thread_b: exit after 100
thread_schedule: no runnable threads
```

Verification:
- No kernel files were modified; all thread scheduling and context switching occur entirely in user space inside a single xv6 process.
- All three threads started, synchronized on `a_started`, `b_started`, `c_started`, alternated cleanly in round-robin order from `0` to `99`, printed `exit after 100`, and terminated cleanly when no runnable threads remained.

---

## Observe Question & Answer

### What exactly does `thread_switch` save and load? Why is `ra` the register that makes execution continue in the other thread?
- **What `thread_switch` saves and loads:** `thread_switch(struct context *old, struct context *new)` saves the **14 RISC-V callee-saved registers**—`ra` (return address), `sp` (stack pointer), and `s0`–`s11` (saved registers)—of the outgoing thread into `old` (`0(a0)` through `104(a0)` at 8-byte strides), and then loads those exact same 14 registers of the incoming thread from `new` (`0(a1)` through `104(a1)`). Caller-saved registers (`t0`–`t6`, `a0`–`a7`) do not need to be saved explicitly because, under the RISC-V calling convention, the compiler already saves any live caller-saved values on the calling thread's stack before issuing the function call to `thread_switch()`.
- **Why `ra` makes execution continue in the other thread:** In RISC-V, the `ret` pseudo-instruction at the end of `thread_switch` is `jalr x0, 0(ra)`—it sets the program counter (`pc`) to the address stored in `ra`. Because `thread_switch` overwrote `ra` with the incoming thread's saved `ra` (and switched `sp` to the incoming thread's stack), `ret` does **not** return to the thread that called `thread_switch`; instead, it jumps either to the instruction immediately after `thread_switch()` inside the incoming thread's prior call to `thread_schedule()` (resuming where that thread last yielded) or, on a thread's very first run, directly to `func` (which `thread_create()` wrote into `t->ctx.ra`).
