//
//  LNTouchImageFactory.m
//  LNTouchVisualizer
//
//  Created by Joseph Blau on 12/2/17.
//  Copyright © 2017 conopsys. All rights reserved.
//

#import "LNTouchImageFactory.h"
#import <LNTouchVisualizer/LNTouchConfig.h>

#import "JTVShapePaths.h"

#import <math.h>

@implementation LNTouchImageFactory

+ (UIImage *)imageWithTouchConfig:(LNTouchConfig *)touchConfig {
    CGFloat side = touchConfig.radius * 2.0;
    if (!isfinite(side) || side <= 1.0) {
        return nil;
    }

    CGFloat borderWidth = touchConfig.borderWidth;
    if (!isfinite(borderWidth) || borderWidth < 0.0) {
        borderWidth = 0.0;
    }

    // 手型 / 五角星 / 双层环 / 吉祥物：走形状绘制，圆形系仍用原来的圆角矩形逻辑
    UIBezierPath *shapePath = JTVShapePath(touchConfig.shapeStyle, side, borderWidth);

    CGFloat cornerRadius = touchConfig.cornerRadius;
    BOOL shouldDrawCircle = (cornerRadius >= touchConfig.radius - 1e-2);

    UIBezierPath *clipPath = [UIBezierPath bezierPathWithRect:CGRectMake(0.0, 0.0, side, side)];

    UIGraphicsBeginImageContextWithOptions(clipPath.bounds.size, NO, 0);

    UIImage *fillImage = touchConfig.fillImage;
    [clipPath addClip];

    if (shapePath) {
        CGContextRef ctx = UIGraphicsGetCurrentContext();

        // 形状内部：填充色或图片
        CGContextSaveGState(ctx);
        [shapePath addClip];
        if (fillImage) {
            [fillImage drawInRect:clipPath.bounds];
        } else {
            [touchConfig.fillColor setFill];
            [shapePath fill];
        }
        CGContextRestoreGState(ctx);

        // 吉祥物：先挖空眼睛，再描边轮廓，最后画嘴与触须
        if (touchConfig.shapeStyle == JTVTouchShapeStyleMascot) {
            JTVDrawMascotDetails(touchConfig.shapeStyle, side, borderWidth,
                                 touchConfig.strokeColor, touchConfig.fillColor);
        }

        if (borderWidth > 0.0) {
            shapePath.lineWidth = borderWidth;
            shapePath.lineJoinStyle = kCGLineJoinRound;
            shapePath.lineCapStyle = kCGLineCapRound;
            [touchConfig.strokeColor setStroke];
            [shapePath stroke];
        }
    } else {
        if (fillImage) {
            [fillImage drawInRect:clipPath.bounds];
        }

        UIBezierPath *drawPath;
        if (shouldDrawCircle) {
            CGPoint center = CGPointMake(touchConfig.radius, touchConfig.radius);
            drawPath = [UIBezierPath bezierPathWithArcCenter:center
                                                      radius:touchConfig.radius - borderWidth / 2.0
                                                  startAngle:0
                                                    endAngle:2 * M_PI
                                                   clockwise:YES];
        } else {
            CGRect rect = CGRectMake(borderWidth / 2.0,
                                     borderWidth / 2.0,
                                     side - borderWidth,
                                     side - borderWidth);
            if (cornerRadius > 1e-2) {
                drawPath = [UIBezierPath bezierPathWithRoundedRect:rect cornerRadius:cornerRadius];
            } else {
                drawPath = [UIBezierPath bezierPathWithRect:rect];
            }
        }

        drawPath.lineWidth = borderWidth;

        [touchConfig.fillColor setFill];
        [touchConfig.strokeColor setStroke];

        [drawPath fill];
        [drawPath stroke];
    }

    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    return image;
}

@end
