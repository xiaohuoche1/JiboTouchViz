import SwiftUI

// MARK: - 品牌色

enum TVZBrand {
    static let pink = Color(red: 255.0 / 255.0, green: 59.0 / 255.0, blue: 107.0 / 255.0)
    static let violet = Color(red: 123.0 / 255.0, green: 89.0 / 255.0, blue: 255.0 / 255.0)
    static let amber = Color(red: 255.0 / 255.0, green: 148.0 / 255.0, blue: 64.0 / 255.0)

    static let gradient = LinearGradient(
        colors: [pink, violet],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let softGradient = LinearGradient(
        colors: [pink.opacity(0.16), violet.opacity(0.10)],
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
        .foregroundColor(TVZBrand.pink)
    }
}

// MARK: - 触摸预览

struct TVZTouchDotPreview: View {
    var fillColor: Color
    var borderColor: Color
    var fillSize: Double
    var borderWidth: Double
    var cornerRadius: Double
    var opacity: Double
    var fillImage: UIImage?

    @State private var pulsing = false
    @State private var pressed = false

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
        .opacity(min(max(opacity, 0.0), 1.0))
        .shadow(color: borderColor.opacity(0.35), radius: 8, x: 0, y: 4)
    }
}
