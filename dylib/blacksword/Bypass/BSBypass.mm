#import <Foundation/Foundation.h>

#include "BSBypass.h"
#include "BSAntiDebug.h"
#include "BSHooks.h"
#include "BSPaths.h"

static int g_file_hooks = 0;
static int g_antidebug_hooks = 0;

void bs_bypass_install(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        @autoreleasepool {
            bs_paths_init();
            g_file_hooks = bs_install_file_hooks();
            g_antidebug_hooks = bs_install_antidebug();
            NSLog(@"[blacksword] bypass installed: file=%d antidetect=%d", g_file_hooks, g_antidebug_hooks);
        }
    });
}

const char *bs_bypass_state(void) {
    return (g_file_hooks >= 0 && g_antidebug_hooks >= 0) ? "ready" : "disabled";
}

__attribute__((constructor(101)))
static void bs_bypass_ctor(void) {
    bs_bypass_install();
}
