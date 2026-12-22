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
        .opacity(min(max(overallOpacity, 0.0), 1.0))
        .shadow(color: borderColor.opacity(0.35), radius: 8, x: 0, y: 4)
    }
}
