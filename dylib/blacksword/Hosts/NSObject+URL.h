#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSObject (URL)

// Method li ghadi t-block hosts men ba3d login/lobby
+ (void)registerBlockedHosts;

// Method li t3ayet men ba3d ma tdkhl l-lobby
+ (void)onEnterLobby;

@end

NS_ASSUME_NONNULL_END
