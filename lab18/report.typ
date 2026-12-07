#set document(
  title: "Laboratory Work 18: Track B: Build a User-Level Thread Switch (xv6)",
  author: "Poiata Calin",
)

#set page(
  paper: "a4",
  margin: (top: 2.5cm, bottom: 2.2cm, left: 2.5cm, right: 2.5cm),
  footer: context {
    let page-num = counter(page).get().first()
    if page-num > 0 {
      align(center)[
        #text(size: 10pt, font: "New Computer Modern")[#str(page-num)]
      ]
    }
  }
)

#set text(
  font: "New Computer Modern",
  size: 10.5pt,
  lang: "en",
)

#set par(
  justify: true,
  leading: 0.62em,
)

// Heading customization
#show heading.where(level: 1): it => block(
  above: 1.4em,
  below: 0.7em,
  text(size: 12.5pt, weight: "bold", it.body)
)

#show heading.where(level: 2): it => block(
  above: 1.1em,
  below: 0.5em,
  text(size: 11pt, weight: "bold", it.body)
)

#show heading.where(level: 3): it => block(
  above: 0.9em,
  below: 0.4em,
  text(size: 10.5pt, weight: "bold", it.body)
)

// Code block styling
#show raw: it => {
  if it.block {
    block(
      width: 100%,
      fill: rgb("#fafafa"),
      inset: (x: 9pt, y: 7pt),
      radius: 3pt,
      stroke: 0.4pt + rgb("#e0e0e0"),
      [
        #set text(font: "JetBrainsMono NF", size: 8pt, fill: rgb("#111827"))
        #set par(leading: 0.4em, justify: false)
        #it
      ]
    )
  } else {
    box(
      fill: rgb("#f3f4f6"),
      inset: (x: 3pt, y: 1pt),
      radius: 2pt,
      baseline: 0pt,
      text(font: "JetBrainsMono NF", size: 8pt, fill: rgb("#111827"))[#it]
    )
  }
}

// -------------------------------------------------------------
// Title Page
// -------------------------------------------------------------
#align(center)[
  #v(2cm)
  #text(size: 14pt, weight: "medium")[
    Ministerul Educației și Cercetării al Republicii Moldova\
    Universitatea Tehnică a Moldovei\
    Facultatea Calculatoare, Informatică și Microelectronică\
    Departamentul Ingineria Software și Automatică
  ]

  #v(5cm)

  #text(size: 15pt, weight: "regular")[Laboratory Work 18:]

  #v(0.3cm)

  #text(size: 13pt, weight: "regular")[Track B: Build a User-Level Thread Switch (xv6)]

  #v(5.5cm)
]

#grid(
  columns: (1fr, 1fr),
  align: (left, right),
  [
    #text(size: 11pt)[
      Elaborated:\
      Poiata Calin\
      \
      Verified:\
      Patricia Reițman\
      \
    ]
  ],
  [
    #text(size: 11pt)[
      gr. FAF-243
    ]
  ]
)

#v(2.5cm)
#align(center)[
  #text(size: 11pt)[Chișinău – 2026]
]

#pagebreak()

// -------------------------------------------------------------
// Table of Contents
// -------------------------------------------------------------
#v(1cm)
#outline(
  title: [Table of Contents],
  indent: auto,
  depth: 2,
)

#pagebreak()

// Reset page counter for main content
#counter(page).update(1)

// -------------------------------------------------------------
// Environment & Toolchain
// -------------------------------------------------------------
= Environment & Toolchain

- *Operating System Kernel:* xv6-riscv (MIT teaching operating system, 64-bit RISC-V)
- *Host Machine:* Arch Linux x86_64, Linux Kernel 7.3.6-arch1-1
- *Emulator:* QEMU emulator version 11.1.3 (`qemu-system-riscv64`, simulated 3-core SMP: `CPUS=3`)
- *Cross-Compiler:* `riscv64-linux-gnu-gcc` (GCC 16.2.1)
- *Linker & Binary Utilities:* GNU binutils for RISC-V 64-bit (`riscv64-linux-gnu-ld`, `objdump`)
- *Document Processor:* Typst 0.15.1 (`typst`)

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Purpose of the Laboratory Work
// -------------------------------------------------------------
= Purpose of the Laboratory Work

1. Construct a cooperative user-level threading library (`uthread`) inside xv6 without modifying a single line of kernel code.
2. Mirror the xv6 kernel's `swtch()` mechanism in user space by defining a 14-register `struct context` (`ra`, `sp`, `s0`–`s11`) and per-thread 8192-byte stacks aligned to 16 bytes.
3. Implement `thread_create()` to bootstrap new execution contexts by pointing `ra` at the thread entry function and `sp` at the top of the thread's private stack.
4. Implement `thread_switch()` in RISC-V 64-bit assembly to atomically save outgoing callee-saved registers and restore incoming callee-saved registers before returning via `ret`.
5. Validate cooperative round-robin multiplexing across three concurrent user threads (`thread_a`, `thread_b`, `thread_c`) inside QEMU.

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Part 1: The Switch
// -------------------------------------------------------------
= Part 1: The Switch

