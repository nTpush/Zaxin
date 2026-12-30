import SwiftUI
import UniformTypeIdentifiers

enum SettingsFocus: Equatable {
    case ruler(String)
    case price(String)
}

struct EditableNumberRow: View {
    let title: String
    let unit: String
    let value: Double
    let editable: Bool
    let customMark: String
    let onChange: (Double) -> Void
    let onReset: (() -> Void)?

    @State private var text: String

    init(title: String, unit: String, value: Double, editable: Bool = true,
         customMark: String = "",
         onChange: @escaping (Double) -> Void, onReset: (() -> Void)? = nil) {
        self.title = title
        self.unit = unit
        self.value = value
        self.editable = editable
        self.customMark = customMark
        self.onChange = onChange
        self.onReset = onReset
        _text = State(initialValue: ZaxinFormat.number(value))
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(title).font(.body)
            if !customMark.isEmpty {
                Text(customMark).font(.caption2).foregroundStyle(.tertiary)
            }
            Spacer(minLength: 6)
            if editable {
                TextField("数值", text: $text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .font(.body)
                    .monospacedDigit()
                    .frame(width: 84)
                    .onChange(of: text) { _, new in
                        if let v = Double(new), v.isFinite, v > 0 { onChange(v) }
                    }
                    .onChange(of: value) { _, new in
                        text = ZaxinFormat.number(new)
                    }
                if onReset != nil {
                    Button("恢复") { onReset?() }
                        .font(.caption2).foregroundStyle(.tertiary).buttonStyle(.plain)
                }
            } else {
                Text(text).font(.body).monospacedDigit().foregroundStyle(.secondary)
            }
            Text(unit).font(.caption2).foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var text: String
    init(text: String) { self.text = text }
    init(configuration: ReadConfiguration) throws {
        text = String(data: configuration.file.regularFileContents ?? Data(), encoding: .utf8) ?? ""
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: text.data(using: .utf8) ?? Data())
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: ZaxinStore
    @State private var initialFocus: SettingsFocus?
    @State private var showCalibration = false
    @State private var calibrationItemID: String? = nil
    @State private var showExport = false
    @State private var showImport = false
    @State private var restoreDialog: String? = nil
    @State private var newName = ""
    @State private var newPrice = ""
    @State private var newUnit = ""
    @State private var importMessage = ""

    init(focus: SettingsFocus? = nil) {
        _initialFocus = State(initialValue: focus)
    }

    var body: some View {
        Form {
            myRulersSection
            priceSection
            anchorSection
            aboutSection
            informationSection
        }
        .tint(.primary)
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let f = initialFocus, case .price(let id) = f {
                calibrationItemID = id
                showCalibration = true
                initialFocus = nil
            }
        }
        .navigationDestination(isPresented: $showCalibration) {
            PriceCalibrationView(initialItemID: calibrationItemID)
        }
        .confirmationDialog("确认操作", isPresented: Binding(
            get: { restoreDialog != nil },
            set: { if !$0 { restoreDialog = nil } }
        )) {
            Button("确认") { confirmRestore() }
            Button("取消", role: .cancel) { restoreDialog = nil }
        } message: {
            Text(restoreMessage)
        }
        .fileExporter(isPresented: $showExport, document: BackupDocument(text: store.exportJSON()),
                      contentType: .json, defaultFilename: "zaxin-backup") { _ in }
        .fileImporter(isPresented: $showImport, allowedContentTypes: [.json]) { result in
            handleImport(result)
        }
    }

    // 只放「我」的假设，法定口径另作一行说明，不把 6 条 ruler 全列成表
    private var myRulersSection: some View {
        Section("我的尺") {
            ForEach(myRulerIDs, id: \.self) { id in
                if let r = ZaxinData.rulers.first(where: { $0.id == id }) {
                    rulerRow(r)
                }
            }
            Text("计薪日 21.75 天 · 每天 8 小时 · 日租按 30 天折算")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
    }

    private var myRulerIDs: [String] {
        ["monthly_income", "monthly_rent", "bag_jin", "semester_books", "no_pain_threshold"]
    }

    private func rulerRow(_ r: ZaxinData.Ruler) -> some View {
        let custom = store.state.rulerOverrides[r.id] != nil
        let focused: Bool = {
            if let f = initialFocus, case .ruler(let id) = f { return id == r.id }
            return false
        }()
        return EditableNumberRow(
            title: r.name, unit: r.unit, value: store.rulerValue(r.id),
            editable: r.editable,
            customMark: custom ? ZaxinData.display.customizedMark : "",
            onChange: { v in
                store.state.rulerOverrides[r.id] = v
                store.persist()
            },
            onReset: custom ? {
                store.state.rulerOverrides.removeValue(forKey: r.id)
                store.persist()
            } : nil
        )
        .listRowBackground(focused ? Color(uiColor: .secondarySystemBackground) : nil)
    }

    private var priceSection: some View {
        Section("改某个价") {
            NavigationLink("按名称找一项") { PriceCalibrationView() }
                .foregroundStyle(.primary)
        }
    }

    private var anchorSection: some View {
        Section("对照锚点") {
            ForEach(store.state.customUnits) { u in
                CustomUnitEditorRow(store: store, unit: u)
            }
            if !hasAnchorTemplate {
                Button("添加「当时没买的那件」¥299 / 件") {
                    if let t = ZaxinData.customUnitTemplates.first(where: { $0.name == "当时没买的那件" }) {
                        store.addTemplate(t)
                    }
                }
                .font(.caption)
                .foregroundStyle(.primary)
            }
            VStack(alignment: .leading, spacing: 6) {
                TextField("名字", text: $newName).font(.caption)
                HStack {
                    TextField("价格 ¥", text: $newPrice).keyboardType(.decimalPad).frame(width: 90)
                    TextField("单位", text: $newUnit).frame(width: 80)
                    Spacer()
                    Button("添加") { addNewUnit() }
                        .font(.caption).buttonStyle(.plain)
                }
            }
        }
    }

    private var hasAnchorTemplate: Bool {
        store.state.customUnits.contains { $0.name == "当时没买的那件" }
    }

    private func addNewUnit() {
        guard let p = Double(newPrice), p > 0 else { return }
        store.addUnit(name: newName, price: p, unit: newUnit)
        newName = ""
        newPrice = ""
        newUnit = ""
    }

    private var aboutSection: some View {
        Section("关于这份数据") {
            infoRow("版本", "\(ZaxinData.DataVersion) · \(ZaxinData.dataVersionNote.date)")
            infoRow("基准", "\(ZaxinData.UnifiedRegion) · \(ZaxinData.UnifiedDate)")
            DisclosureGroup("定价方式") {
                ForEach(authorityKeys, id: \.self) { k in
                    infoRow(ZaxinData.priceAuthorityLabels[k] ?? k, k)
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
            DisclosureGroup("数据来源（\(ZaxinData.extensionSources.count)）") {
                ForEach(ZaxinData.extensionSources.indices, id: \.self) { i in
                    sourceRow(i)
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
            DisclosureGroup("恢复与备份") {
                Button(ZaxinData.userDataPolicy.restoreLevels[0].name) { restoreDialog = "prices" }
                    .foregroundStyle(.primary)
                Button(ZaxinData.userDataPolicy.restoreLevels[1].name) { restoreDialog = "all" }
                    .foregroundStyle(.primary)
                Button("导出本地备份 JSON") { showExport = true }
                    .foregroundStyle(.primary)
                Button("导入本地备份 JSON") { showImport = true }
                    .foregroundStyle(.primary)
                if !importMessage.isEmpty {
                    Text(importMessage).font(.caption2).foregroundStyle(.tertiary)
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }

    private var informationSection: some View {
        Section("了解扎心") {
            NavigationLink("使用说明") { UsageGuideView() }
                .foregroundStyle(.primary)
            NavigationLink("隐私政策") { PrivacyPolicyView() }
                .foregroundStyle(.primary)
            NavigationLink("支持与联系") { SupportView() }
                .foregroundStyle(.primary)
            NavigationLink("关于扎心") { AboutZaxinView() }
                .foregroundStyle(.primary)
        }
    }

    private var authorityKeys: [String] {
        ZaxinData.priceAuthorityLabels.keys.sorted()
    }

    private func sourceRow(_ index: Int) -> some View {
        let s = ZaxinData.extensionSources[index]
        let tail = s.note == nil ? "" : " · " + s.note!
        return Text(s.name + tail)
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .padding(.vertical, 2)
    }

    private var restoreMessage: String {
        if restoreDialog == "prices" { return ZaxinData.userDataPolicy.restoreLevels[0].effect }
        return ZaxinData.userDataPolicy.restoreLevels[1].effect
    }

    private func confirmRestore() {
        if restoreDialog == "prices" { store.restorePrices() }
        if restoreDialog == "all" { store.clearAll() }
        restoreDialog = nil
    }

    private func handleImport(_ result: Result<URL, Error>) {
        guard case .success(let url) = result,
              let data = try? Data(contentsOf: url),
              let text = String(data: data, encoding: .utf8) else { return }
        importMessage = store.importJSON(text) ? "已导入本地备份" : "文件格式不正确"
    }

    private func infoRow(_ k: String, _ v: String) -> some View {
        HStack(alignment: .top) {
            Text(k).font(.caption2).foregroundStyle(.secondary)
            Spacer()
            Text(v).font(.caption2).foregroundStyle(.tertiary).multilineTextAlignment(.trailing)
        }
    }
}

struct CustomUnitEditorRow: View {
    @ObservedObject var store: ZaxinStore
    let unit: CustomUnit
    @State private var priceText: String

    init(store: ZaxinStore, unit: CustomUnit) {
        self.store = store
        self.unit = unit
        _priceText = State(initialValue: ZaxinFormat.number(unit.price))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("名称", text: nameBinding).font(.body)
            HStack {
                TextField("价格", text: $priceText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 90)
                    .monospacedDigit()
                    .onChange(of: priceText) { _, new in
                        if let p = Double(new), p > 0 { update { $0.price = p } }
                    }
                    .onChange(of: unit.price) { _, new in
                        priceText = ZaxinFormat.number(new)
                    }
                TextField("单位", text: unitBinding).frame(width: 60)
                Spacer()
                Text(ZaxinData.display.customizedMark).font(.caption2).foregroundStyle(.tertiary)
            }
            HStack(spacing: 14) {
                Button(isAnchor ? "取消对照" : "用它当尺") { toggleAnchor() }
                Button("删除") { removeUnit() }
            }
            .font(.caption2).foregroundStyle(.secondary).buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private var isAnchor: Bool { store.state.anchorId == unit.id }

    private var nameBinding: Binding<String> {
        Binding(get: { store.state.customUnits.first { $0.id == unit.id }?.name ?? "" },
                set: { v in update { $0.name = v } })
    }
    private var unitBinding: Binding<String> {
        Binding(get: { store.state.customUnits.first { $0.id == unit.id }?.unit ?? "" },
                set: { v in update { $0.unit = v } })
    }
    private func update(_ mutate: (inout CustomUnit) -> Void) {
        guard let i = store.state.customUnits.firstIndex(where: { $0.id == unit.id }) else { return }
        mutate(&store.state.customUnits[i])
        store.persist()
    }
    private func toggleAnchor() {
        store.state.anchorId = isAnchor ? nil : unit.id
        store.persist()
    }
    private func removeUnit() {
        store.state.customUnits.removeAll { $0.id == unit.id }
        if store.state.anchorId == unit.id { store.state.anchorId = nil }
        store.persist()
    }
}

// MARK: - 上架说明页面（与设置同文件，避免漏配 Target Membership）

struct InfoSection: Identifiable {
    let id = UUID()
    let title: String
    let body: String
}

struct InfoPage: View {
    let title: String
    let intro: String?
    let sections: [InfoSection]
    let footer: String?

    init(title: String, intro: String? = nil, sections: [InfoSection], footer: String? = nil) {
        self.title = title
        self.intro = intro
        self.sections = sections
        self.footer = footer
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                if let intro {
                    Text(intro)
                        .font(.title3.weight(.medium))
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(sections) { section in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(section.title)
                            .font(.headline)
                        Text(section.body)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                }
                if let footer {
                    Text(footer)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .background(Color(uiColor: .systemBackground))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct UsageGuideView: View {
    var body: some View {
        InfoPage(
            title: "使用说明",
            intro: "说一句刚花的钱，看看它在生活里的分量。",
            sections: [
                InfoSection(title: "1. 说一句", body: "在首页输入一笔消费，例如「我打车回家花了 16 元」，再点「换算成生活」。也可以直接点一条推荐例句。"),
                InfoSection(title: "2. 看一把尺", body: "结果会把这笔金额换算成菜场、学校、工时等生活尺度。点刻度，可以查看公式、单价、定价方式和来源。"),
                InfoSection(title: "3. 改成自己的尺", body: "在设置里修改收入、房租和单价，也可以添加自定义生活单位。你的修改只保存在本机。"),
                InfoSection(title: "一句话，只算一笔", body: "一句话包含多个金额时，默认只取第一笔；频率只在与金额相关的分句内识别。支持「次数 × 单价」合并为一笔计算。"),
                InfoSection(title: "关于价格", body: "价格不是实时行情。当前数据以江苏兴化城区为统一地区，基准日为 2026 年 11 月 30 日。换算用于理解量级，不构成消费或投资建议。")
            ]
        )
    }
}

struct PrivacyPolicyView: View {
    var body: some View {
        InfoPage(
            title: "隐私政策",
            intro: "扎心是一款离线、单机的 App。你不需要注册，也不需要把任何个人信息交给我们。",
            sections: [
                InfoSection(title: "我们不收集什么", body: "扎心不收集、上传或分享可识别个人身份的信息；没有账号、广告、行为分析、第三方统计或用户跟踪，也不申请定位、通讯录、相册、麦克风等权限。"),
                InfoSection(title: "你输入的句子", body: "首页输入的消费句子只在本机即时解析，用于当次换算。App 不保存输入历史，也不把句子发送到服务器。"),
                InfoSection(title: "保存在本机的数据", body: "你修改的尺子、单价、自定义生活单位和相关偏好，会使用系统提供的本地存储保存在设备上，仅用于下次打开时恢复这些设置。"),
                InfoSection(title: "复制与备份", body: "复制结果时，文本会进入系统剪贴板，请按系统规则自行管理。导出或导入备份只在你主动操作时通过系统文件界面进行；备份文件保存在你选择的位置，App 不会自动上传。"),
                InfoSection(title: "第三方服务与网络", body: "当前版本不接入第三方 SDK，不设置 Cookie，也没有自己的服务器。网页版隐私政策和支持页面由 GitHub Pages 提供；访问网页时，GitHub 可能按其自身政策处理必要的访问日志。"),
                InfoSection(title: "删除数据", body: "可以在设置的「恢复与备份」中恢复默认。删除 App 会删除其应用容器内的本地数据；你已经主动导出的备份文件不受影响，需要自行删除。"),
                InfoSection(title: "政策更新", body: "如果未来的功能改变数据处理方式，我们会同步更新本页及 App 内说明，并标注新的更新日期。")
            ],
            footer: "更新日期：2026 年 12 月 30 日\n联系与反馈：github.com/nTpush/Zaxin/issues"
        )
    }
}

struct SupportView: View {
    var body: some View {
        InfoPage(
            title: "支持与联系",
            intro: "遇到问题，或有一个想让扎心理解的说法，都可以告诉我们。",
            sections: [
                InfoSection(title: "提交问题", body: "请在扎心的 GitHub 仓库 Issues 中提交问题或建议：\ngithub.com/nTpush/Zaxin/issues\n\n为了更快定位，请附上 App 版本、设备与系统版本、操作步骤和截图。请不要上传备份文件或其他包含个人信息的材料。"),
                InfoSection(title: "没有换算结果", body: "确认句子中包含一个明确的正数金额，例如「¥16」「16 元」或「花了 16」。一句话只计算一笔消费。"),
                InfoSection(title: "价格为什么不一样", body: "扎心使用固定参考价，不承诺与你所在地区或当下价格一致。你可以在设置中修改单价，让它更接近自己的生活。"),
                InfoSection(title: "设置会保存在哪里", body: "所有自定义内容只保存在本机。换机或删除 App 前，可先在设置中导出本地 JSON 备份。")
            ],
            footer: "支持网页：https://ntpush.github.io/Zaxin/support.html"
        )
    }
}

struct AboutZaxinView: View {
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    var body: some View {
        InfoPage(
            title: "关于扎心",
            intro: "扎心 · Life, Instead\nMoney, translated into life.",
            sections: [
                InfoSection(title: "钱是抽象的，生活不是", body: "扎心把一笔消费翻译回白菜、教材、工时和生活里的其他去处。扎的是抽象，不是人；不评判，也不替你下结论。"),
                InfoSection(title: "一把有限的尺", body: "它只量有价签的部分。价格与来源可以查看，个人尺度可以修改，剩余的判断留给你。"),
                InfoSection(title: "离线而克制", body: "没有账号、推送、排行榜和实时行情。你输入的内容不留历史，修改只存本机。")
            ],
            footer: "App 版本 \(appVersion) · 数据版本 \(ZaxinData.DataVersion)\n数据地区：\(ZaxinData.UnifiedRegion)\n价格基准日：\(ZaxinData.UnifiedDate)"
        )
    }
}
