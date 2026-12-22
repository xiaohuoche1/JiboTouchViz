import Combine
import MCEmojiPicker
import SwiftUI

struct TVZRootView: View {

    @AppStorage("isEnabled", store: TVZUserDefaults.standard)
    var isEnabled = false

    @AppStorage("isRecordingOnly", store: TVZUserDefaults.standard)
    var isRecordingOnly = false

    @AppStorage("useTrackingEffect", store: TVZUserDefaults.standard)
    var useTrackingEffect = false

    @AppStorage("useMorphEffect", store: TVZUserDefaults.standard)
    var useMorphEffect = false

    @AppStorage("useImageEffect", store: TVZUserDefaults.standard)
    var useImageEffect = false

    @AppStorage("useQuickPathEffect", store: TVZUserDefaults.standard)
    var useQuickPathEffect = false

    @AppStorage("fillColorString", store: TVZUserDefaults.standard)
    var fillColorString: String = "235,59,90,0.5"
    @State var fillColor: Color = .clear

    @AppStorage("borderColorString", store: TVZUserDefaults.standard)
    var borderColorString: String = "235,59,90"
    @State var borderColor: Color = .clear

    @AppStorage("quickPathFillColorString", store: TVZUserDefaults.standard)
    var quickPathFillColorString: String = "235,59,90,0.5"
    @State var quickPathFillColor: Color = .clear

    @AppStorage("trackingFillColorString", store: TVZUserDefaults.standard)
    var trackingFillColorString: String = "235,59,90,0.5"
    @State var trackingFillColor: Color = .clear

    @AppStorage("trackingBorderColorString", store: TVZUserDefaults.standard)
    var trackingBorderColorString: String = "235,59,90"
    @State var trackingBorderColor: Color = .clear

    @AppStorage("imageShouldAutoRotate", store: TVZUserDefaults.standard)
    var imageShouldAutoRotate = false

    @AppStorage("imageFillName", store: TVZUserDefaults.standard)
    var imageFillName: String = Self.defaultFillImageName
    static let defaultFillImageName = "default.png"

    @AppStorage("alpha", store: TVZUserDefaults.standard)
    var alpha: Double = 0.5
    let minimumAlpha: Double = 0.0
    let maximumAlpha: Double = 1.0
    let alphaStep: Double = 0.01

    @AppStorage("fillSize", store: TVZUserDefaults.standard)
    var fillSize: Double = 40.0
    let minimumFillSize: Double = 20.0
    let maximumFillSize: Double = 60.0
    let fillSizeStep: Double = 0.1

    @AppStorage("borderWidth", store: TVZUserDefaults.standard)
    var borderWidth: Double = 3.0
    let minimumBorderWidth: Double = 0.0
    let maximumBorderWidth: Double = 10.0
    let borderWidthStep: Double = 0.1

    @AppStorage("touchShapeStyle", store: TVZUserDefaults.standard)
    var touchShapeStyle: Int = 0

    @AppStorage("cornerRadius", store: TVZUserDefaults.standard)
    var cornerRadius: Double = 30.0
    let minimumCornerRadius: Double = 0.0
    let maximumCornerRadius: Double = 30.0
    let cornerRadiusStep: Double = 0.1

    @AppStorage("animationDuration", store: TVZUserDefaults.standard)
    var animationDuration: TimeInterval = 0.3
    let minimumAnimationDuration: TimeInterval = 0.0
    let maximumAnimationDuration: TimeInterval = 3.0
    let animationDurationStep: TimeInterval = 0.1

    @AppStorage("liftScale", store: TVZUserDefaults.standard)
    var liftScale: Double = 2.0
    let minimumLiftScale: Double = 1.0
    let maximumLiftScale: Double = 5.0
    let liftScaleStep: Double = 0.1

    @AppStorage("enableOverride", store: TVZUserDefaults.standard)
    var enableOverride: Bool = false

    @AppStorage("disableOverride", store: TVZUserDefaults.standard)
    var disableOverride: Bool = false

