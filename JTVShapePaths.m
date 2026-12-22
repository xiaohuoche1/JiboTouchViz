#import "JTVShapePaths.h"

#import <math.h>

static inline CGFloat JTVSane(CGFloat v, CGFloat fallback) {
    if (!isfinite(v) || v <= 1.0) {
        return fallback;
    }
    return v;
}

/// 归一化坐标 → 画布坐标（含描边内缩）
static inline CGPoint JTVPoint(CGFloat side, CGFloat inset, CGFloat nx, CGFloat ny) {
    CGFloat usable = side - inset * 2.0;
    if (!isfinite(usable) || usable <= 0.0) {
        usable = side * 0.5;
    }
    return CGPointMake(inset + usable * nx, inset + usable * ny);
}

static UIBezierPath *JTVPathDoubleRing(CGFloat side, CGFloat inset) {
    CGFloat usable = side - inset * 2.0;
    CGFloat outerR = usable / 2.0;
    CGFloat innerR = outerR * 0.56;
    CGPoint c = CGPointMake(side / 2.0, side / 2.0);

    UIBezierPath *path = [UIBezierPath bezierPathWithArcCenter:c
                                                       radius:outerR
                                                   startAngle:0
                                                     endAngle:(CGFloat)(M_PI * 2.0)
                                                    clockwise:YES];
    [path appendPath:[UIBezierPath bezierPathWithArcCenter:c
                                                    radius:innerR
                                                startAngle:0
                                                  endAngle:(CGFloat)(M_PI * 2.0)
                                                 clockwise:YES]];
    path.usesEvenOddFillRule = YES;
    return path;
}

static UIBezierPath *JTVPathHand(CGFloat side, CGFloat inset) {
    UIBezierPath *p = [UIBezierPath bezierPath];

    // 从掌心左下起笔
    [p moveToPoint:JTVPoint(side, inset, 0.26, 0.90)];
    [p addLineToPoint:JTVPoint(side, inset, 0.26, 0.64)];

    // 拇指（左侧外突）
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.10, 0.54)
              controlPoint:JTVPoint(side, inset, 0.12, 0.66)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.14, 0.42)
              controlPoint:JTVPoint(side, inset, 0.03, 0.45)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.30, 0.52)
              controlPoint:JTVPoint(side, inset, 0.24, 0.44)];

    // 食指
    [p addLineToPoint:JTVPoint(side, inset, 0.31, 0.22)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.40, 0.20)
              controlPoint:JTVPoint(side, inset, 0.35, 0.13)];
    [p addLineToPoint:JTVPoint(side, inset, 0.41, 0.50)];

    // 中指
    [p addLineToPoint:JTVPoint(side, inset, 0.44, 0.14)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.53, 0.13)
              controlPoint:JTVPoint(side, inset, 0.485, 0.06)];
    [p addLineToPoint:JTVPoint(side, inset, 0.54, 0.50)];

    // 无名指
    [p addLineToPoint:JTVPoint(side, inset, 0.57, 0.17)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.66, 0.16)
              controlPoint:JTVPoint(side, inset, 0.615, 0.09)];
    [p addLineToPoint:JTVPoint(side, inset, 0.67, 0.52)];

    // 小指
    [p addLineToPoint:JTVPoint(side, inset, 0.70, 0.26)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.78, 0.26)
              controlPoint:JTVPoint(side, inset, 0.74, 0.19)];
    [p addLineToPoint:JTVPoint(side, inset, 0.78, 0.62)];

    // 掌根右下收口
    [p addLineToPoint:JTVPoint(side, inset, 0.78, 0.82)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.62, 0.92)
              controlPoint:JTVPoint(side, inset, 0.76, 0.92)];
    [p addQuadCurveToPoint:JTVPoint(side, inset, 0.26, 0.90)
              controlPoint:JTVPoint(side, inset, 0.44, 0.94)];
    [p closePath];
    return p;
}

static UIBezierPath *JTVPathStar(CGFloat side, CGFloat inset) {
    CGFloat usable = side - inset * 2.0;
    CGFloat R = usable / 2.0;
    CGFloat r = R * 0.42;
    CGPoint c = CGPointMake(side / 2.0, side / 2.0 + R * 0.04);
    UIBezierPath *p = [UIBezierPath bezierPath];
    for (NSInteger i = 0; i < 10; i++) {
        CGFloat radius = (i % 2 == 0) ? R : r;
        CGFloat angle = (CGFloat)(-M_PI / 2.0 + i * M_PI / 5.0);
        CGPoint pt = CGPointMake(c.x + radius * cos(angle), c.y + radius * sin(angle));
        if (i == 0) {
            [p moveToPoint:pt];
        } else {
            [p addLineToPoint:pt];
        }
    }
    [p closePath];
    return p;
}

