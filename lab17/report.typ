#set document(
  title: "Laboratory Work 17: Track A: Threads Share Memory, and Race (Linux)",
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

  #text(size: 15pt, weight: "regular")[Laboratory Work 17:]

  #v(0.3cm)

  #text(size: 13pt, weight: "regular")[Track A: Threads Share Memory, and Race (Linux)]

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

- *Host Operating System:* Linux (Arch Linux x86_64, Kernel 7.3.6-arch1-1)
- *Host Shell:* GNU bash, version 5.3.20(1)-release (`x86_64-pc-linux-gnu`)
- *Host Compiler:* GNU GCC 16.2.1 (`gcc -Wall -Wextra -pthread`)
- *Concurrency Runtime:* POSIX Threads (`libpthread`)
- *Binary Inspection:* GNU `objdump` (x86_64 disassembly)
- *Document Processor:* Typst 0.15.1 (`typst`)

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Purpose of the Laboratory Work
// -------------------------------------------------------------
= Purpose of the Laboratory Work

1. Observe directly that multiple POSIX threads within a single Linux process share the exact same virtual address space (global data segment), allowing modifications made by one thread to become immediately visible to another.
2. Demonstrate how an apparently single-statement operation (`counter++`) decomposes at the CPU level into a non-atomic three-step read-modify-write sequence (`mov`, `add`, `mov`).
3. Measure lost updates caused by unsynchronized concurrent writes under two threads (`expected: 2000000`) and observe the non-deterministic nature of thread scheduling across multiple runs.
4. Scale concurrency from two threads to four threads (`expected: 4000000`) and analyze how increased contention amplifies both absolute and percentage update loss.
5. Propose a principled synchronization mechanism (mutual exclusion / atomic operations) to eliminate data races without sacrificing correctness.

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Part 1: Shared and Racing (2 Threads)
// -------------------------------------------------------------
= Part 1: Shared and Racing

== 1. Two-Thread Implementation (`fire.c`)

We begin with two threads (`a` and `b`) spawned inside a single process, each reading the initial value of the shared global variable `long counter = 0;` and incrementing it $N = 1,000,000$ times without any synchronization primitive:

```c
/* fire.c - two threads of one process share the same memory.
 * Both add to the same counter, a million times each, WITHOUT a lock.
 * Build: gcc -Wall -Wextra -pthread -o fire fire.c   Run: ./fire
 */
#include <stdio.h>
#include <pthread.h>

#define N 1000000
long counter = 0;         /* one variable, shared by both threads */

void *work(void *arg) {
    long id = (long)arg;
    printf("thread %ld sees counter = %ld\n", id, counter);
    for (int i = 0; i < N; i++)
        counter++;        /* NOT atomic: read, add, write */
    return NULL;
}

int main(void) {
    pthread_t a, b;
    pthread_create(&a, NULL, work, (void *)1);
    pthread_create(&b, NULL, work, (void *)2);
    pthread_join(a, NULL);
    pthread_join(b, NULL);
    printf("expected: %d\n", 2 * N);
    printf("counter:  %ld  (lost updates: the race)\n", counter);
    return 0;
}
```

== 2. Execution Runs (2 Threads)

Compiling without optimization (`-O0` default) and running `./fire` four consecutive times yields:

```bash
$ gcc -Wall -Wextra -pthread -o fire fire.c
$ ./fire
thread 2 sees counter = 0
thread 1 sees counter = 0
expected: 2000000
counter:  1274603  (lost updates: the race)

$ ./fire
thread 1 sees counter = 0
thread 2 sees counter = 0
expected: 2000000
counter:  1253109  (lost updates: the race)

$ ./fire
thread 2 sees counter = 0
thread 1 sees counter = 0
expected: 2000000
counter:  1248535  (lost updates: the race)

$ ./fire
thread 1 sees counter = 0
thread 2 sees counter = 4459
expected: 2000000
counter:  1334480  (lost updates: the race)
```

In Run 4, Thread 1 started its increment loop before Thread 2 executed its `printf()`, causing Thread 2 to observe `counter = 4459` immediately on startup. Across all four runs, roughly 33%–38% of updates were lost.

== 3. Disassembly of `counter++`

Inspecting the compiled machine code of `work()` via `objdump -d fire` reveals why `counter++` races:

```asm
11a8:  48 8b 05 89 2e 00 00    mov    0x2e89(%rip),%rax   # 4038 <counter> (1. Read)
11af:  48 83 c0 01             add    $0x1,%rax           #                  (2. Add)
11b3:  48 89 05 7e 2e 00 00    mov    %rax,0x2e7e(%rip)   # 4038 <counter> (3. Write)
```

Each iteration performs three discrete memory/ALU operations rather than a single indivisible instruction.

== 4. Observe Questions & Answers (Part 1)

#block(
  fill: rgb("#f8fafc"),
  stroke: 0.5pt + rgb("#cbd5e1"),
  inset: 10pt,
  radius: 4pt,
  [
    *1. Thread 2 prints a non-zero counter at the start. What does that prove about the memory of the two threads?*
    It proves that both threads operate inside the same process and *share the exact same virtual address space* (specifically the global `.bss` segment where `counter` lives). Unlike child processes created with `fork()`, threads do not get isolated copy-on-write memory; any write performed by Thread 1 to `counter` is instantaneously visible to Thread 2 in shared memory.

    *2. Why is the final counter less than 2000000, and different each run? Explain with the three steps of `counter++`.*
    `counter++` executes as three separate machine steps: *(1) Read* `counter` from memory into register `%rax`, *(2) Add* `1` to `%rax`, and *(3) Write* `%rax` back to `counter`. When two threads run concurrently, Thread 2 can execute Step 1 (reading e.g. `100`) before Thread 1 executes Step 3. Both compute `101` in their private CPU registers and both overwrite `counter` with `101`, permanently losing one increment. Because OS scheduling, thread startup latency, CPU core assignment, and hardware cache-coherency interleavings are non-deterministic, the exact number of overlapping read-add-write windows differs on every run.
  ]
)

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Part 2: Make It Worse, Then Think (4 Threads)
// -------------------------------------------------------------
= Part 2: Make It Worse, Then Think

