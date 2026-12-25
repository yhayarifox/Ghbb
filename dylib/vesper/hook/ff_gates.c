// ff_gates.c — inline gates for Free Fire anti-cheat reporting calls.
//
// Each gate is a naked arm64 stub installed with hook()'s 16-byte thunk. The
// gate either returns immediately (blocked report) or replays the four
// overwritten prologue instructions and branches to original+16. No
// trampoline or rewritten code is needed beyond the 16 bytes hook() writes.
#include "ff_gates.h"
#include "hook.h"

#include <stdint.h>
#include <string.h>
#include <mach-o/dyld.h>

// Continuation addresses: base + RVA + 16, filled only after the original
// prologue words at the RVA match the expected constants. Hidden visibility
// lets the inline stubs use a direct adrp rather than a GOT load.
__attribute__((visibility("hidden"))) uintptr_t g_ff_cont_lobby = 0;
__attribute__((visibility("hidden"))) uintptr_t g_ff_cont_chat = 0;
__attribute__((visibility("hidden"))) uintptr_t g_ff_cont_svc_send = 0;
__attribute__((visibility("hidden"))) uintptr_t g_ff_cont_match_send = 0;
__attribute__((visibility("hidden"))) uintptr_t g_ff_cont_ffanti = 0;
__attribute__((visibility("hidden"))) uintptr_t g_ff_cont_filj = 0;
__attribute__((visibility("hidden"))) uintptr_t g_ff_cont_hfnk = 0;

extern void ff_gate_lobby(void);
extern void ff_gate_chat(void);
extern void ff_gate_svc_send(void);
extern void ff_gate_match_send(void);
extern void ff_gate_ffanti(void);
extern void ff_gate_filj(void);
extern void ff_gate_hfnk(void);

__asm__(
    ".text\n"

    ".p2align 2\n"
    ".globl _ff_gate_lobby\n"
    ".private_extern _ff_gate_lobby\n"
    "_ff_gate_lobby:\n"
    "cmp w1, #29\n"
    "b.ne .Lff_lobby_pass\n"
    "mov w0, #1\n"
    "ret\n"
    ".Lff_lobby_pass:\n"
    "sub sp, sp, #0xb0\n"
    "stp x28, x27, [sp, #0x50]\n"
    "stp x26, x25, [sp, #0x60]\n"
    "stp x24, x23, [sp, #0x70]\n"
    "adrp x16, _g_ff_cont_lobby@PAGE\n"
    "ldr x16, [x16, _g_ff_cont_lobby@PAGEOFF]\n"
    "br x16\n"

    ".p2align 2\n"
    ".globl _ff_gate_chat\n"
    ".private_extern _ff_gate_chat\n"
    "_ff_gate_chat:\n"
    "cmp w1, #29\n"
    "b.ne .Lff_chat_pass\n"
    "mov w0, #1\n"
    "ret\n"
    ".Lff_chat_pass:\n"
    "stp x24, x23, [sp, #-0x40]!\n"
    "stp x22, x21, [sp, #0x10]\n"
    "stp x20, x19, [sp, #0x20]\n"
    "stp x29, x30, [sp, #0x30]\n"
    "adrp x16, _g_ff_cont_chat@PAGE\n"
    "ldr x16, [x16, _g_ff_cont_chat@PAGEOFF]\n"
    "br x16\n"

    ".p2align 2\n"
    ".globl _ff_gate_svc_send\n"
    ".private_extern _ff_gate_svc_send\n"
    "_ff_gate_svc_send:\n"
    "cmp w1, #29\n"
    "b.ne .Lff_svc_send_pass\n"
    "mov w0, #1\n"
    "ret\n"
    ".Lff_svc_send_pass:\n"
    "stp x24, x23, [sp, #-0x40]!\n"
    "stp x22, x21, [sp, #0x10]\n"
    "stp x20, x19, [sp, #0x20]\n"
    "stp x29, x30, [sp, #0x30]\n"
    "adrp x16, _g_ff_cont_svc_send@PAGE\n"
    "ldr x16, [x16, _g_ff_cont_svc_send@PAGEOFF]\n"
    "br x16\n"

    ".p2align 2\n"
    ".globl _ff_gate_match_send\n"
    ".private_extern _ff_gate_match_send\n"
    "_ff_gate_match_send:\n"
    "cmp w1, #431\n"
    "b.eq .Lff_match_send_block\n"
    "cmp w1, #453\n"
    "b.ne .Lff_match_send_pass\n"
    ".Lff_match_send_block:\n"
    "mov w0, #1\n"
    "ret\n"
    ".Lff_match_send_pass:\n"
    "sub sp, sp, #0x90\n"
    "stp x28, x27, [sp, #0x30]\n"
    "stp x26, x25, [sp, #0x40]\n"
    "stp x24, x23, [sp, #0x50]\n"
    "adrp x16, _g_ff_cont_match_send@PAGE\n"
    "ldr x16, [x16, _g_ff_cont_match_send@PAGEOFF]\n"
    "br x16\n"

    ".p2align 2\n"
    ".globl _ff_gate_ffanti\n"
    ".private_extern _ff_gate_ffanti\n"
    "_ff_gate_ffanti:\n"
    "ret\n"

    ".p2align 2\n"
    ".globl _ff_gate_filj\n"
    ".private_extern _ff_gate_filj\n"
    "_ff_gate_filj:\n"
    "ret\n"

    ".p2align 2\n"
    ".globl _ff_gate_hfnk\n"
    ".private_extern _ff_gate_hfnk\n"
    "_ff_gate_hfnk:\n"
    "ret\n"
);

