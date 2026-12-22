#import <Foundation/Foundation.h>
#import <mach/mach.h>
#import <mach-o/dyld.h>

#include <string.h>

#include "BSPatch.h"

#define BS_PATCH_SLOTS 8

static struct {
    uint64_t offset;
    uint32_t original;
    bool saved;
} g_slots[BS_PATCH_SLOTS];

static void *bs_patch_ufw_base(void) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, "UnityFramework")) {
            return (void *)_dyld_get_image_header(i);
        }
    }
    return NULL;
}

static int slot_for(uint64_t offset, bool create) {
    int free_slot = -1;
    for (int i = 0; i < BS_PATCH_SLOTS; i++) {
        if (g_slots[i].saved && g_slots[i].offset == offset) return i;
        if (!g_slots[i].saved && free_slot < 0) free_slot = i;
    }
    if (!create) return -1;
    if (free_slot < 0) return -1;
    g_slots[free_slot].offset = offset;
    g_slots[free_slot].saved = false;
    return free_slot;
}

bool bs_patch_ret(uint64_t offset, bool enable) {
    void *base = bs_patch_ufw_base();
    if (!base) return false;

    uintptr_t target = (uintptr_t)base + (uintptr_t)offset;
    int slot = slot_for(offset, enable);
    if (slot < 0) return false;

    if (enable && g_slots[slot].saved) return true;
    if (!enable && !g_slots[slot].saved) return true;

    uintptr_t page = target & ~(uintptr_t)(PAGE_SIZE - 1);
    size_t span = (target + sizeof(uint32_t)) - page;
    kern_return_t kr = vm_protect(mach_task_self(), page, span, false,
                                  VM_PROT_READ | VM_PROT_WRITE | VM_PROT_EXECUTE);
    if (kr != KERN_SUCCESS) {
        NSLog(@"[blacksword] vm_protect failed for %#llx: %d", offset, kr);
        return false;
    }

    uint32_t *insn = (uint32_t *)target;
    if (enable) {
        g_slots[slot].original = *insn;
        g_slots[slot].saved = true;
        *insn = 0xD65F03C0u; /* ret */
    } else {
        *insn = g_slots[slot].original;
        g_slots[slot].saved = false;
    }
    __builtin___clear_cache((char *)target, (char *)(target + sizeof(uint32_t)));
    return true;
}
