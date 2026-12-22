#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 检测同一进程里是否已经加载了原版 Touch-Viz（com.82flex.touchvis）。
/// 两版都通过 method_exchangeImplementations 交换 -[UIWindow sendEvent:]，
/// 同时加载会把交换后的实现互相指向自己，造成无限递归、SpringBoard 栈溢出。
FOUNDATION_EXPORT BOOL JTVOriginalTouchVizLoaded(void);

NS_ASSUME_NONNULL_END
