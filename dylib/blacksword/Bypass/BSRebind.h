#ifndef BS_REBIND_H
#define BS_REBIND_H

#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    const char *symbol;
    void *replacement;
    void **original;
} BSBinding;

/* Rebinds lazy and non-lazy symbol pointers in every loaded image whose
 * segment protections allow it. Returns the number of patched slots. */
int bs_rebind_symbols(BSBinding *bindings, int count);

#ifdef __cplusplus
}
#endif

#endif