== 1. Scaling to Four Threads (`fire.c`)

We extend `fire.c` by spawning four concurrent threads (`a`, `b`, `c`, `d`), increasing the expected total to $4 times 1,000,000 = 4,000,000$:

```c
int main(void) {
    pthread_t a, b, c, d;
    pthread_create(&a, NULL, work, (void *)1);
    pthread_create(&b, NULL, work, (void *)2);
    pthread_create(&c, NULL, work, (void *)3);
    pthread_create(&d, NULL, work, (void *)4);
    pthread_join(a, NULL);
    pthread_join(b, NULL);
    pthread_join(c, NULL);
    pthread_join(d, NULL);
    printf("expected: %d\n", 4 * N);
    printf("counter:  %ld  (lost updates: the race)\n", counter);
    return 0;
}
```

== 2. Execution Runs (4 Threads)

```bash
$ make
gcc -Wall -Wextra -pthread -o fire fire.c
$ ./fire
thread 1 sees counter = 0
thread 3 sees counter = 1420
thread 2 sees counter = 0
thread 4 sees counter = 8247
expected: 4000000
counter:  1429631  (lost updates: the race)

$ ./fire
thread 1 sees counter = 0
thread 2 sees counter = 2960
thread 3 sees counter = 8544
thread 4 sees counter = 10426
expected: 4000000
counter:  1223003  (lost updates: the race)

$ ./fire
thread 1 sees counter = 0
thread 2 sees counter = 0
thread 3 sees counter = 0
thread 4 sees counter = 4105
expected: 4000000
counter:  1310452  (lost updates: the race)

$ ./fire
thread 2 sees counter = 0
thread 1 sees counter = 0
thread 4 sees counter = 6679
thread 3 sees counter = 0
expected: 4000000
counter:  1542520  (lost updates: the race)
```

== 3. Quantitative Scaling Comparison

#table(
  columns: (1.2fr, 1.2fr, 1.4fr, 1.4fr, 1.2fr),
  stroke: 0.4pt + rgb("#cbd5e1"),
  fill: (col, row) => if row == 0 { rgb("#f1f5f9") } else { none },
  align: (left, right, right, right, right),
  table.header(
    [*Configuration*],
    [*Expected*],
    [*Observed Range*],
    [*Average Lost*],
    [*Loss Rate*],
  ),
  [2 Threads (`a, b`)],
  [`2,000,000`],
  [`1,248,535 – 1,334,480`],
  [`~722,318`],
  [`~36.1%`],

  [4 Threads (`a, b, c, d`)],
  [`4,000,000`],
  [`1,223,003 – 1,542,520`],
  [`~2,623,599`],
  [`~65.6%`],
)

*Does the loss get bigger?* Yes, substantially. Even though the expected total doubled from 2 million to 4 million, the observed final `counter` stayed near 1.2–1.5 million. Up to four threads now simultaneously load the same stale value of `counter` and overwrite each other's increments, pushing the loss rate from ~36.1% to ~65.6%.

== 4. Proposed Fix (On Paper) & Observe Question (Part 2)

To make `counter++` safe on paper, the increment must be placed inside a *critical section* guarded by a POSIX mutex (`pthread_mutex_t`):

```c
pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
...
pthread_mutex_lock(&lock);
counter++;
pthread_mutex_unlock(&lock);
```

Alternatively, declaring `counter` as `_Atomic long counter = 0;` causes the compiler to emit a single hardware-atomic `lock addq $1, counter(%rip)` instruction, eliminating interleaved read-modify-write steps.

#block(
  fill: rgb("#f8fafc"),
  stroke: 0.5pt + rgb("#cbd5e1"),
  inset: 10pt,
  radius: 4pt,
  [
    *3. In one sentence: what single idea would stop the lost updates? (You build it next week.)*
    *Mutual exclusion*—enforced with a lock (mutex) around the read-add-write critical section or an atomic CPU instruction—ensures that only one thread at a time can read, increment, and write back `counter`, eliminating lost updates.
  ]
)

#v(0.3cm)
#line(length: 100%, stroke: 0.5pt + rgb("#cbd5e1"))
#v(0.3cm)

// -------------------------------------------------------------
// Conclusion
// -------------------------------------------------------------
= Conclusion

Laboratory Work 17 demonstrated both the power and the hazard of shared-memory multithreading in Linux:

1. *Shared Address Space:* Observing Thread 2 print non-zero initial values written by Thread 1 confirmed that POSIX threads within one process share the same virtual memory space with zero kernel copying overhead.
2. *Non-Atomic Increments:* Disassembly and execution verified that `counter++` breaks into three CPU steps (`mov`, `add`, `mov`), causing overlapping threads to overwrite each other's updates and yield non-deterministic totals below `2000000`.
3. *Contention Scaling:* Doubling the thread count from 2 to 4 increased lost updates from ~36.1% to ~65.6%, demonstrating why synchronization primitives (mutual exclusion locks or hardware atomics) are mandatory whenever threads mutate shared state.
