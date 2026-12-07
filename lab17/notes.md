# Laboratory Work 17 Notes: Threads Share Memory, and Race (Linux)
**Course:** Operating Systems  
**Institution:** Universitatea Tehnică a Moldovei (FCIM / FAF)  
**Author:** Poiata Calin (gr. FAF-243)  
**Instructor:** Patricia Reițman  
**Date:** Autumn Semester 2026  

---

## Part 1. Shared and Racing (`fire.c` — 2 Threads)

### Execution Runs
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

### Observe Questions & Answers

1. **Thread 2 prints a non-zero counter at the start. What does that prove about the memory of the two threads?**
   - It proves that both threads belong to the same process and **share the exact same virtual address space** (specifically the `.bss`/global data segment where `long counter` resides). Unlike separate processes created via `fork()`, threads do not receive private copy-on-write memory copies; writes performed by Thread 1 to `counter` are immediately visible to Thread 2 without any IPC or kernel copying.

2. **Why is the final counter less than 2000000, and different each run? Explain with the three steps of `counter++`.**
   - At the machine-instruction level (verified via `objdump -d fire`), `counter++` is **not atomic**; it compiles into three separate steps:
     1. **Read (Load):** Copy `counter` from shared memory into a CPU register (`mov 0x2e89(%rip), %rax`).
     2. **Add:** Increment the private register by 1 (`add $0x1, %rax`).
     3. **Write (Store):** Write the register value back to `counter` in memory (`mov %rax, 0x2e7e(%rip)`).
   - **Why less than 2000000:** When two threads execute concurrently, Thread 1 and Thread 2 can both read the same value (e.g., `100`) before either writes back. Both compute `101` in their own registers and both store `101` to `counter`. Two increments occurred, but `counter` only increased by 1—one update is permanently lost.
   - **Why different each run:** OS thread scheduling, preemption points, core placement, and CPU cache-coherency timing are non-deterministic across executions, so the number and timing of overlapping read-add-write windows change on every run.

---

## Part 2. Make It Worse, Then Think (`fire.c` — 4 Threads)

### Execution Runs
After adding two more threads (`c` and `d`, expected `4 * N = 4000000`):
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

### Scaling & Proposed Fix
- **Does the loss get bigger?** Yes, dramatically:
  - With **2 threads** (expected `2,000,000`), lost updates averaged ~722,000 (~36.1% lost).
  - With **4 threads** (expected `4,000,000`), lost updates jumped to ~2,624,000 (~65.6% lost).
  - With four threads racing on multiple cores, up to four threads read the same stale `counter` value simultaneously and overwrite one another's stores, causing a much higher collision rate.
- **Proposed fix (on paper):** Protect `counter++` with a mutual exclusion lock (`pthread_mutex_t`) so that only one thread at a time can execute the read-add-write sequence (`pthread_mutex_lock(&lock); counter++; pthread_mutex_unlock(&lock);`), or replace `counter` with an atomic variable (`_Atomic long`) so the increment executes as a single indivisible hardware `lock add` instruction.

### Observe Question & Answer

3. **In one sentence: what single idea would stop the lost updates? (You build it next week.)**
   - **Mutual exclusion** (enforced by a lock/mutex around the critical section, or an atomic hardware instruction) ensures that only one thread at a time can read, increment, and write back `counter`, preventing overlapping updates.