    @State var isPresentingResetPrompt = false
    @State var isShowingEnableOverrideHint = false
    @State var isShowingDisableOverrideHint = false

    @AppStorage("selectedEmoji", store: TVZUserDefaults.standard)
    var selectedEmoji: String = ""
    @State var isPresentingEmojiPicker = false

    @State var isPresentingFillImagePicker = false
    @State var hasFillImage = false
    @State var fillImage: UIImage?

    private let scrollViewSubject: CurrentValueSubject<UIScrollView?, Never>
    private let timer = Timer.publish(every: 1, on: .main, in: .default).autoconnect()
    private let feedbackGenerator: UINotificationFeedbackGenerator = UINotificationFeedbackGenerator()

    init(scrollViewSubject: CurrentValueSubject<UIScrollView?, Never>) {
        self.scrollViewSubject = scrollViewSubject
    }

    func reload() {
        let fillColorString = TVZUserDefaults.standard.string(forKey: "fillColorString") ?? "235,59,90,0.5"
        fillColor = Color(rgbString: fillColorString)

        let borderColorString = TVZUserDefaults.standard.string(forKey: "borderColorString") ?? "235,59,90"
        borderColor = Color(rgbString: borderColorString)

        let quickPathFillColorString = TVZUserDefaults.standard.string(forKey: "quickPathFillColorString") ?? "235,59,90,0.3"
        quickPathFillColor = Color(rgbString: quickPathFillColorString)

        let trackingFillColorString = TVZUserDefaults.standard.string(forKey: "trackingFillColorString") ?? "235,59,90,0.2"
        trackingFillColor = Color(rgbString: trackingFillColorString)

        let trackingBorderColorString = TVZUserDefaults.standard.string(forKey: "trackingBorderColorString") ?? "235,59,90,0.4"
        trackingBorderColor = Color(rgbString: trackingBorderColorString)

        fillImage = Bundle.tvz_fillImageNamed(imageFillName)
        hasFillImage = fillImage != nil && imageFillName != Self.defaultFillImageName
    }

    func reloadOverrides() {
        isShowingEnableOverrideHint = isEnabled && isRecordingOnly && enableOverride
        isShowingDisableOverrideHint = isEnabled && !isRecordingOnly && disableOverride
    }

    var body: some View {
        mainBody
    }

    // MARK: - 顶部品牌卡