// Prologue words at each RVA in the pristine 1.135.1 UnityFramework.
static const uint32_t k_prologue_lobby[4] = {
    0xd102c3ffu, 0xa9056ffcu, 0xa90667fau, 0xa9075ff8u
};
static const uint32_t k_prologue_chat[4] = {
    0xa9bc5ff8u, 0xa90157f6u, 0xa9024ff4u, 0xa9037bfdu
};
static const uint32_t k_prologue_match[4] = {
    0xd10243ffu, 0xa9036ffcu, 0xa90467fau, 0xa9055ff8u
};
static const uint32_t k_prologue_ffanti[4] = {
    0xa9bd57f6u, 0xa9014ff4u, 0xa9027bfdu, 0x910083fdu
};

typedef struct {
    uint32_t rva;
    const uint32_t *prologue;
    uintptr_t *continuation;
    void *replacement;
} ff_gate_spec_t;

static const struct mach_header *find_unity_framework(void) {
    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const char *name = _dyld_get_image_name(i);
        if (!name) continue;
        if (strstr(name, "UnityFramework.framework/UnityFramework")) {
            return _dyld_get_image_header(i);
        }
    }
    return NULL;
}

void ff_gates_install(void) {
    static int installed_all = 0;
    if (installed_all) return;

    const struct mach_header *header = find_unity_framework();
    if (!header) return;

    // UnityFramework's __TEXT vmaddr is 0 in 1.135.1, so header + RVA is the
    // in-memory address of every gate site.
    uintptr_t base = (uintptr_t)header;
    ff_gate_spec_t specs[] = {
        { 0x16275DCu, k_prologue_lobby,  &g_ff_cont_lobby,      (void *)&ff_gate_lobby },
        { 0x1629A60u, k_prologue_chat,   &g_ff_cont_chat,       (void *)&ff_gate_chat },
        { 0x1627CECu, k_prologue_chat,   &g_ff_cont_svc_send,   (void *)&ff_gate_svc_send },
        { 0x71C54D8u, k_prologue_match,  &g_ff_cont_match_send, (void *)&ff_gate_match_send },
        { 0x15D0F40u, k_prologue_ffanti, &g_ff_cont_ffanti,     (void *)&ff_gate_ffanti },
        { 0x21F970Cu, k_prologue_ffanti, &g_ff_cont_filj,       (void *)&ff_gate_filj },
        { 0x210E0C4u, k_prologue_ffanti, &g_ff_cont_hfnk,       (void *)&ff_gate_hfnk },
    };
    const size_t spec_count = sizeof(specs) / sizeof(specs[0]);
    size_t installed = 0;

    for (size_t i = 0; i < spec_count; i++) {
        uintptr_t site = base + (uintptr_t)specs[i].rva;
        uint32_t words[4];
        memcpy(words, (const void *)site, sizeof(words));
        if (memcmp(words, specs[i].prologue, sizeof(words)) != 0) {
            continue;
        }
        *specs[i].continuation = site + 16;
        void *addresses[1] = { (void *)site };
        void *functions[1] = { specs[i].replacement };
        if (hook(addresses, functions, 1)) {
            installed++;
        } else {
            *specs[i].continuation = 0;
        }
    }

    if (installed == spec_count) installed_all = 1;
}
