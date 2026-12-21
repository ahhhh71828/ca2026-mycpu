// SPDX-License-Identifier: MIT
// T3 Q3: the counters around a function of my own, measured as perf does: event
// n on mhpmcounter<n + 2>, all counters frozen with mcountinhibit, zeroed,
// released for the call and frozen again. The function is Euclid's algorithm,
// one remu per step, on two consecutive Fibonacci numbers, which take the most
// steps for their size: 44 here.
//
// The call is measured twice. Measurement A freezes the counters and then reads
// mcycle. Measurement B moves the final csrw mcountinhibit one instruction
// later, after the read of mcycle. Both freezes and reads are in one asm
// statement each, so the compiler cannot put anything between them.
//
// The counts depend on the core and are printed on perf: lines; the other lines
// hold on every core from T3 on.
//
// Class privileged: the machine-mode counters and mcountinhibit.

#include <mmio.h>
#include <stdint.h>
#include <stdio.h>

#define ZICSR_ON ".option push\n.option arch, +zicsr\n"
#define ZICSR_OFF "\n.option pop"

#define CSRR(csr)                                                         \
    ({                                                                    \
        uint32_t v_;                                                      \
        __asm__ volatile(ZICSR_ON "csrr %0, " #csr ZICSR_OFF : "=r"(v_)); \
        v_;                                                               \
    })
#define CSRW(csr, v) \
    __asm__ volatile(ZICSR_ON "csrw " #csr ", %0" ZICSR_OFF : : "r"(v))

#define INHIBIT_ALL 0x7fdu  // CY, IR, HPM3..HPM10

// F(46) and F(45), read at run time so that the compiler cannot fold the call.
static volatile uint32_t in_a = 1836311903u, in_b = 1134903170u;

__attribute__((noipa)) static uint32_t gcd(uint32_t a, uint32_t b)
{
    while (b != 0) {
        uint32_t t = a % b;
        a = b;
        b = t;
    }
    return a;
}

static void setup(void)
{
    CSRW(mcountinhibit, INHIBIT_ALL);
    CSRW(mhpmevent3, HPM_EVENT_DIVIDER_BUSY);
    CSRW(mhpmevent4, HPM_EVENT_TAKEN_BRANCH);
    CSRW(mhpmevent5, HPM_EVENT_TRAP_TAKEN);
    CSRW(mhpmevent6, HPM_EVENT_LOAD_USE_STALL);
    CSRW(mhpmevent7, HPM_EVENT_FLUSH_BUBBLE);
    CSRW(mhpmevent8, HPM_EVENT_INSTRUCTION_WAIT);
    CSRW(mhpmevent9, HPM_EVENT_DATA_WAIT);
    CSRW(mhpmevent10, HPM_EVENT_OTHER);
    CSRW(mcycle, 0);
    CSRW(minstret, 0);
    CSRW(mhpmcounter3, 0);
    CSRW(mhpmcounter4, 0);
    CSRW(mhpmcounter5, 0);
    CSRW(mhpmcounter6, 0);
    CSRW(mhpmcounter7, 0);
    CSRW(mhpmcounter8, 0);
    CSRW(mhpmcounter9, 0);
    CSRW(mhpmcounter10, 0);
}

// Reads the counters other than mcycle (frozen) into c[1..9], prints all and
// checks the partition identity.
static int report(char name, uint32_t *c)
{
    c[1] = CSRR(minstret);
    c[2] = CSRR(mhpmcounter3);
    c[3] = CSRR(mhpmcounter4);
    c[4] = CSRR(mhpmcounter5);
    c[5] = CSRR(mhpmcounter6);
    c[6] = CSRR(mhpmcounter7);
    c[7] = CSRR(mhpmcounter8);
    c[8] = CSRR(mhpmcounter9);
    c[9] = CSRR(mhpmcounter10);
    printf("perf: %c mcycle %u minstret %u\n", name, (unsigned) c[0],
           (unsigned) c[1]);
    printf("perf: %c events", name);
    for (int e = 1; e <= 8; e++)
        printf(" %u", (unsigned) c[e + 1]);
    printf("\n");
    uint32_t partition = c[2] + c[5] + c[6] + c[7] + c[8] + c[9];
    int exact = c[0] - c[1] == partition;
    printf("%c: mcycle - minstret %s the sum of events 1, 4, 5, 6, 7, 8\n",
           name, exact ? "equals" : "differs from");
    return exact;
}

int main(void)
{
    uint32_t c[10], r;
    uint32_t a = in_a, b = in_b;

    // A: freeze, then read mcycle
    setup();
    CSRW(mcountinhibit, 0);
    r = gcd(a, b);
    __asm__ volatile(ZICSR_ON
                     "csrw mcountinhibit, %1\n\tcsrr %0, mcycle" ZICSR_OFF
                     : "=r"(c[0])
                     : "r"(INHIBIT_ALL));
    printf("gcd: %u\n", (unsigned) r);
    int exact_a = report('A', c);

    // B: the final csrw one instruction later, after the read of mcycle
    setup();
    CSRW(mcountinhibit, 0);
    r = gcd(a, b);
    __asm__ volatile(ZICSR_ON
                     "csrr %0, mcycle\n\tcsrw mcountinhibit, %1" ZICSR_OFF
                     : "=&r"(c[0])
                     : "r"(INHIBIT_ALL));
    printf("gcd: %u\n", (unsigned) r);
    report('B', c);

    CSRW(mcountinhibit, 0);
    return exact_a ? 0 : 1;
}
