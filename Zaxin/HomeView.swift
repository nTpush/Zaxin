import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: ZaxinStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var sentence = ""
    @State private var committedSentence: String? = nil
    @StateObject private var fieldBridge = SentenceFieldBridge()
    @State private var inspected: String? = nil
    @State private var showSettings = false
    @State private var showOtherLife = false
    @State private var focus: SettingsFocus? = nil
    @State private var copied = false
    @State private var exampleCategory = "recommended"
    @State private var expandedScenes: Set<String> = []
    @StateObject private var life = OtherLifeState()

    // 暖纸信笺配色
    private var paper: Color { colorScheme == .dark
        ? Color(red: 0.118, green: 0.110, blue: 0.102)
        : Color(red: 0.980, green: 0.965, blue: 0.935) }
    private var ink: Color { colorScheme == .dark
        ? Color(red: 0.925, green: 0.900, blue: 0.855)
        : Color(red: 0.227, green: 0.188, blue: 0.153) }
    private var ink2: Color { colorScheme == .dark
        ? Color(red: 0.720, green: 0.678, blue: 0.620)
        : Color(red: 0.541, green: 0.490, blue: 0.427) }
    private var ink3: Color { colorScheme == .dark
        ? Color(red: 0.560, green: 0.520, blue: 0.470)
        : Color(red: 0.702, green: 0.647, blue: 0.580) }
    private var divider: Color { colorScheme == .dark
        ? Color(red: 0.260, green: 0.235, blue: 0.205)
        : Color(red: 0.851, green: 0.796, blue: 0.722) }
    private var rail: Color { colorScheme == .dark
        ? Color(red: 0.310, green: 0.275, blue: 0.235)
        : Color(red: 0.843, green: 0.776, blue: 0.675) }
    private var gold: Color { Color(red: 0.788, green: 0.647, blue: 0.420) }
    private var pill: Color { colorScheme == .dark
        ? Color(red: 0.220, green: 0.188, blue: 0.153)
        : Color(red: 0.953, green: 0.902, blue: 0.820) }
    private var pillText: Color { colorScheme == .dark
        ? Color(red: 0.850, green: 0.745, blue: 0.588)
        : Color(red: 0.549, green: 0.427, blue: 0.275) }
    private var inspectBg: Color { colorScheme == .dark
        ? Color(red: 0.180, green: 0.165, blue: 0.145)
        : Color(red: 0.965, green: 0.929, blue: 0.875) }
    /// 结果只认「已提交」的句子，输入过程中不自动切换
    private var parsed: ParsedInput { ZaxinParser.parse(committedSentence ?? "") }
    private var visibleExamples: [ZaxinData.EntertainmentExample] {
        if exampleCategory == "recommended" {
            return ZaxinData.entertainmentExamples.filter { $0.featured }
        }
        return ZaxinData.entertainmentExamples.filter { $0.category == exampleCategory }
    }

    private func sceneHeading(_ sceneID: String) -> String {
        let name = ZaxinData.scenes.first { $0.id == sceneID }?.name ?? sceneID
        return ZaxinData.copy.sceneHeadingTemplate.replacingOccurrences(of: "{scene}", with: name)
    }

    /// 每个场景在该场景全部价签中取换算数量最大的一项（单价最低者）；同值按场景内顺序取先者
    private func sceneTicks(_ sceneID: String, amount: Double) -> [ScaleTick] {
        guard let scene = ZaxinData.scenes.first(where: { $0.id == sceneID }) else { return [] }
        var bestID: String? = nil
        var bestQuantity = -1.0
        for item in scene.items {
            let p = store.priceOf(item.id)
            guard p > 0 else { continue }
            let q = amount / p
            if q > bestQuantity {
                bestQuantity = q
                bestID = item.id
            }
        }
        guard let id = bestID else { return [] }
        return store.itemTick(id, amount: amount).map { [$0] } ?? []
    }
    private var amount: Double? { parsed.amount }

    /// 按钮 / 回车 / 点例句统一走这里提交，输入框清空则回到空态
    private func commit(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        sentence = trimmed
        committedSentence = trimmed.isEmpty ? nil : trimmed
        inspected = nil
        showOtherLife = false
    }

    var body: some View {
        ZStack {
            paper.ignoresSafeArea()
            GeometryReader { g in
                Image("PaperGrain")
                    .resizable()
                    .scaledToFill()
                    .frame(width: g.size.width, height: g.size.height)
                    .clipped()
                    .opacity(colorScheme == .dark ? 0.10 : 0.22)
                    .blendMode(.overlay)
                    .allowsHitTesting(false)
            }
            .ignoresSafeArea()

            NavigationStack {
                VStack(alignment: .leading, spacing: 0) {
                    headerBar
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            inputBlock
                            if let a = amount {
                                resultView(amount: a)
                            } else {
                                starterExamples
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 22)
                        .padding(.bottom, 48)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
                .navigationBarHidden(true)
                .navigationDestination(isPresented: $showSettings) {
                    SettingsView(focus: focus)
                }
            }
            if showOtherLife, let a = amount {
                OtherLifeSheet(sentence: committedSentence ?? "", amount: a) { showOtherLife = false }
                    .environmentObject(store)
                    .environmentObject(life)
                    .zIndex(10)
            }
        }
        .tint(.primary)
        .onChange(of: sentence) { _, value in
            if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                committedSentence = nil
                inspected = nil
                showOtherLife = false
            }
        }
    }

    /// 提交后的结果页：解析提示 → 一把尺 → 尺尾信封 → 尺子操作行 → 复制结果
    @ViewBuilder
    private func resultView(amount a: Double) -> some View {
        parseNotice
        scaleSection(
            amount: a,
            projection: store.annualProjection(for: a, parsed: parsed),
            anchor: store.anchorTick(for: a),
            frequency: parsed.frequency
        )
        EnvelopeEntry { showOtherLife = true }
            .padding(.top, 14)
            .opacity(showOtherLife ? 0 : 1)
            .animation(.easeOut(duration: 0.18), value: showOtherLife)
        rulerActionRow
        copyRow(amount: a)
    }

    private var headerBar: some View {
        ZStack(alignment: .center) {
            HStack {
                squiggle
                Spacer(minLength: 0)
            }
            Text(ZaxinData.copy.homeTitle)
                .font(.system(size: 17, weight: .medium, design: .serif))
                .foregroundStyle(ink)
            HStack {
                Spacer(minLength: 0)
                Button("设置") { focus = nil; showSettings = true }
                    .font(.caption2)
                    .foregroundStyle(ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Capsule().stroke(divider, lineWidth: 1))
                    .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    private var squiggle: some View {
        Path { p in
            p.move(to: CGPoint(x: 0, y: 8))
            p.addCurve(to: CGPoint(x: 14, y: 5), control1: CGPoint(x: 4, y: 2), control2: CGPoint(x: 9, y: 12))
            p.addCurve(to: CGPoint(x: 28, y: 8), control1: CGPoint(x: 18, y: -1), control2: CGPoint(x: 23, y: 14))
            p.addCurve(to: CGPoint(x: 44, y: 6), control1: CGPoint(x: 33, y: 3), control2: CGPoint(x: 39, y: 11))
            p.addCurve(to: CGPoint(x: 56, y: 7), control1: CGPoint(x: 48, y: 1), control2: CGPoint(x: 52, y: 12))
        }
        .stroke(rail, lineWidth: 1.2)
        .frame(width: 56, height: 16)
        .opacity(0.8)
        .allowsHitTesting(false)
    }

    // 空态只有输入框，不摆任何数据
    private var inputBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            if sentence.isEmpty {
                Text(ZaxinData.copy.homePrompt)
                    .font(.subheadline)
                    .foregroundStyle(ink3)
                    .padding(.bottom, 16)
            }
            SentenceField(
                text: $sentence,
                placeholder: ZaxinData.copy.homePlaceholder,
                textColor: UIColor(ink),
                placeholderColor: UIColor(ink3),
                bridge: fieldBridge,
                onCommit: { commit($0) }
            )
                .frame(height: 28)
                .padding(.bottom, 12)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(divider).frame(height: 1)
                }
            HStack {
                Spacer(minLength: 0)
                Button {
                    fieldBridge.commit()
                } label: {
                    HStack(spacing: 6) {
                        Text("换算成生活")
                        Image(systemName: "arrow.right")
                            .font(.caption2)
                    }
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(paper)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(ink))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("换算成生活")
            }
            .padding(.top, 12)
            if committedSentence != nil && parsed.amount == nil && !parsed.hints.isEmpty {
                ForEach(parsed.hints, id: \.self) { h in
                    Text(h).font(.caption2).foregroundStyle(ink3).padding(.top, 6)
                }
            }
        }
    }

    private var starterExamples: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(ZaxinData.copy.homeExampleHeading)
                .font(.subheadline)
                .foregroundStyle(ink2)
                .padding(.top, 36)
            Text(ZaxinData.copy.homeExampleSub)
                .font(.caption2)
                .foregroundStyle(ink3)
                .padding(.top, 6)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(ZaxinData.exampleCategories, id: \.id) { c in
                        Button(c.name) { exampleCategory = c.id }
                            .font(.caption2)
                            .foregroundStyle(exampleCategory == c.id ? ink : ink3)
                            .buttonStyle(.plain)
                            .underline(exampleCategory == c.id)
                    }
                }
                .padding(.top, 18)
                .padding(.bottom, 6)
            }
            ForEach(visibleExamples, id: \.id) { e in
                Button {
                    // 点例句本身就是一次明确提交，直接落到已提交文本
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    commit(e.sentence)
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(e.label)
                            .font(.footnote)
                            .foregroundStyle(ink)
                        Spacer(minLength: 8)
                        Text("¥\(ZaxinFormat.number(e.amount))")
                            .font(.caption2)
                            .monospacedDigit()
                            .foregroundStyle(ink3)
                    }
                    .padding(.vertical, 11)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .overlay(alignment: .top) {
                    Rectangle().fill(divider).frame(height: 0.5)
                }
            }
        }
    }

    private var parseNotice: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(parsed.hints, id: \.self) { h in
                Text(h).font(.caption2).foregroundStyle(ink3)
            }
        }
        .padding(.top, 10)
    }

    // 一把尺：四个场景并列（每个「{场景}」+ 数值最大的 1 样）→ 时间的价值 → 频率年度段 → 对照锚点
    private func scaleSection(amount: Double, projection: AnnualProjection?, anchor: ScaleTick?, frequency: String?) -> some View {
        let workTicks = store.ticks(for: amount)
        return ZStack(alignment: .leading) {
            Rectangle()
                .fill(rail)
                .frame(width: 1)
                .padding(.vertical, 18)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(ZaxinData.scenes, id: \.id) { scene in
                    sceneBlock(scene, amount: amount)
                }
                groupLabel(ZaxinData.copy.groupTime)
                if workTicks.count > 2 {
                    tickButton(workTicks[2])
                    if inspected == workTicks[2].id { inspectBox(workTicks[2]) }
                }
                if let p = projection {
                    longTermBlock(p, frequency: frequency)
                    if inspected == p.id { inspectEquation(p.equation) }
                }
                if let an = anchor {
                    tickButton(an)
                    if inspected == an.id { inspectBox(an) }
                }
            }
            .padding(.leading, 12)
        }
        .padding(.top, 22)
    }

    private func shortItemName(_ label: String) -> String {
        let base = label.replacingOccurrences(of: " " + ZaxinData.display.customizedMark, with: "")
        return base.components(separatedBy: "（").first ?? base
    }

    /// 刻度上的金色小圆点，压在竖向细线上
    private func scaleDot(_ active: Bool, top: CGFloat) -> some View {
        Circle()
            .fill(active ? ink : gold)
            .frame(width: active ? 6 : 5, height: active ? 6 : 5)
            .offset(x: -14.5)
            .padding(.top, top)
    }

    /// 每场景一行：左列上下（场景名 / 大数字与价签），右列上下（换一个 / 看全部 N 项）
    private func sceneBlock(_ scene: ZaxinData.Scene, amount: Double) -> some View {
        let ticks = sceneTicks(scene.id, amount: amount)
        let allOpen = expandedScenes.contains(scene.id)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(ticks) { tick in
                sceneRow(scene, tick)
                if inspected == tick.id { inspectBox(tick) }
            }
            if allOpen { sceneItemList(scene, amount: amount) }
        }
    }

    private func sceneRow(_ scene: ZaxinData.Scene, _ tick: ScaleTick) -> some View {
        let total = scene.items.count
        let open = expandedScenes.contains(scene.id)
        let isOpen = inspected == tick.id
        return HStack(alignment: .top, spacing: 0) {
            scaleDot(isOpen, top: 15)
            HStack(alignment: .top, spacing: 0) {
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        inspected = isOpen ? nil : tick.id
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(sceneHeading(scene.id))
                            .font(.caption2)
                            .foregroundStyle(pillText)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2.5)
                            .background(Capsule().fill(pill))
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(tick.value)
                                .font(.headline.weight(.medium))
                                .monospacedDigit()
                                .fixedSize()
                                .foregroundStyle(ink)
                            Text("\(shortItemName(tick.label)) · \(tick.note)")
                                .font(.caption2)
                                .foregroundStyle(ink3)
                                .lineLimit(1)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Spacer(minLength: 12)
                VStack(alignment: .trailing, spacing: 10) {
                    Text(" ").font(.caption2).opacity(0)
                    Button(open ? ZaxinData.copy.hideAllItems : ZaxinData.copy.viewAllItemsTemplate.replacingOccurrences(of: "{count}", with: "\(total)")) {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            if open { expandedScenes.remove(scene.id) } else { expandedScenes.insert(scene.id) }
                        }
                    }
                    .font(.caption2)
                    .foregroundStyle(ink3)
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
    }

    private func sceneItemList(_ scene: ZaxinData.Scene, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(store.conversions(for: scene, amount: amount)) { row in
                Button {
                    focus = row.id == "__rent" ? .ruler("monthly_rent") : .price(row.id)
                    showSettings = true
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(row.name).font(.caption).foregroundStyle(ink2)
                        Spacer(minLength: 4)
                        Text(row.value).font(.caption).monospacedDigit().foregroundStyle(ink)
                        Text(row.priceNote).font(.caption2).foregroundStyle(ink3)
                    }
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Text("\(scene.source) · \(scene.sourceDate)")
                .font(.caption2)
                .foregroundStyle(ink3)
                .padding(.top, 8)
        }
    }

    private func groupLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption2)
            .foregroundStyle(ink3)
            .tracking(1.0)
            .padding(.top, 12)
            .padding(.bottom, 2)
    }

    private func sceneLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption2)
            .foregroundStyle(ink2)
            .tracking(0.6)
            .padding(.top, 12)
            .padding(.bottom, 2)
    }

    private func tickButton(_ tick: ScaleTick) -> some View {
        let isOpen = inspected == tick.id
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                inspected = isOpen ? nil : tick.id
            }
        } label: {
            HStack(alignment: .top, spacing: 0) {
                scaleDot(isOpen, top: 13)
                VStack(alignment: .leading, spacing: 3) {
                    Text(tick.label)
                        .font(.caption2)
                        .foregroundStyle(ink3)
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(tick.value)
                            .font(.title3.weight(.medium))
                            .monospacedDigit()
                            .foregroundStyle(ink)
                        if !tick.sub.isEmpty {
                            Text(tick.sub)
                                .font(.subheadline)
                                .foregroundStyle(ink2)
                                .monospacedDigit()
                        }
                    }
                    Text(tick.note)
                        .font(.caption2)
                        .foregroundStyle(ink3)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // 点刻度 = 一行算式 + 一行出处 + 就地修正入口
    private func inspectBox(_ tick: ScaleTick) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(tick.label)
                .font(.caption)
                .foregroundStyle(ink2)
            Text(tick.equation)
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(ink)
            Text(tick.provenance)
                .font(.caption2)
                .foregroundStyle(ink2)
            if let exception = tick.exception, !exception.isEmpty {
                Text(exception)
                    .font(.caption2)
                    .foregroundStyle(ink2)
            }
            HStack(spacing: 16) {
                if let pid = tick.editablePriceID {
                    Button("改这个单价") { focus = .price(pid); showSettings = true }
                        .font(.caption2).foregroundStyle(ink).buttonStyle(.plain).underline()
                }
                if let rid = tick.editableRulerID {
                    Button("改这把尺") { focus = .ruler(rid); showSettings = true }
                        .font(.caption2).foregroundStyle(ink).buttonStyle(.plain).underline()
                }
                if tick.editablePriceID != nil || tick.editableRulerID != nil {
                    Button("看更多同类") {
                        expandedScenes.insert(sceneForTick(tick))
                        inspected = nil
                    }
                        .font(.caption2).foregroundStyle(ink2).buttonStyle(.plain)
                }
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(inspectBg)
        .overlay(alignment: .leading) {
            Rectangle().fill(divider).frame(width: 1)
        }
        .padding(.bottom, 8)
    }

    // 长期累积：仅显式频率触发，条件句 + 推算口径，不写总结句
    private func longTermBlock(_ p: AnnualProjection, frequency: String?) -> some View {
        let heading = ZaxinData.copy.groupLongTerm.replacingOccurrences(of: "{frequency}", with: frequency ?? "每天")
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                inspected = inspected == p.id ? nil : p.id
            }
        } label: {
            HStack(alignment: .top, spacing: 0) {
                scaleDot(inspected == p.id, top: 13)
                VStack(alignment: .leading, spacing: 4) {
                    Text(heading)
                        .font(.caption2)
                        .foregroundStyle(ink3)
                        .tracking(0.8)
                        .padding(.top, 10)
                    Text("\(ZaxinData.copy.annualPrefix) ¥\(ZaxinFormat.grouped(ZaxinFormat.number(p.total)))")
                        .font(.title3.weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(ink)
                    Text("\(p.rice) · \(p.work)")
                        .font(.subheadline)
                        .foregroundStyle(ink2)
                        .monospacedDigit()
                    Text(p.note)
                        .font(.caption2)
                        .foregroundStyle(ink3)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func inspectEquation(_ equation: String) -> some View {
        Text(equation)
            .font(.caption)
            .monospacedDigit()
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(inspectBg)
            .overlay(alignment: .leading) {
                Rectangle().fill(divider).frame(width: 1)
            }
            .padding(.bottom, 8)
    }

    private func sceneForTick(_ tick: ScaleTick) -> String {
        if let scene = ZaxinData.scenes.first(where: { $0.items.contains { $0.id == tick.id } }) {
            return scene.id
        }
        return "living"
    }

    private var rulerActionRow: some View {
        let allOpen = expandedScenes.count == ZaxinData.scenes.count
        return HStack {
            Button(store.rulerSummary) { focus = nil; showSettings = true }
                .font(.caption2)
                .foregroundStyle(ink3)
                .buttonStyle(.plain)
            Spacer()
            Button(allOpen ? "收起全部价签" : "展开全部价签") {
                withAnimation(.easeInOut(duration: 0.18)) {
                    expandedScenes = allOpen ? [] : Set(ZaxinData.scenes.map { $0.id })
                }
            }
            .font(.caption2)
            .foregroundStyle(ink2)
            .buttonStyle(.plain)
        }
        .padding(.top, 16)
        .overlay(alignment: .top) {
            Rectangle().fill(divider).frame(height: 1)
        }
    }

    private func copyRow(amount: Double) -> some View {
        Button(copied ? "已复制" : "复制结果") {
            var ticks: [ScaleTick] = []
            for scene in ZaxinData.scenes {
                ticks.append(contentsOf: sceneTicks(scene.id, amount: amount))
            }
            let workTicks = store.ticks(for: amount)
            if workTicks.count > 2 { ticks.append(workTicks[2]) }
            let lines = ticks.map {
                "\($0.label) \($0.value)\($0.sub.isEmpty ? "" : " " + $0.sub)"
            }
            UIPasteboard.general.string = "¥\(ZaxinFormat.money(amount))\n" + lines.joined(separator: "\n")
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copied = false }
        }
        .font(.caption2)
        .foregroundStyle(ink2)
        .buttonStyle(.plain)
        .padding(.top, 20)
    }
}
