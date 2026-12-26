#ifndef GUEST_RESET_H
#define GUEST_RESET_H

#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

// GUEST_RESET=1 build only: one-shot auto wipe, no-op when the marker is set.
void bs_guest_reset_start(void);

// In-menu "Reset Guest" control: always runs, ignores the one-shot marker.
void bs_guest_reset_manual(void);

#ifdef __cplusplus
}
#endif

#endif
