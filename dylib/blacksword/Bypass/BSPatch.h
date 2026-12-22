#ifndef BS_PATCH_H
#define BS_PATCH_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Rewrites the first instruction at UnityFramework+offset with `ret`
 * (enable) or restores the original bytes (disable). Memory only. */
bool bs_patch_ret(uint64_t offset, bool enable);

#ifdef __cplusplus
}
#endif

#endif