    private func headerPill(_ text: String, systemImage: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 9, weight: .bold))
            Text(text)
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Capsule(style: .continuous).fill(TVZBrand.aqua.opacity(0.16)))
        .overlay(Capsule(style: .continuous).stroke(TVZBrand.aqua.opacity(0.35), lineWidth: 0.8))
    }

    var header: some View {
        Section {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(TVZBrand.gradient)
                            .frame(width: 44, height: 44)
                            .shadow(color: TVZBrand.aqua.opacity(0.55), radius: 10, x: 0, y: 4)
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(TVZBrand.ink)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("季伯触影")
                            .font(.system(size: 26, weight: .heavy))
                            .foregroundColor(.white)
                        Text("触摸可视化指示器")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.82))
                    }

                    Spacer(minLength: 0)
                }

                HStack(spacing: 8) {
                    headerPill("v" + Bundle.tvz_packageVersion, systemImage: "tag.fill")
                    headerPill(isEnabled ? "已启用" : "已停用",
                               systemImage: isEnabled ? "checkmark.circle.fill" : "pause.circle.fill")
                    if useImageEffect {
                        headerPill("图片特效", systemImage: "photo.fill")
                    } else if useTrackingEffect || useQuickPathEffect || useMorphEffect {
                        headerPill("特效中", systemImage: "sparkles")
                    }
                    Spacer(minLength: 0)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("winaviation-tweaks—季伯腾")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.78))
                    Text("基于 Touch-Viz 4.3 二次开发")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(.white.opacity(0.55))
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [TVZBrand.ink, TVZBrand.inkLift],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Circle()
                        .fill(TVZBrand.aqua.opacity(0.30))
                        .frame(width: 210, height: 210)
                        .blur(radius: 46)
                        .offset(x: 132, y: -86)
                    Circle()
                        .fill(TVZBrand.teal.opacity(0.26))
                        .frame(width: 180, height: 180)
                        .blur(radius: 42)
                        .offset(x: 74, y: 88)
                    Circle()
                        .stroke(TVZBrand.teal.opacity(0.35), lineWidth: 1)
                        .frame(width: 148, height: 148)
                        .offset(x: 96, y: 70)
                    Circle()
                        .stroke(TVZBrand.aqua.opacity(0.22), lineWidth: 1)
                        .frame(width: 196, height: 196)
                        .offset(x: 150, y: -74)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(TVZBrand.aqua.opacity(0.28), lineWidth: 1)
            )
            .shadow(color: TVZBrand.ink.opacity(0.35), radius: 14, x: 0, y: 6)
            .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 6, trailing: 16))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
    }

    // MARK: - 触摸形状

    private func shapeChip(_ style: Int, _ title: String, _ symbol: String) -> some View {
        let selected = touchShapeStyle == style
        return Button {
            touchShapeStyle = style
            UISelectionFeedbackGenerator().selectionChanged()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
            }
            .frame(width: 66, height: 62)
            .foregroundColor(selected ? TVZBrand.ink : .primary)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? AnyShapeStyle(TVZBrand.gradient) : AnyShapeStyle(TVZBrand.aqua.opacity(0.10)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(TVZBrand.aqua.opacity(selected ? 0.0 : 0.28), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    var shapeSection: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    shapeChip(0, "圆形", "circle.fill")
                    shapeChip(1, "双层环", "circle.dashed")
                    shapeChip(2, "手型", "hand.tap.fill")
                    shapeChip(3, "五角星", "star.fill")
                    shapeChip(4, "吉祥物", "face.smiling.fill")
                }
                .padding(.vertical, 2)
            }
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        } header: {
            TVZSectionHeader("触摸形状", systemImage: "square.on.circle")
        } footer: {
            Text("决定每次点按和滑动画出来的样子；跟踪涟漪始终保持圆环。")
        }
    }

    // MARK: - 触摸预览

    var previewSection: some View {
        Section {
            TVZTouchDotPreview(
                fillColor: fillColor,
                borderColor: borderColor,
                fillSize: fillSize,
                borderWidth: borderWidth,
                cornerRadius: cornerRadius,
                overallOpacity: alpha,
                fillImage: (useImageEffect && hasFillImage) ? fillImage : nil,
                shapeStyle: touchShapeStyle
            )
            .frame(height: 132)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(TVZBrand.softGradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(TVZBrand.aqua.opacity(0.26), lineWidth: 1)
            )
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        } header: {
            TVZSectionHeader("触摸预览", systemImage: "eye.fill")
        } footer: {
            Text("预览会跟随下方的大小、颜色、圆角与不透明度设置实时变化。")
        }
    }

    // MARK: - 通用

    var generalSection: some View {
        Section {
            Toggle(isOn: $isEnabled) {
                LabelWithImageIcon("启用季伯触影", systemImage: "power")
            }
            .toggleStyle(SwitchToggleStyle(tint: TVZBrand.aqua))

            Toggle(isOn: $isRecordingOnly) {
                LabelWithSubtitle(
                    "仅录屏显示",
                    subtitle: "只在屏幕录制期间显示触摸指示器。",
                    systemImage: "dot.circle.and.hand.point.up.left.fill"
                )
            }
            .toggleStyle(SwitchToggleStyle(tint: TVZBrand.aqua))
        } header: {
            TVZSectionHeader("通用", systemImage: "power")
        } footer: {
            if isShowingEnableOverrideHint {
                Text("季伯触影 已在“控制中心”被打开。")
            } else if isShowingDisableOverrideHint {
                Text("季伯触影 已在“控制中心”被关闭。")
            }
        }
    }

    // MARK: - 触摸颜色

    var colorsSection: some View {
        Section {
            ColorPicker(selection: $fillColor) {
                LabelWithImageIcon("填充颜色", systemImage: "paintpalette")
            }
            .onChange(of: fillColor) { color in
                fillColorString = color.toRGBString()
            }

            ColorPicker(selection: $borderColor) {
                LabelWithImageIcon("边框颜色", systemImage: "paintbrush.pointed")
            }
            .onChange(of: borderColor) { color in
                borderColorString = color.toRGBString()
            }
        } header: {
            TVZSectionHeader("触摸颜色", systemImage: "paintpalette.fill")
        }
    }

    // MARK: - 滑块

    private func stepperRow(value: Binding<Double>, range: ClosedRange<Double>, step: Double) -> some View {
        HStack(spacing: 12) {
            Button {
                value.wrappedValue = max(range.lowerBound, value.wrappedValue - step)
            } label: {
                Image(systemName: "minus.circle")
                    .foregroundColor(TVZBrand.aqua)
            }
            .buttonStyle(PlainButtonStyle())

            Slider(value: value, in: range, step: step)
                .tint(TVZBrand.aqua)

            Button {
                value.wrappedValue = min(range.upperBound, value.wrappedValue + step)
            } label: {
                Image(systemName: "plus.circle")
                    .foregroundColor(TVZBrand.aqua)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    private func sliderHeader(_ title: String, value: String) -> some View {
        HStack(alignment: .lastTextBaseline) {
            Text(title)
            Spacer()
            Text(value)
                .font(.footnote.monospacedDigit())
                .foregroundColor(TVZBrand.aqua)
                .textCase(nil)
        }
    }

    var alphaSection: some View {
        Section {
            stepperRow(value: $alpha, range: minimumAlpha...maximumAlpha, step: alphaStep)
        } header: {
            sliderHeader("不透明度", value: String(format: "%.0f%%", alpha * 100))
        }
    }

    var fillSizeSection: some View {
        Section {
            stepperRow(value: $fillSize, range: minimumFillSize...maximumFillSize, step: fillSizeStep)
        } header: {
            sliderHeader("填充大小", value: String(format: "%.1f 点", fillSize))
        }
    }

    var borderWidthSection: some View {
        Section {
            stepperRow(value: $borderWidth, range: minimumBorderWidth...maximumBorderWidth, step: borderWidthStep)
        } header: {
            sliderHeader("边框粗细", value: String(format: "%.1f 点", borderWidth))
        }
    }

    var cornerRadiusSection: some View {
        Section {
            stepperRow(value: $cornerRadius, range: minimumCornerRadius...maximumCornerRadius, step: cornerRadiusStep)
        } header: {
            sliderHeader("圆角半径", value: String(format: "%.1f 点", cornerRadius))
        }
    }

    var animationDurationSection: some View {
        Section {
            stepperRow(value: $animationDuration, range: minimumAnimationDuration...maximumAnimationDuration, step: animationDurationStep)
        } header: {
            sliderHeader("动画时长", value: String(format: "%.1f 秒", animationDuration))
        }
    }

    var liftScaleSection: some View {
        Section {
            stepperRow(value: $liftScale, range: minimumLiftScale...maximumLiftScale, step: liftScaleStep)
        } header: {
            sliderHeader("抬起缩放", value: String(format: "%.1f 倍", liftScale))
        }
    }

    // MARK: - 特效

    var effectsSection: some View {
        Section {
            Toggle(isOn: $useTrackingEffect) {
                LabelWithImageIcon("跟踪特效", systemImage: "circle.hexagonpath")
            }
            .toggleStyle(SwitchToggleStyle(tint: TVZBrand.aqua))

            Toggle(isOn: $useQuickPathEffect) {
                LabelWithImageIcon("笔刷特效", systemImage: "scribble.variable")
            }
            .toggleStyle(SwitchToggleStyle(tint: TVZBrand.aqua))

            Toggle(isOn: $useMorphEffect) {
                LabelWithImageIcon("变形特效", systemImage: "lasso")
            }
            .toggleStyle(SwitchToggleStyle(tint: TVZBrand.aqua))

            Toggle(isOn: $useImageEffect) {
                LabelWithImageIcon("图片特效", systemImage: "photo.on.rectangle.angled")
            }
            .toggleStyle(SwitchToggleStyle(tint: TVZBrand.aqua))
        } header: {
            TVZSectionHeader("触摸特效", systemImage: "sparkles")
        } footer: {
            Text("可同时开启多种特效，叠加使用。")
        }
    }

    var quickPathEffectSection: some View {
        Section {
            ColorPicker(selection: $quickPathFillColor) {
                LabelWithImageIcon("填充颜色", systemImage: "paintpalette")
            }
            .onChange(of: quickPathFillColor) { color in
                quickPathFillColorString = color.toRGBString()
            }

            Button {
                if useImageEffect, let fillImage, let primaryColor = fillImage.averageColor {
                    quickPathFillColor = Color(uiColor: primaryColor)
                } else {
                    quickPathFillColor = fillColor
                }
                feedbackGenerator.notificationOccurred(.success)
            } label: {
                Label("使用建议颜色", systemImage: "doc.on.doc")
                    .foregroundColor(TVZBrand.aqua)
            }
        } header: {
            TVZSectionHeader("笔刷特效", systemImage: "scribble.variable")
        } footer: {
            Text("手指划过时留下一条渐隐的笔刷轨迹。")
        }
    }

    var trackingEffectSection: some View {
        Section {
            ColorPicker(selection: $trackingFillColor) {
                LabelWithImageIcon("填充颜色", systemImage: "paintpalette")
            }
            .onChange(of: trackingFillColor) { color in
                trackingFillColorString = color.toRGBString()
            }

            ColorPicker(selection: $trackingBorderColor) {
                LabelWithImageIcon("边框颜色", systemImage: "paintbrush.pointed")
            }
            .onChange(of: trackingBorderColor) { color in
                trackingBorderColorString = color.toRGBString()
            }

            Button {
                trackingFillColor = fillColor.opacity(0.4)
                trackingBorderColor = borderColor.opacity(0.4)
                feedbackGenerator.notificationOccurred(.success)
            } label: {
                Label("使用建议颜色", systemImage: "doc.on.doc")
                    .foregroundColor(TVZBrand.aqua)
            }
        } header: {
            TVZSectionHeader("跟踪特效", systemImage: "circle.hexagonpath")
        } footer: {
            Text("手指移动时留下淡淡的尾迹。")
        }
    }

    var imageEffectOptionSection: some View {
        Section {
            Toggle(isOn: $imageShouldAutoRotate) {
                LabelWithSubtitle(
                    "自动旋转",
                    subtitle: "让图片随路径方向自动旋转。",
                    systemImage: "arrow.triangle.2.circlepath"
                )
            }
            .toggleStyle(SwitchToggleStyle(tint: TVZBrand.aqua))

            Button {
                fillColor = .clear
                borderColor = .clear
                trackingFillColor = .clear
                trackingBorderColor = .clear
                feedbackGenerator.notificationOccurred(.success)
            } label: {
                Label("使用透明颜色", systemImage: "circle.dashed")
                    .foregroundColor(TVZBrand.aqua)
            }
        } header: {
            TVZSectionHeader("图片特效", systemImage: "photo.on.rectangle.angled")
        } footer: {
            Text("开启后触摸点会变成你选择的图片或 Emoji。")
        }
    }

    var imageEffectPreview: some View {
        VStack(alignment: .center) {
            if let fillImage {
                Image(uiImage: fillImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 60, height: 60)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .animation(.easeIn, value: fillImage)
    }

    var imageEffectSection: some View {
        Section {
            Group {
                if #available(iOS 16.0, *) {
                    imageEffectPreview
                } else {
                    imageEffectPreview
                        .padding(.vertical, 8)
                }
            }
            .emojiPicker(
                isPresented: $isPresentingEmojiPicker,
                selectedEmoji: $selectedEmoji,
                arrowDirection: .down
            )

            Button {
                isPresentingEmojiPicker.toggle()
            } label: {
                Label("选择 Emoji", systemImage: "face.smiling")
                    .foregroundColor(TVZBrand.aqua)
            }

            Button {
                isPresentingFillImagePicker.toggle()
            } label: {
                Label("选择图片", systemImage: "doc.badge.plus")
                    .foregroundColor(TVZBrand.aqua)
            }
        } header: {
            TVZSectionHeader("自定义图片", systemImage: "photo.fill")
        }
        .onChange(of: selectedEmoji) { emoji in
            guard !emoji.isEmpty else {
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation {
                    imageFillName = Bundle.tvz_saveFillImage(with: emoji.render(size: String.nativeEmojiSize)) ?? Self.defaultFillImageName
                    TVZUserDefaults.standard.darwinNotify()
                    reload()
                }
            }
        }
    }

    var resetSection: some View {
        Section {
            Button(role: .destructive) {
                isPresentingResetPrompt = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("重置设置")
                }
                .foregroundColor(.red)
            }
        } header: {
            TVZSectionHeader("重置与关于", systemImage: "info.circle.fill")
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                Text("季伯触影 v\(Bundle.tvz_packageVersion) · winaviation-tweaks—季伯腾")
                Text("基于 Touch-Viz 4.3 二次开发，遵循 MIT 许可证。")
                Text("致谢：@LeoNatan 的 LNTouchVisualizer、Ivan Izyumkin 的 MCEmojiPicker。")
            }
            .padding(.top, 4)
            .padding(.bottom, 8)
        }
    }

    var resetPrompt: Alert {
        Alert(
            title: Text("重置设置"),
            message: Text("确定要恢复全部默认设置吗？已选择的图片与 Emoji 也会一并清除。"),
            primaryButton: .cancel(Text("取消")),
            secondaryButton: .destructive(Text("恢复默认")) {
                withAnimation {
                    if Bundle.tvz_removeAllFillImages() {
                        imageFillName = Self.defaultFillImageName
                        selectedEmoji = ""
                    }
                    TVZUserDefaults.standard.resetToDefaultValues()
                    reload()
                }
            }
        )
    }

    var mainBody: some View {
        Form {
            header
            shapeSection
            previewSection
            generalSection
            colorsSection
            alphaSection
            fillSizeSection
            borderWidthSection
            cornerRadiusSection
            animationDurationSection
            liftScaleSection
            effectsSection

            if useTrackingEffect {
                trackingEffectSection
            }

            if useQuickPathEffect {
                quickPathEffectSection
            }

            if useImageEffect {
                imageEffectOptionSection
                imageEffectSection
            }

            resetSection
        }
        .tint(TVZBrand.aqua)
        .transition(.opacity)
        .listStyle(.insetGrouped)
        .animation(.easeIn, value: useQuickPathEffect)
        .animation(.easeIn, value: useTrackingEffect)
        .animation(.easeIn, value: useImageEffect)
        .animation(.easeIn, value: hasFillImage)
        .alert(isPresented: $isPresentingResetPrompt) { resetPrompt }
        .fileImporter(
            isPresented: $isPresentingFillImagePicker,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false,
            onCompletion: fileImporterResultHandler
        )
        .onAppear {
            reload()
            reloadOverrides()
        }
        .onReceive(timer) { _ in
            withAnimation {
                reloadOverrides()
            }
        }
        .introspect(.list, on: .iOS(.v13, .v14, .v15)) {
            scrollViewSubject.send($0)
        }
        .introspect(.list, on: .iOS(.v16, .v17, .v18)) {
            scrollViewSubject.send($0)
        }
    }

    private func fileImporterResultHandler(result: Result<[URL], Error>) {
        do {
            switch result {
            case .success(let urls):
                guard let url = urls.first else {
                    return
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation {
                        imageFillName = Bundle.tvz_saveFillImage(withPath: url.path) ?? Self.defaultFillImageName
                        TVZUserDefaults.standard.darwinNotify()
                        reload()
                    }
                }
            case .failure(let error):
                throw error
            }
        } catch {
            feedbackGenerator.notificationOccurred(.error)
        }
    }
}
