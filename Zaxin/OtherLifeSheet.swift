import SwiftUI

/// 信纸内容与换信状态，主屏与信纸覆盖层共用
final class OtherLifeState: ObservableObject {
    @Published var groupIndex = 0
    @Published var topLine: String = ""
    @Published var bottomLine: String = ""

    var ol: ZaxinData.OtherLife { ZaxinData.display.otherLife }
    var routes: [ZaxinData.OtherLifeRoute] {
        ol.middleGroups[groupIndex % ol.middleGroups.count]
    }

    func ensureDefaults() {
        if topLine.isEmpty { topLine = ol.defaultTop }
        if bottomLine.isEmpty { bottomLine = ol.defaultBottom }
    }

    /// 同组随机：A×A、B×B、C×C、D×D，不跨组；避免连续重复同一句
    func shuffleLines() {
        let keys = ["A", "B", "C", "D"]
        for _ in 0..<12 {
            guard let g = keys.randomElement(),
                  let tops = ol.topLines[g], !tops.isEmpty,
                  let bottoms = ol.bottomLines[g], !bottoms.isEmpty,
                  let t = tops.randomElement(),
                  let b = bottoms.randomElement() else { continue }
            if t != topLine && b != bottomLine {
                topLine = t
                bottomLine = b
                return
            }
        }
        if let g = keys.randomElement(),
           let t = ol.topLines[g]?.randomElement(),
           let b = ol.bottomLines[g]?.randomElement() {
            topLine = t
            bottomLine = b
        }
    }

    /// 只换内容，动画节拍由信纸覆盖层控制
    func nextLetter() {
        groupIndex += 1
        shuffleLines()
    }
}

/// 另一种生活：从屏幕中央拆开一封信。两拍进场（合封小信封 → 抽纸摊开），无底部升起
struct OtherLifeSheet: View {
    let sentence: String
    let amount: Double
    let onDismiss: () -> Void
    @EnvironmentObject var store: ZaxinStore
    @EnvironmentObject var life: OtherLifeState
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage: Stage = .sealed
    @State private var entered = false
    @State private var busy = false

    private enum Stage: Equatable {
        case sealed, peeking, open
    }

    private var ol: ZaxinData.OtherLife { life.ol }
    private var routes: [ZaxinData.OtherLifeRoute] { life.routes }
    private var contentVisible: Bool { stage == .open }

    private var paperColor: Color {
        colorScheme == .dark
            ? Color(red: 0.118, green: 0.110, blue: 0.102)
            : Color(red: 0.980, green: 0.965, blue: 0.935)
    }
    private var ink3: Color { colorScheme == .dark
        ? Color(red: 0.560, green: 0.520, blue: 0.470)
        : Color(red: 0.702, green: 0.647, blue: 0.580) }
    private var divider: Color { colorScheme == .dark
        ? Color(red: 0.260, green: 0.235, blue: 0.205)
        : Color(red: 0.851, green: 0.796, blue: 0.722) }
    private var crease: Color { colorScheme == .dark
        ? Color.white.opacity(0.16)
        : Color(red: 0.640, green: 0.560, blue: 0.460).opacity(0.55) }
    private var creaseHighlight: Color { colorScheme == .dark
        ? Color.black.opacity(0.25)
        : Color.white.opacity(0.70) }
    private var paperShadow: Color { colorScheme == .dark
        ? Color.black.opacity(0.68)
        : Color(red: 0.28, green: 0.22, blue: 0.16).opacity(0.22) }
    private var envelopeShadow: Color { colorScheme == .dark
        ? Color.black.opacity(0.55)
        : Color.black.opacity(0.18) }

    private func quantityText(_ route: ZaxinData.OtherLifeRoute) -> String {
        let p = store.priceOf(route.itemID)
        let item = ZaxinData.sceneItems.first { $0.id == route.itemID }
        let unit = route.itemID == "taxi_start" ? "次起步" : (item?.unit ?? "")
        return p > 0 ? ZaxinFormat.quantity(amount / p, unit: unit) : "—"
    }

