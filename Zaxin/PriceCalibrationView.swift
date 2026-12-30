import SwiftUI

struct PriceCalibrationView: View {
    @EnvironmentObject var store: ZaxinStore
    @State private var sceneID: String
    @State private var keyword = ""
    @State private var initialItemID: String?

    init(initialItemID: String? = nil) {
        _initialItemID = State(initialValue: initialItemID)
        let sid = initialItemID.flatMap { id in
            ZaxinData.scenes.first { $0.items.contains(where: { $0.id == id }) }?.id
        } ?? "market"
        _sceneID = State(initialValue: sid)
    }

    private var scene: ZaxinData.Scene {
        ZaxinData.scenes.first { $0.id == sceneID } ?? ZaxinData.scenes[0]
    }

    private var searching: Bool {
        !keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        Form {
            Section {
                TextField("找一项，如：大米、教材、水", text: $keyword)
                    .font(.caption)
                if !searching {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(ZaxinData.scenes, id: \.id) { s in
                                Button(s.name) { sceneID = s.id }
                                    .font(.caption)
                                    .foregroundStyle(sceneID == s.id ? Color.primary : Color(uiColor: .tertiaryLabel))
                                    .buttonStyle(.plain)
                                    .underline(sceneID == s.id)
                            }
                        }
                    }
                }
            }

            if searching {
                Section("找到的项") {
                    ForEach(matchedItems, id: \.id) { item in
                        priceRow(item, sceneName: sceneName(for: item.id))
                    }
                    if matchedItems.isEmpty {
                        Text("没有这一项").font(.caption2).foregroundStyle(.tertiary)
                    }
                }
            } else {
                Section(scene.name) {
                    ForEach(scene.items, id: \.id) { item in
                        priceRow(item, sceneName: nil)
                    }
                }
                Section {
                    Text("\(scene.source) · \(scene.sourceDate)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .tint(.primary)
        .navigationTitle("改单价")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var matchedItems: [ZaxinData.SceneItem] {
        let q = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        return ZaxinData.sceneItems.filter { $0.name.localizedCaseInsensitiveContains(q) }
    }

    private func sceneName(for itemID: String) -> String {
        ZaxinData.scenes.first { $0.items.contains(where: { $0.id == itemID }) }?.name ?? ""
    }

    private func priceRow(_ item: ZaxinData.SceneItem, sceneName: String?) -> some View {
        let custom = store.state.priceOverrides[item.id] != nil
        let focused = initialItemID == item.id
        return EditableNumberRow(
            title: sceneName == nil ? item.name : "\(sceneName!) · \(item.name)",
            unit: "元 / \(item.displayUnit ?? item.unit)",
            value: store.priceOf(item.id),
            customMark: custom ? ZaxinData.display.customizedMark : "",
            onChange: { v in
                store.state.priceOverrides[item.id] = v
                store.persist()
            },
            onReset: custom ? {
                store.state.priceOverrides.removeValue(forKey: item.id)
                store.persist()
            } : nil
        )
        .listRowBackground(focused ? Color(uiColor: .secondarySystemBackground) : nil)
    }
}