== 1. Thread Context and Scheduler (`user/uthread.c`)

Each user thread receives a dedicated `struct context` holding the 14 RISC-V callee-saved registers (`uint64`) and an 8192-byte 16-byte-aligned stack:

```c
/* the registers a thread must keep across a switch (callee-saved) */
struct context {
  uint64 ra;
  uint64 sp;

  // callee-saved
  uint64 s0;
  uint64 s1;
  uint64 s2;
  uint64 s3;
  uint64 s4;
  uint64 s5;
  uint64 s6;
  uint64 s7;
  uint64 s8;
  uint64 s9;
  uint64 s10;
  uint64 s11;
};

struct thread {
  struct context ctx;                                  /* saved registers */
  char stack[STACK_SIZE] __attribute__((aligned(16))); /* the thread's own stack */
  int state;                                           /* FREE, RUNNING, RUNNABLE */
};
```

=== 1.1 Context Initialization (`thread_create`)
Because RISC-V stacks grow downward from high addresses toward low addresses, `sp` must point to the *end* (`t->stack + STACK_SIZE`) of the stack buffer, and `ra` must hold the entry address `func` so the very first `ret` from `thread_switch()` enters `func()` directly:

```c
void
thread_create(void (*func)())
{
  struct thread *t;

  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
    if (t->state == FREE) break;
  }
  t->state = RUNNABLE;
  t->ctx.ra = (uint64)func;
  t->ctx.sp = (uint64)(t->stack + STACK_SIZE);
}
```

=== 1.2 Round-Robin Dispatch (`thread_schedule`)
When switching from `current_thread` to `next_thread`, the scheduler marks `next_thread` as `RUNNING`, preserves the outgoing pointer `t`, updates `current_thread`, and calls `thread_switch`:

```c
  if (current_thread != next_thread) {         /* switch threads?  */
    next_thread->state = RUNNING;
    t = current_thread;
    current_thread = next_thread;
    thread_switch(&t->ctx, &next_thread->ctx);
  }
```

=== 1.3 Peer Threads (`thread_a`, `thread_b`, `thread_c`)
Each thread sets its started flag (`a_started`, `b_started`, `c_started`), yields until both peer threads have started, counts from `0` to `99` yielding after every print, prints its final counter (`100`), marks itself `FREE`, and calls `thread_schedule()`.

== 2. Assembly Context Switch (`user/uthread_switch.S`)

Modeled directly after `kernel/swtch.S`, `thread_switch(struct context *old, struct context *new)` stores the 14 callee-saved registers at 8-byte offsets from `a0` (`&old->ctx`) and restores the 14 callee-saved registers from `a1` (`&new->ctx`):

```asm
	.text

	.globl thread_switch
thread_switch:
	sd ra, 0(a0)
	sd sp, 8(a0)
	sd s0, 16(a0)
	sd s1, 24(a0)
	sd s2, 32(a0)
	sd s3, 40(a0)
	sd s4, 48(a0)
	sd s5, 56(a0)
	sd s6, 64(a0)
	sd s7, 72(a0)
	sd s8, 80(a0)
	sd s9, 88(a0)
	sd s10, 96(a0)
	sd s11, 104(a0)

	ld ra, 0(a1)
	ld sp, 8(a1)
	ld s0, 16(a1)
	ld s1, 24(a1)
	ld s2, 32(a1)
	ld s3, 40(a1)
	ld s4, 48(a1)
	ld s5, 56(a1)
	ld s6, 64(a1)
	ld s7, 72(a1)
	ld s8, 80(a1)
	ld s9, 88(a1)
	ld s10, 96(a1)
	ld s11, 104(a1)

	ret				/* return to ra */
```

== 3. Build Integration (`Makefile`)

We add `$U/_uthread\` to `UPROGS` and append the explicit link rule combining `uthread.o`, `uthread_switch.o`, and `$(ULIB)`:

```makefile
$U/_uthread: $U/uthread.o $U/uthread_switch.o $(ULIB) $U/user.ld
	$(LD) $(LDFLAGS) -T $U/user.ld -o $U/_uthread $U/uthread.o $U/uthread_switch.o $(ULIB)
	$(OBJDUMP) -S $U/_uthread > $U/uthread.asm