    private func lineView(_ route: ZaxinData.OtherLifeRoute) -> some View {
        let parts = ol.lineTemplate.components(separatedBy: "{quantity}")
        let before = (parts.first ?? "").replacingOccurrences(of: "{place}", with: route.place)
        let after = parts.count > 1
            ? parts[1].replacingOccurrences(of: "{item}", with: route.shortName)
            : ""
        let rows = before.components(separatedBy: "\n")
        let firstRow = rows.first ?? ""
        let secondPrefix = rows.count > 1 ? rows[1] : ""
        let bodyFont = Font.system(size: 16, design: .serif)
        return VStack(alignment: .leading, spacing: 5) {
            Text(firstRow)
                .font(bodyFont)
                .foregroundStyle(.primary)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(secondPrefix)
                    .font(bodyFont)
                    .foregroundStyle(.primary)
                Text(quantityText(route))
                    .font(.system(size: 17, design: .serif))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                Text(after)
                    .font(bodyFont)
                    .foregroundStyle(.primary)
            }
        }
    }

    /// 抬头金额单独加重，其余保持轻字
    private var headerText: Text {
        let pattern = "[¥￥]\\s?[0-9,]+(?:\\.[0-9]+)?"
        let ns = sentence as NSString
        let match = try? NSRegularExpression(pattern: pattern)
            .firstMatch(in: sentence, options: [], range: NSRange(location: 0, length: ns.length))
        if let m = match, let r = Range(m.range, in: sentence) {
            return Text(String(sentence[..<r.lowerBound])).font(.caption2).foregroundStyle(.tertiary)
                + Text(String(sentence[r])).font(.subheadline.weight(.medium)).monospacedDigit().foregroundStyle(.primary)
                + Text(String(sentence[r.upperBound...])).font(.caption2).foregroundStyle(.tertiary)
        }
        return Text(sentence).font(.caption2).foregroundStyle(.tertiary)
    }

    private var creaseLine: some View {
        VStack(spacing: 1) {
            Rectangle().fill(crease).frame(height: 0.6)
            Rectangle().fill(creaseHighlight).frame(height: 0.6)
        }
    }

    /// 信纸本体：暖米纸 + 纸纹 + 两道三折浅痕 + 放宽的信纸边距
    private func letterPaper(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            paperColor
            GeometryReader { pg in
                Image("PaperGrain")
                    .resizable()
                    .scaledToFill()
                    .frame(width: pg.size.width, height: pg.size.height)
                    .clipped()
                    .opacity(colorScheme == .dark ? 0.10 : 0.24)
                    .blendMode(.overlay)
                    .allowsHitTesting(false)
            }
            // 三折浅痕：摊开后只留一点纸被折过的痕迹
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                creaseLine
                Spacer(minLength: 0)
                creaseLine
                Spacer(minLength: 0)
            }
            .allowsHitTesting(false)
            .opacity(stage == .open ? 0.07 : 0.48)
            .animation(.easeInOut(duration: 0.45), value: stage)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("给我自己：")
                        .font(.system(size: 13, design: .serif))
                        .foregroundStyle(ink3)
                    Spacer(minLength: 0)
                }
                Rectangle()
                    .fill(divider)
                    .frame(height: 0.7)
                    .padding(.top, 10)

                headerText
                    .padding(.top, 16)

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(life.topLine)
                            .font(.system(size: 14, design: .serif))
                            .foregroundStyle(.secondary)
                            .lineSpacing(5)
                            .padding(.top, 20)

                        VStack(alignment: .leading, spacing: 24) {
                            ForEach(Array(routes.enumerated()), id: \.offset) { _, route in
                                lineView(route)
                            }
                        }
                        .padding(.top, 26)

                        Rectangle()
                            .fill(divider)
                            .frame(height: 0.6)
                            .padding(.top, 26)

                        Text(life.bottomLine)
                            .font(.system(size: 14, design: .serif))
                            .foregroundStyle(.secondary)
                            .lineSpacing(5)
                            .padding(.top, 18)

                        HStack {
                            Spacer(minLength: 0)
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("扎心")
                                    .font(.system(size: 12, design: .serif))
                                    .foregroundStyle(.secondary)
                                Text("生活中的浪漫")
                                    .font(.system(size: 11, design: .serif))
                                    .foregroundStyle(ink3)
                            }
                        }
                        .padding(.top, 20)
                    }
                    .opacity(contentVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.34).delay(contentVisible ? 0.12 : 0), value: contentVisible)
                }
                .scrollBounceBehavior(.basedOnSize)

                Spacer(minLength: 12)

                Button("又及：\(ol.swap)") { anotherLetter() }
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(ink3)
                    .buttonStyle(.plain)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                    .accessibilityLabel(ol.swap)
                    .opacity(contentVisible ? 1 : 0)
                    .allowsHitTesting(contentVisible)
                    .animation(.easeOut(duration: 0.28).delay(contentVisible ? 0.24 : 0), value: contentVisible)
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)
            .padding(.bottom, 24)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 2))
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(divider, lineWidth: 0.5)
        )
        .shadow(color: paperShadow, radius: 10, x: 0, y: 5)
    }

    /// 抽出瞬间露出的信纸一角：与信纸同色同信头，比例贴合信封口
    private var peekingSlip: some View {
        ZStack {
            paperColor
            GeometryReader { pg in
                Image("PaperGrain")
                    .resizable()
                    .scaledToFill()
                    .frame(width: pg.size.width, height: pg.size.height)
                    .clipped()
                    .opacity(colorScheme == .dark ? 0.10 : 0.24)
                    .blendMode(.overlay)
                    .allowsHitTesting(false)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text("给我自己：")
                    .font(.system(size: 9, design: .serif))
                    .foregroundStyle(ink3)
                Rectangle()
                    .fill(divider)
                    .frame(height: 0.6)
                    .padding(.top, 7)
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
        }
        .frame(width: 136, height: 92)
        .clipShape(RoundedRectangle(cornerRadius: 2))
        .overlay(RoundedRectangle(cornerRadius: 2).stroke(divider, lineWidth: 0.5))
        .shadow(color: paperShadow, radius: 8, x: 0, y: 4)
        .rotationEffect(.degrees(-1.2))
    }

    var body: some View {
        ZStack {
            // 背景暗层：点暗处合信，不做下滑收起
            Color(red: 0.10, green: 0.085, blue: 0.070)
                .opacity(stage == .open ? 0.72 : (stage == .peeking ? 0.48 : 0.36))
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { closeLetter() }
                .animation(.easeInOut(duration: 0.40), value: stage)

            GeometryReader { g in
                let sheetW = min(g.size.width - 44, 390)
                let sheetH = min(g.size.height - 104, 620)
                let envW: CGFloat = 176
                let envH: CGFloat = 153
                let envScale: CGFloat = stage == .open ? 0.78 : 1
                let envY: CGFloat = stage == .open ? 64 : (stage == .peeking ? 62 : 0)
                let envOpacity: CGFloat = stage == .open ? 0 : 1
                let slipOpacity: CGFloat = stage == .peeking ? 1 : 0
                let slipY: CGFloat = stage == .peeking ? -26 : (stage == .open ? -70 : 26)

                ZStack {
                    // 中央合封的小信封
                    Image("EnvelopeArt")
                        .resizable()
                        .scaledToFit()
                        .frame(width: envW, height: envH)
                        .shadow(color: envelopeShadow, radius: 12, x: 0, y: 6)
                        .scaleEffect(envScale)
                        .offset(y: envY)
                        .opacity(envOpacity)
                        .animation(.spring(response: 0.48, dampingFraction: 0.80), value: stage)

                    // 第一拍：信纸一角从信封口抽出
                    peekingSlip
                        .offset(y: slipY)
                        .opacity(slipOpacity)
                        .animation(.spring(response: 0.46, dampingFraction: 0.80), value: stage)

                    // 第二拍：整张信纸从中心放大摊开，抽出的纸角淡出
                    letterPaper(width: sheetW, height: sheetH)
                        .scaleEffect(stage == .open ? 1 : 0.55)
                        .opacity(stage == .open ? 1 : 0)
                        .animation(.spring(response: 0.52, dampingFraction: 0.78), value: stage)
                }
                .frame(width: g.size.width, height: g.size.height)

                // 暗区右上角的极轻「合上」，信纸内不设按钮
                Button("合上") { closeLetter() }
                    .font(.caption2)
                    .foregroundStyle(Color.white.opacity(0.72))
                    .buttonStyle(.plain)
                    .position(x: g.size.width - 42, y: g.safeAreaInsets.top + 52)
                    .opacity(contentVisible ? 1 : 0)
                    .allowsHitTesting(contentVisible)
                    .animation(.easeOut(duration: 0.25), value: contentVisible)
            }
            .opacity(entered ? 1 : 0)
            .animation(.easeOut(duration: 0.24), value: entered)
        }
        .ignoresSafeArea()
        .onAppear {
            life.ensureDefaults()
            if reduceMotion {
                entered = true
                stage = .open
                return
            }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.80)) { entered = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.36) { stage = .peeking }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.86) { stage = .open }
        }
        .tint(.primary)
    }

    /// 合信：正文淡出 → 信纸缩回信封口 → 信封合拢淡出
    private func closeLetter() {
        guard !busy else { return }
        busy = true
        if reduceMotion { onDismiss(); return }
        stage = .peeking
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
            stage = .sealed
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { onDismiss() }
        }
    }

    /// 再拆一封信：合上 → 换组 → 重新抽纸摊开
    private func anotherLetter() {
        guard !busy else { return }
        busy = true
        if reduceMotion {
            life.nextLetter()
            busy = false
            return
        }
        stage = .peeking
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            stage = .sealed
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
                life.nextLetter()
                stage = .peeking
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
                    stage = .open
                    busy = false
                }
            }
        }
    }
}

