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
