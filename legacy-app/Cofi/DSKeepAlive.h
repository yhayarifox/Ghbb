//
//  DSKeepAlive.h
//  BlackSword
//

#import <Foundation/Foundation.h>

void ds_keepalive_apply_enabled(BOOL enabled);
BOOL ds_keepalive_is_running(void);

// Volume up/down toggles renew.ghostPos while the keep-alive audio session runs.
void ds_volume_bind_install(void);
