// Menu+Checkbox.h
#import "Menu.h"

@interface Menu (Checkbox)

- (UIView *)makeCheckboxRowWithTitle:(NSString *)title
                           toggleKey:(NSInteger)toggleKey
                           initialOn:(BOOL)on;

- (UIView *)makeStatusRowWithTitle:(NSString *)title detail:(NSString *)detail;

void MoniteAddGoldShimmerBorder(UIView *view);

@end
