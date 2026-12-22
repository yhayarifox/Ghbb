#ifndef BS_BYPASS_H
#define BS_BYPASS_H

#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Installs the snapshot redirect and the anti-detection layers. Safe to call
 * more than once; only the first call does work. */
void bs_bypass_install(void);

/* "ready", "extracting" or "disabled" for the menu status row. */
const char *bs_bypass_state(void);

#ifdef __cplusplus
}
#endif

#endif