/// 主屏尺尾：深棕小底块上的白色「为你写诗」+ 灰白呼吸三点 + 暖褐常驻箭头与虚线曲线，指向右侧信封 PNG
struct EnvelopeEntry: View {
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var entrance: CGFloat = 0
    @State private var generating = false

    private var inkColor: Color { colorScheme == .dark
        ? Color(red: 0.36, green: 0.27, blue: 0.20)
        : Color(red: 0.29, green: 0.20, blue: 0.15) }
    private var shadowColor: Color { colorScheme == .dark
        ? Color.black.opacity(0.35)
        : Color.black.opacity(0.10) }

    private func trigger() {
        guard !generating else { return }
        if reduceMotion {
            action()
            return
        }
        let binding = $generating
        withAnimation(.easeOut(duration: 0.14)) { generating = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            action()
            binding.wrappedValue = false
        }
    }

    var body: some View {
        Button { trigger() } label: {
            HStack(alignment: .center, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(ZaxinData.display.otherLife.button)
                        .font(.caption2)
                        .foregroundColor(.white)
                    TypingDots(generating: generating)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(inkColor)
                .clipShape(RoundedRectangle(cornerRadius: 3))
                .opacity(entrance)

                GuideCurve(generating: generating)
                    .opacity(entrance)

                Image("EnvelopeArt")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 108, height: 94)
                    .shadow(color: shadowColor, radius: 8, x: 0, y: 4)
                    .scaleEffect(generating ? 0.96 : 1)
                    .animation(.easeOut(duration: 0.16), value: generating)
                    .offset(x: 48 * (1 - entrance))
                    .opacity(entrance)
            }
            .frame(maxWidth: .infinity, minHeight: 94)
            .contentShape(Rectangle())
        }
        .buttonStyle(EnvelopeButtonStyle())
        .accessibilityLabel(ZaxinData.display.otherLife.button + "，打开信纸")
        .onAppear {
            if reduceMotion {
                entrance = 1
                return
            }
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) { entrance = 1 }
        }
    }
}