static UIBezierPath *JTVPathMascotFace(CGFloat side, CGFloat inset) {
    CGFloat usable = side - inset * 2.0;
    CGFloat R = usable / 2.0 * 0.84;
    CGPoint c = CGPointMake(side / 2.0, side / 2.0 + R * 0.06);
    return [UIBezierPath bezierPathWithArcCenter:c
                                          radius:R
                                      startAngle:0
                                        endAngle:(CGFloat)(M_PI * 2.0)
                                       clockwise:YES];
}

UIBezierPath *JTVShapePath(NSInteger style, CGFloat size, CGFloat borderWidth) {
    CGFloat side = JTVSane(size, 0.0);
    if (side <= 1.0 || style <= JTVTouchShapeStyleRound || style > JTVTouchShapeStyleMascot) {
        return nil;
    }
    CGFloat inset = fmax(0.0, fmin(borderWidth, side * 0.2)) / 2.0 + 0.5;

    switch (style) {
        case JTVTouchShapeStyleDoubleRing:
            return JTVPathDoubleRing(side, inset);
        case JTVTouchShapeStyleHand:
            return JTVPathHand(side, inset);
        case JTVTouchShapeStyleStar:
            return JTVPathStar(side, inset);
        case JTVTouchShapeStyleMascot:
            return JTVPathMascotFace(side, inset);
        default:
            return nil;
    }
}

void JTVDrawMascotDetails(NSInteger style, CGFloat size, CGFloat borderWidth,
                          UIColor *strokeColor, UIColor *fillColor) {
    if (style != JTVTouchShapeStyleMascot) {
        return;
    }
    CGFloat side = JTVSane(size, 0.0);
    if (side <= 1.0) {
        return;
    }
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    if (!ctx) {
        return;
    }
    CGFloat inset = fmax(0.0, fmin(borderWidth, side * 0.2)) / 2.0 + 0.5;
    CGFloat usable = side - inset * 2.0;
    CGFloat R = usable / 2.0 * 0.84;
    CGPoint c = CGPointMake(side / 2.0, side / 2.0 + R * 0.06);
    CGFloat lineW = fmax(1.0, fmin(borderWidth, side * 0.12) * 0.8);

    // 眼睛：挖空，透出壁纸
    CGContextSaveGState(ctx);
    CGContextSetBlendMode(ctx, kCGBlendModeClear);
    CGFloat eyeR = R * 0.17;
    for (NSInteger i = 0; i < 2; i++) {
        CGFloat dx = (i == 0) ? -R * 0.30 : R * 0.30;
        CGRect eye = CGRectMake(c.x + dx - eyeR, c.y - R * 0.20 - eyeR, eyeR * 2.0, eyeR * 2.0);
        CGContextFillEllipseInRect(ctx, eye);
    }
    CGContextRestoreGState(ctx);

    // 微笑
    [strokeColor setStroke];
    UIBezierPath *mouth = [UIBezierPath bezierPathWithArcCenter:CGPointMake(c.x, c.y + R * 0.12)
                                                         radius:R * 0.40
                                                     startAngle:(CGFloat)(M_PI * 0.18)
                                                       endAngle:(CGFloat)(M_PI * 0.82)
                                                      clockwise:YES];
    mouth.lineWidth = lineW;
    mouth.lineCapStyle = kCGLineCapRound;
    [mouth stroke];

    // 触须 + 顶端小球
    for (NSInteger i = 0; i < 2; i++) {
        CGFloat sign = (i == 0) ? -1.0 : 1.0;
        CGPoint base = CGPointMake(c.x + sign * R * 0.34, c.y - R * 0.70);
        CGPoint tip = CGPointMake(c.x + sign * R * 0.52, c.y - R * 0.96);
        UIBezierPath *stalk = [UIBezierPath bezierPath];
        [stalk moveToPoint:base];
        [stalk addQuadCurveToPoint:tip
                      controlPoint:CGPointMake(c.x + sign * R * 0.50, c.y - R * 0.86)];
        stalk.lineWidth = lineW * 0.7;
        stalk.lineCapStyle = kCGLineCapRound;
        [strokeColor setStroke];
        [stalk stroke];

        CGFloat bulbR = fmax(0.8, R * 0.09);
        UIBezierPath *bulb = [UIBezierPath bezierPathWithArcCenter:tip
                                                           radius:bulbR
                                                       startAngle:0
                                                         endAngle:(CGFloat)(M_PI * 2.0)
                                                        clockwise:YES];
        [fillColor setFill];
        [bulb fill];
        [strokeColor setStroke];
        bulb.lineWidth = fmax(0.8, lineW * 0.6);
        [bulb stroke];
    }
}
