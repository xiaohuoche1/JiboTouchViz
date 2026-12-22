import SwiftUI

// MARK: - 品牌色

enum TVZBrand {
    /// 极光青：主强调色
    static let aqua = Color(red: 0.0 / 255.0, green: 209.0 / 255.0, blue: 255.0 / 255.0)
    /// 荧光翠：渐变收尾色
    static let teal = Color(red: 23.0 / 255.0, green: 230.0 / 255.0, blue: 168.0 / 255.0)
    /// 暖金沙：点缀色
    static let gold = Color(red: 255.0 / 255.0, green: 193.0 / 255.0, blue: 92.0 / 255.0)
    /// 深墨底：品牌卡背景
    static let ink = Color(red: 7.0 / 255.0, green: 16.0 / 255.0, blue: 24.0 / 255.0)
    static let inkLift = Color(red: 14.0 / 255.0, green: 34.0 / 255.0, blue: 51.0 / 255.0)

    static let gradient = LinearGradient(
        colors: [aqua, teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let softGradient = LinearGradient(
        colors: [aqua.opacity(0.18), teal.opacity(0.10)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - 分区标题

struct TVZSectionHeader: View {
    let title: String
    let systemImage: String

    init(_ title: String, systemImage: String) {
        self.title = title
        self.systemImage = systemImage
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: self.systemImage)
                .font(.system(size: 11, weight: .bold))
            Text(self.title)
                .font(.system(size: 13, weight: .semibold))
                .textCase(nil)
        }
        .foregroundColor(TVZBrand.aqua)
    }
}

// MARK: - 触摸预览

struct TVZTouchDotPreview: View {
    var fillColor: Color
    var borderColor: Color
    var fillSize: Double
    var borderWidth: Double
    var cornerRadius: Double
    var overallOpacity: Double
    var fillImage: UIImage?
    var shapeStyle: Int = 0

    @State var pulsing = false
    @State var pressed = false

    private var dotSize: CGFloat { CGFloat(max(8.0, fillSize)) }
    private var clampedRadius: CGFloat { CGFloat(min(max(0.0, cornerRadius), fillSize / 2.0)) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(borderColor.opacity(0.45), lineWidth: 1.5)
                .frame(width: dotSize * 2.1, height: dotSize * 2.1)
                .scaleEffect(pulsing ? 1.0 : 0.55)
                .opacity(pulsing ? 0.0 : 0.7)

            dot
                .scaleEffect(pressed ? 1.12 : 1.0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) {
                pulsing = true
            }
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                pressed = true
            }
        }
    }

    private var dot: some View {
        ZStack {
            if shapeStyle > 0 && shapeStyle <= 4 {
                shapedDot
            } else {
                if let fillImage = fillImage {
                    Image(uiImage: fillImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: dotSize, height: dotSize)
                } else {
                    RoundedRectangle(cornerRadius: clampedRadius, style: .continuous)
                        .fill(fillColor)
                        .frame(width: dotSize, height: dotSize)
                }

                if borderWidth > 0 {
                    RoundedRectangle(cornerRadius: clampedRadius, style: .continuous)
                        .stroke(borderColor, lineWidth: CGFloat(borderWidth))
                        .frame(width: dotSize, height: dotSize)
                }
            }
        }
        .opacity(min(max(overallOpacity, 0.0), 1.0))
        .shadow(color: borderColor.opacity(0.35), radius: 8, x: 0, y: 4)
    }

    private var shapedDot: some View {
        let shape = TVZTouchShapePath(style: shapeStyle)
        let lw = CGFloat(max(0.0, borderWidth))
        return ZStack {
            if let fillImage = fillImage {
                Image(uiImage: fillImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: dotSize, height: dotSize)
                    .mask(shape)
            } else if shapeStyle == 1 {
                shape.fill(fillColor, style: FillStyle(eoFill: true))
                    .frame(width: dotSize, height: dotSize)
            } else {
                shape.fill(fillColor)
                    .frame(width: dotSize, height: dotSize)
            }

            if shapeStyle == 4 {
                TVZMaskotDetails(size: dotSize,
                                 borderColor: borderColor,
                                 borderWidth: max(1.0, lw))
                    .frame(width: dotSize, height: dotSize)
                    .compositingGroup()
            }

            if lw > 0 {
                shape.stroke(borderColor, style: StrokeStyle(lineWidth: lw, lineJoin: .round, lineCap: .round))
                    .frame(width: dotSize, height: dotSize)
            }
        }
    }
}

// MARK: - 触摸形状

/// 与 dylib 侧 JTVShapePaths 保持同一套归一化坐标
struct TVZTouchShapePath: Shape {
    var style: Int