/// 暖褐常驻箭头 + 小虚线曲线，从文字轻轻引向信封
private struct GuideCurve: View {
    let generating: Bool
    @Environment(\.colorScheme) private var colorScheme

    private var guideColor: Color { colorScheme == .dark
        ? Color(red: 0.720, green: 0.678, blue: 0.620)
        : Color(red: 0.541, green: 0.490, blue: 0.427) }

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let h = g.size.height
            let mid = h / 2
            Path { p in
                p.move(to: CGPoint(x: 2, y: mid))
                p.addLine(to: CGPoint(x: 16, y: mid))
                p.move(to: CGPoint(x: 12, y: mid - 3.5))
                p.addLine(to: CGPoint(x: 16, y: mid))
                p.addLine(to: CGPoint(x: 12, y: mid + 3.5))
            }
            .stroke(guideColor.opacity(0.85),
                    style: StrokeStyle(lineWidth: 1.1, lineCap: .round, lineJoin: .round))

            if w > 44 {
                let x0: CGFloat = 22
                let y0 = mid + 6
                let x1 = w - 3
                let y1 = mid + 24
                let dx = x1 - x0
                Path { p in
                    p.move(to: CGPoint(x: x0, y: y0))
                    p.addCurve(to: CGPoint(x: x1, y: y1),
                               control1: CGPoint(x: x0 + dx * 0.35, y: y0 + 16),
                               control2: CGPoint(x: x1 - dx * 0.30, y: y1 + 6))
                }
                .stroke(guideColor.opacity(generating ? 0.85 : 0.5),
                        style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [2, 3.5]))
                Circle()
                    .fill(guideColor.opacity(0.6))
                    .frame(width: 2.5, height: 2.5)
                    .position(x: x1, y: y1)
            }
        }
    }
}

/// 「为你写诗」后的灰白三点，依次明暗呼吸，生成态更亮；减弱动态时静止
private struct TypingDots: View {
    let generating: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        HStack(spacing: 2.5) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(Color.white)
                    .frame(width: 3, height: 3)
                    .opacity(reduceMotion ? 0.65 : (pulse ? (generating ? 0.95 : 0.85) : 0.24))
                    .animation(
                        reduceMotion ? nil :
                            .easeInOut(duration: 0.45)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.16),
                        value: pulse
                    )
            }
        }
        .onAppear {
            if !reduceMotion { pulse = true }
        }
    }
}

/// 按下时整行轻轻收缩回弹，像被指尖按住
private struct EnvelopeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.26, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
