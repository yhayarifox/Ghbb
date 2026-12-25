#include <stdint.h>
#include <stdbool.h>
#include "online_cfg.h"

// Linked so Hooks.h's getOffsetByName() has a real online_cfg_get() instead of
// a dynamic-lookup slot that binds to NULL and jumps to page 0 (BUG-028).
// No runtime override source is wired: the table is always empty and every
// lookup falls back to the hardcoded 1.135.1 RVAs in Helper/Hooks.h.

uint64_t online_cfg_get(const char *name) {
    (void)name;
    return 0;
}

bool online_cfg_init(void) {
    return false;
}