```

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Part 2: Run It
// -------------------------------------------------------------
= Part 2: Run It

== 1. Compilation & QEMU Execution

Building the kernel and disk image produces zero warnings under `-Wall -Werror`:

```bash
$ make kernel/kernel fs.img
...
riscv64-linux-gnu-gcc -Wall -Werror ... -c -o user/uthread.o user/uthread.c
riscv64-linux-gnu-gcc    -c -o user/uthread_switch.o user/uthread_switch.S
riscv64-linux-gnu-ld -z max-page-size=4096 -T user/user.ld -o user/_uthread user/uthread.o user/uthread_switch.o user/ulib.o user/usys.o user/printf.o user/umalloc.o
riscv64-linux-gnu-objdump -S user/_uthread > user/uthread.asm
mkfs/mkfs fs.img README ... user/_uthread
```

Booting xv6 in QEMU and running `uthread`:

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

All three threads interleave in deterministic round-robin order (`c -> a -> b`) for 100 iterations each, print `exit after 100`, and exit cleanly once `thread_schedule()` detects no remaining `RUNNABLE` threads.

== 2. Observe Question & Answer

#block(
  fill: rgb("#f8fafc"),
  stroke: 0.5pt + rgb("#cbd5e1"),
  inset: 10pt,
  radius: 4pt,
  [
    *What exactly does `thread_switch` save and load? Why is `ra` the register that makes execution continue in the other thread?*

    `thread_switch(struct context *old, struct context *new)` saves the *14 RISC-V callee-saved registers*—`ra` (return address), `sp` (stack pointer), and `s0`–`s11`—from the CPU into `old` (`0(a0)` through `104(a0)`), and loads the incoming thread's saved values for those same 14 registers from `new` (`0(a1)` through `104(a1)`). Caller-saved registers (`t0`–`t6`, `a0`–`a7`) are already preserved on the caller's stack by the C compiler according to the RISC-V ABI.

    In RISC-V, `ret` is the instruction `jalr x0, 0(ra)`, which sets the program counter `pc` to the value currently in `ra`. Because `thread_switch` replaced `ra` with the incoming thread's saved `ra` (and `sp` with the incoming thread's stack pointer), `ret` does not return to the outgoing thread; instead, control transfers either back into the incoming thread's prior call site inside `thread_schedule()` (resuming right after `thread_switch()`) or, on a thread's initial dispatch, directly to `func` as configured in `thread_create()`.
  ]
)

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Comparative Analysis: Kernel vs User-Level Thread Switch
// -------------------------------------------------------------
= Comparative Analysis: Kernel `swtch` vs. User `thread_switch`

#table(
  columns: (1.3fr, 2fr, 2fr),
  stroke: 0.4pt + rgb("#cbd5e1"),
  fill: (col, row) => if row == 0 { rgb("#f1f5f9") } else { none },
  align: (left, left, left),
  table.header(
    [*Aspect*],
    [*Kernel Context Switch (`kernel/swtch.S`)*],
    [*User-Level Switch (`user/uthread_switch.S`)*],
  ),
  [*Execution Privilege*],
  [Supervisor mode (`S-mode`), invoked by kernel scheduler across processes.],
  [User mode (`U-mode`), invoked cooperatively within a single process.],

  [*Saved Registers*],
  [14 callee-saved registers (`ra`, `sp`, `s0`–`s11`) in `struct context`.],
  [Identical 14 callee-saved registers (`ra`, `sp`, `s0`–`s11`) in `struct context`.],

  [*Scheduling Model*],
  [Preemptive (timer interrupts trap to kernel) and voluntary (`yield`/`sleep`).],
  [Purely cooperative (`thread_yield()` must be called explicitly).],

  [*Address Space*],
  [Switches page tables (`satp`) between isolated process address spaces.],
  [Shares a single process page table; all threads share globals and heap.],

  [*Switch Overhead*],
  [Requires trap/syscall entry, kernel lock acquisition, and scheduler round-trip.],
  [Pure user-space function call (~30 instructions); zero kernel involvement.],
)

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Conclusion
// -------------------------------------------------------------
= Conclusion

Laboratory Work 18 demonstrated how lightweight cooperative multithreading works under the hood in RISC-V:

1. *Zero Kernel Changes:* A complete multi-threaded runtime (`uthread`) operates purely in user space using standard memory and stack allocation inside one xv6 process.
2. *ABI-Driven Context Switching:* Saving and restoring only the 14 callee-saved registers (`ra`, `sp`, `s0`–`s11`) is sufficient to suspend and resume arbitrary C call stacks across threads.
3. *Control & Stack Transfer:* Bootstrapping `t->ctx.ra = (uint64)func` and `t->ctx.sp = (uint64)(t->stack + STACK_SIZE)` allows `ret` in `thread_switch()` to launch new threads seamlessly and multiplex all three threads cleanly across 100 rounds.