    private func pt(_ rect: CGRect, _ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: rect.minX + rect.width * x, y: rect.minY + rect.height * y)
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        switch style {
        case 1:
            let c = CGPoint(x: rect.midX, y: rect.midY)
            let outer = min(rect.width, rect.height) / 2.0
            p.addArc(center: c, radius: outer, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)
            p.addArc(center: c, radius: outer * 0.56, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: true)

        case 2:
            p.move(to: pt(rect, 0.26, 0.90))
            p.addLine(to: pt(rect, 0.26, 0.64))
            p.addQuadCurve(to: pt(rect, 0.10, 0.54), control: pt(rect, 0.12, 0.66))
            p.addQuadCurve(to: pt(rect, 0.14, 0.42), control: pt(rect, 0.03, 0.45))
            p.addQuadCurve(to: pt(rect, 0.30, 0.52), control: pt(rect, 0.24, 0.44))
            p.addLine(to: pt(rect, 0.31, 0.22))
            p.addQuadCurve(to: pt(rect, 0.40, 0.20), control: pt(rect, 0.35, 0.13))
            p.addLine(to: pt(rect, 0.41, 0.50))
            p.addLine(to: pt(rect, 0.44, 0.14))
            p.addQuadCurve(to: pt(rect, 0.53, 0.13), control: pt(rect, 0.485, 0.06))
            p.addLine(to: pt(rect, 0.54, 0.50))
            p.addLine(to: pt(rect, 0.57, 0.17))
            p.addQuadCurve(to: pt(rect, 0.66, 0.16), control: pt(rect, 0.615, 0.09))
            p.addLine(to: pt(rect, 0.67, 0.52))
            p.addLine(to: pt(rect, 0.70, 0.26))
            p.addQuadCurve(to: pt(rect, 0.78, 0.26), control: pt(rect, 0.74, 0.19))
            p.addLine(to: pt(rect, 0.78, 0.62))
            p.addLine(to: pt(rect, 0.78, 0.82))
            p.addQuadCurve(to: pt(rect, 0.62, 0.92), control: pt(rect, 0.76, 0.92))
            p.addQuadCurve(to: pt(rect, 0.26, 0.90), control: pt(rect, 0.44, 0.94))
            p.closeSubpath()

        case 3:
            let c = pt(rect, 0.5, 0.52)
            let R = min(rect.width, rect.height) / 2.0
            for i in 0..<10 {
                let radius = (i % 2 == 0) ? R : R * 0.42
                let angle = -Double.pi / 2.0 + Double(i) * Double.pi / 5.0
                let point = CGPoint(x: c.x + CGFloat(cos(angle)) * radius,
                                    y: c.y + CGFloat(sin(angle)) * radius)
                if i == 0 { p.move(to: point) } else { p.addLine(to: point) }
            }
            p.closeSubpath()

        case 4:
            let R = min(rect.width, rect.height) / 2.0 * 0.84
            let c = CGPoint(x: rect.midX, y: rect.midY + R * 0.06)
            p.addArc(center: c, radius: R, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)

        default:
            p.addRoundedRect(in: rect, cornerSize: CGSize(width: rect.width / 2.0, height: rect.width / 2.0))
        }
        return p
    }
}

/// 吉祥物五官（预览用）：眼睛、微笑、触须
struct TVZMaskotDetails: View {
    var size: CGFloat
    var borderColor: Color
    var borderWidth: CGFloat

    var body: some View {
        let R = size / 2.0 * 0.84
        let c = CGPoint(x: size / 2.0, y: size / 2.0 + R * 0.06)
        let eyeR = R * 0.17
        let lw = max(1.0, borderWidth * 0.8)
        ZStack {
            Group {
                Circle()
                    .frame(width: eyeR * 2, height: eyeR * 2)
                    .position(x: c.x - R * 0.30, y: c.y - R * 0.20)
                Circle()
                    .frame(width: eyeR * 2, height: eyeR * 2)
                    .position(x: c.x + R * 0.30, y: c.y - R * 0.20)
            }
            .foregroundColor(.black)
            .blendMode(.destinationOut)

            Path { p in
                p.addArc(center: CGPoint(x: c.x, y: c.y + R * 0.12), radius: R * 0.40,
                         startAngle: .degrees(32), endAngle: .degrees(148), clockwise: false)
            }
            .stroke(borderColor, style: StrokeStyle(lineWidth: lw, lineCap: .round))

            ForEach(0..<2, id: \.self) { i in
                let sign: CGFloat = (i == 0) ? -1.0 : 1.0
                let base = CGPoint(x: c.x + sign * R * 0.34, y: c.y - R * 0.70)
                let tip = CGPoint(x: c.x + sign * R * 0.52, y: c.y - R * 0.96)
                Path { p in
                    p.move(to: base)
                    p.addQuadCurve(to: tip, control: CGPoint(x: c.x + sign * R * 0.50, y: c.y - R * 0.86))
                }
                .stroke(borderColor, style: StrokeStyle(lineWidth: lw * 0.7, lineCap: .round))

                Circle()
                    .fill(borderColor)
                    .frame(width: R * 0.18, height: R * 0.18)
                    .position(tip)
            }
        }
    }
}
