#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, JTVTouchShapeStyle) {
    JTVTouchShapeStyleRound = 0,
    JTVTouchShapeStyleDoubleRing = 1,
    JTVTouchShapeStyleHand = 2,
    JTVTouchShapeStyleStar = 3,
    JTVTouchShapeStyleMascot = 4,
};

/// 触摸指示器的外形路径。style 为圆形系时返回 nil，交给原有圆角逻辑处理。
/// size 为绘制边长（半径 × 2），borderWidth 用于内缩，保证描边不被裁掉。
FOUNDATION_EXPORT UIBezierPath *_Nullable JTVShapePath(NSInteger style, CGFloat size, CGFloat borderWidth);

/// 吉祥物的五官与触须（眼睛为挖空、嘴为描边），需在图片上下文里调用。
FOUNDATION_EXPORT void JTVDrawMascotDetails(NSInteger style, CGFloat size, CGFloat borderWidth,
                                            UIColor *strokeColor, UIColor *fillColor);

NS_ASSUME_NONNULL_END
