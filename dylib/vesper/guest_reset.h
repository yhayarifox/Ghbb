#ifndef GUEST_RESET_H
#define GUEST_RESET_H

#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

// Only linked into the GUEST_RESET=1 build. No-op when the one-shot marker is
// already set in NSUserDefaults.
void bs_guest_reset_start(void);

#ifdef __cplusplus
}
#endif

#endif
