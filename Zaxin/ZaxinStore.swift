import Foundation
import SwiftUI

// MARK: - 本地覆盖层（官方包只读，用户改动全部存本地）

struct CustomUnit: Codable, Identifiable {
    let id: String
    var name: String
    var price: Double
    var unit: String
    var note: String
}

struct UserState: Codable {
    var rulerOverrides: [String: Double] = [:]
    var priceOverrides: [String: Double] = [:]
    var customUnits: [CustomUnit] = []
    var anchorId: String? = nil
    var tailNote: Bool = true
    var baseVersion: String = ZaxinData.DataVersion
}

// MARK: - 解析结果

struct ParsedInput {
    var amount: Double? = nil
    var count: Int? = nil
    var countIsReal: Bool = false
    var frequency: String? = nil
    var annual: Double? = nil
    var hints: [String] = []
}

// MARK: - 刻度

struct ScaleTick: Identifiable {
    let id: String
    let label: String
    let value: String
    let sub: String
    let note: String           // 一行语义说明，不铺元数据
    let equation: String       // 一行算式
    let provenance: String     // 一行出处
    let exception: String?     // 仅学校刻度：有价签却由他人支付
    let editablePriceID: String?
    let editableRulerID: String?
}

struct SceneConversion: Identifiable {
    let id: String
    let name: String
    let value: String
    let priceNote: String
}

struct AnnualProjection: Identifiable {
    let id = "annual"
    let frequency: String
    let total: Double
    let equation: String
    let rice: String
    let work: String
    let note: String
}

// MARK: - 格式化

enum ZaxinFormat {
    static func number(_ v: Double) -> String {
        if v == v.rounded() { return String(format: "%.0f", v) }
        return String(format: "%.2f", v).replacingTrailingZeros()
    }

    static func money(_ v: Double) -> String {
        String(format: "%.2f", v)
    }

    static func quantity(_ v: Double, unit: String) -> String {
        guard v.isFinite, v > 0 else { return "—" }
        if ZaxinData.display.discreteUnits.contains(unit) {
            if v < 1 { return "<1 \(unit)" }
            let r = v.rounded()
            if abs(v - r) > 0.05 { return "约 \(grouped(String(Int(r)))) \(unit)" }
            return "\(grouped(String(Int(r)))) \(unit)"
        }
        let s: String
        if v >= 10 {
            s = grouped(String(format: "%.0f", v.rounded()))
        } else {
            var t = String(format: "%.1f", v)
            if t.hasSuffix(".0") { t = String(t.dropLast(2)) }
            if t == "0.0" { return "<0.1 \(unit)" }
            s = t
        }
        return "\(s) \(unit)"
    }

    static func workTime(_ hours: Double) -> String {
        guard hours.isFinite, hours > 0 else { return "—" }
        if hours < 1 {
            let m = (hours * 60).rounded()
            return m < 1 ? "<1 分钟" : "约 \(Int(m)) 分钟"
        }
        let totalMinutes = Int((hours * 60).rounded())
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        if hours >= 10 || m == 0 { return "约 \(grouped(String(h))) 小时" }
        return "约 \(h) 小时 \(m) 分钟"
    }

    static func grouped(_ s: String) -> String {
        let parts = s.split(separator: ".")
        let intStr = String(parts[0])
        var out = ""
        for (i, ch) in intStr.enumerated() {
            if i > 0 && (intStr.count - i) % 3 == 0 { out += "," }
            out.append(ch)
        }
        return parts.count > 1 ? out + "." + parts[1] : out
    }
}

private extension String {
    func replacingTrailingZeros() -> String {
        var s = self
        while s.hasSuffix("0") { s = String(s.dropLast()) }
        if s.hasSuffix(".") { s = String(s.dropLast()) }
        return s
    }
}

// MARK: - 离线轻量级解析

enum ZaxinParser {
    static func parse(_ text: String) -> ParsedInput {
        let t = normalize(text.trimmingCharacters(in: .whitespacesAndNewlines))
        var res = ParsedInput()
        guard !t.isEmpty else { return res }
        var idx = -1

        if let (count, unitPrice, matchRange) = matchMultiplicity(t) {
            res.amount = Double(count) * unitPrice
            res.count = count
            res.countIsReal = true
            idx = t.distance(from: t.startIndex, to: matchRange.lowerBound)
            res.hints.append("按 ¥\(ZaxinFormat.number(res.amount!)) 一笔计算 · 显示 \(count) 笔原文口径")
        } else {
            let matches = matchAmounts(t)
            let first: (value: Double, range: Range<String.Index>)?
            if let m = matches.first {
                first = m
            } else {
                first = matchBareAmount(t)
            }
            guard let hit = first else { return res }
            res.amount = hit.value
            idx = t.distance(from: t.startIndex, to: hit.range.lowerBound)
            if matches.count >= 2 {
                res.hints.append("按 ¥\(ZaxinFormat.money(hit.value)) 计算 · 一句话只算一笔")
            }
        }

        let clause = clauseContaining(t, at: idx)
        let found = matchFrequency(clause)
        if found.count == 1 {
            res.frequency = found[0].label
            res.annual = res.amount! * Double(found[0].times)
        } else if found.count > 1 {
            res.hints.append("频率未识别 · 仅按单次计算")
        }
        return res
    }

    /// 全角数字、全角空格与常见货币符号归一，避免输入法上屏的全角字符读不出金额
    private static func normalize(_ s: String) -> String {
        var out = ""
        for ch in s {
            switch ch {
            case "０": out.append("0")
            case "１": out.append("1")
            case "２": out.append("2")
            case "３": out.append("3")
            case "４": out.append("4")
            case "５": out.append("5")
            case "６": out.append("6")
            case "７": out.append("7")
            case "８": out.append("8")
            case "９": out.append("9")
            case "．": out.append(".")
            case "\u{3000}": out.append(" ")
            case "￥": out.append("¥")
            default: out.append(ch)
            }
        }
        return out
    }

    private static func matchMultiplicity(_ t: String) -> (Int, Double, Range<String.Index>)? {
        let pattern = "(\\d+)\\s*次\\s*[¥￥]?\\s*(\\d+(?:\\.\\d+)?)\\s*(?:元)?"
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let m = regex.firstMatch(in: t, range: NSRange(t.startIndex..., in: t)),
              let r1 = Range(m.range(at: 1), in: t),
              let r2 = Range(m.range(at: 2), in: t),
              let count = Int(t[r1]),
              let price = Double(t[r2]),
              count > 0, price > 0, String(count).count <= 3 else { return nil }
        return (count, price, m.range(at: 0).location >= 0 ? Range(m.range, in: t)! : r1)
    }

    private static func matchAmounts(_ t: String) -> [(value: Double, range: Range<String.Index>)] {
        // 支持：¥20 / ￥20 / RMB 20 / 人民币20 / 20元 / 20块 / 20块钱 / ¥50,000 / 二十元 / 两百块
        let num = "(\\d{1,3}(?:,\\d{3})+(?:\\.\\d+)?|\\d+(?:\\.\\d+)?)"
        let patterns = [
            "(?:¥|￥|RMB|人民币)\\s*" + num,
            num + "\\s*(?:块钱|块|元|圆)",
            "([零〇一二两三四五六七八九十百千万]+(?:点[零〇一二两三四五六七八九]+)?)\\s*(?:块钱|块|元|圆)"
        ]
        var out: [(Double, Range<String.Index>)] = []
        let ns = t as NSString
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { continue }
            for m in regex.matches(in: t, range: NSRange(location: 0, length: ns.length)) {
                let g = m.range(at: 1)
                guard g.location != NSNotFound,
                      let r = Range(g, in: t),
                      let full = Range(m.range, in: t) else { continue }
                let raw = String(t[r])
                let v: Double?
                if let d = Double(raw.replacingOccurrences(of: ",", with: "")) {
                    v = d
                } else if let cn = parseChineseNumber(raw) {
                    v = cn
                } else {
                    v = nil
                }
                if let value = v, value.isFinite, value > 0 {
                    out.append((value, full))
                }
            }
        }
        return out.sorted(by: { (a, b) in a.1.lowerBound < b.1.lowerBound })
    }

    // 仅当整句没有货币标记、且只有一个裸数字时，把它当金额；后面跟量词（次/包/年/公里等）则不算
    private static func matchBareAmount(_ t: String) -> (Double, Range<String.Index>)? {
        let pattern = "(?<![\\d.,])(\\d{1,3}(?:,\\d{3})+(?:\\.\\d+)?|\\d+(?:\\.\\d+)?)(?![\\d.,])"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ms = regex.matches(in: t, range: NSRange(t.startIndex..., in: t))
        guard ms.count == 1,
              let r = Range(ms[0].range(at: 1), in: t),
              let full = Range(ms[0].range, in: t),
              let v = Double(t[r].replacingOccurrences(of: ",", with: "")), v.isFinite, v > 0 else { return nil }
        let after = t[full.upperBound...]
        let forbidden = "次包杯瓶盒支根本斤袋天年月个人张场份公里小时分钟岁页套笔罐"
        if let first = after.first, forbidden.contains(first) { return nil }
        return (v, full)
    }

    private static func parseChineseNumber(_ s: String) -> Double? {
        let digits: [Character: Double] = [
            "零": 0, "〇": 0, "一": 1, "二": 2, "两": 2, "三": 3, "四": 4,
            "五": 5, "六": 6, "七": 7, "八": 8, "九": 9
        ]
        var total = 0.0, section = 0.0, number = 0.0
        var hasDigit = false
        for ch in s {
            if let d = digits[ch] {
                number = d
                hasDigit = true
            } else if ch == "十" {
                section += (number == 0 ? 1 : number) * 10
                number = 0
            } else if ch == "百" {
                section += (number == 0 ? 1 : number) * 100
                number = 0
            } else if ch == "千" {
                section += (number == 0 ? 1 : number) * 1000
                number = 0
            } else if ch == "万" {
                total += (section + number) * 10000
                section = 0
                number = 0
            } else {
                return nil
            }
        }
        guard hasDigit else { return nil }
        let v = total + section + number
        return v > 0 ? v : nil
    }

    private static func clauseContaining(_ t: String, at idx: Int) -> String {
        let pattern = "[，。；、！？,\\.\\;!?]|不过|然而|但(?=[\\u4e00-\\u9fa5])"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return t }
        let ns = t as NSString
        let u16Count = ns.length
        var start = 0
        for m in regex.matches(in: t, range: NSRange(location: 0, length: u16Count)) {
            if idx >= start && idx < m.range.location {
                return ns.substring(with: NSRange(location: start, length: m.range.location - start))
            }
            start = m.range.location + m.range.length
        }
        return ns.substring(with: NSRange(location: min(start, u16Count), length: max(0, u16Count - min(start, u16Count))))
    }

    private static func matchFrequency(_ clause: String) -> [(label: String, times: Int)] {
        let words = ZaxinData.frequencyWords.flatMap { f in f.words.map { (word: $0, label: f.label, times: f.timesPerYear) } }
            .sorted { $0.word.count > $1.word.count }
        var found: [(String, Int)] = []
        for w in words where clause.contains(w.word) {
            if !found.contains(where: { $0.0 == w.label }) { found.append((w.label, w.times)) }
        }
        return found
    }
}

// MARK: - 状态与换算

@MainActor
final class ZaxinStore: ObservableObject {
    @AppStorage("zaxin.userState") private var storedJSON: String = ""
    @Published var state: UserState

    init() {
        state = UserState()
        if let s = UserDefaults.standard.string(forKey: "zaxin.userState"),
           let data = s.data(using: .utf8),
           let decoded = try? JSONDecoder().decode(UserState.self, from: data) {
            state = decoded
        }
    }

    func persist() {
        guard let data = try? JSONEncoder().encode(state),
              let s = String(data: data, encoding: .utf8) else { return }
        storedJSON = s
    }

    func rulerValue(_ id: String) -> Double {
        if let v = state.rulerOverrides[id], v.isFinite, v > 0 { return v }
        return ZaxinData.rulerValue(id)
    }

    func priceOf(_ id: String) -> Double {
        if let v = state.priceOverrides[id], v.isFinite, v > 0 { return v }
        return ZaxinData.sceneItems.first { $0.id == id }?.price ?? 0
    }

    var hourly: Double {
        rulerValue("monthly_income") / (rulerValue("work_days_per_month") * rulerValue("work_hours_per_day"))
    }
    var dailyWage: Double { rulerValue("monthly_income") / rulerValue("work_days_per_month") }
    var dailyRent: Double { rulerValue("monthly_rent") / 30.0 }
    var noPain: Double { rulerValue("no_pain_threshold") }
    var bagJin: Double { rulerValue("bag_jin") }
    var semesterBooks: Double { rulerValue("semester_books") }

    var textbookAvg: Double {
        if let v = state.priceOverrides["textbook_avg"], v.isFinite, v > 0 { return v }
        let sum = ZaxinData.textbookIDs.reduce(0.0) { $0 + priceOf($1) }
        return sum / Double(ZaxinData.textbookIDs.count)
    }

    var groupPrice: Double {
        if state.priceOverrides["textbook_avg"] != nil { return textbookAvg * semesterBooks }
        let sum = ZaxinData.textbookIDs.reduce(0.0) { $0 + priceOf($1) }
        return semesterBooks == 6 ? sum : textbookAvg * semesterBooks
    }

    var anchor: CustomUnit? {
        state.customUnits.first { $0.id == state.anchorId }
    }

    var rulerSummary: String {
        "当前尺 · 月薪 ¥\(ZaxinFormat.number(rulerValue("monthly_income"))) · 调整"
    }

    /// 三个主刻度：物的价值（菜场、学校）与时间的价值（劳动）
    func ticks(for amount: Double) -> [ScaleTick] {
        let a = ZaxinFormat.grouped(ZaxinFormat.number(amount))
        let rice = priceOf("rice"), avg = textbookAvg
        let riceText = rice > 0 ? ZaxinFormat.quantity(amount / rice, unit: "斤") : "—"
        let market = ScaleTick(
            id: "market", label: "菜场", value: "\(riceText)大米", sub: "",
            note: "苏北大米（二级）",
            equation: "¥\(a) ÷ ¥\(ZaxinFormat.number(rice)) = \(riceText)",
            provenance: "\(authorityLabel("rice")) · \(ZaxinData.UnifiedRegion) \(ZaxinData.UnifiedDate)",
            exception: nil, editablePriceID: "rice", editableRulerID: nil)

        let books = avg > 0 ? ZaxinFormat.quantity(amount / avg, unit: "本") : "—"
        let school = ScaleTick(
            id: "school", label: "学校", value: "\(books)教材", sub: "",
            note: "一年级上册 \(Int(semesterBooks)) 本样书 · 按零售价约合",
            equation: "¥\(a) ÷ ¥\(String(format: "%.2f", avg)) = \(books)",
            provenance: "政府核定零售价 · 江苏 2025–2026 学年",
            exception: ZaxinData.SchoolSourceException,
            editablePriceID: "textbook_avg", editableRulerID: nil)

        let work = hourly > 0 ? ZaxinFormat.workTime(amount / hourly) : "—"
        let worktime = ScaleTick(
            id: "worktime", label: "劳动", value: work, sub: "",
            note: "按到手月薪与计薪口径",
            equation: "¥\(a) ÷ ¥\(String(format: "%.2f", hourly)) = \(work)",
            provenance: "月薪 ¥\(ZaxinFormat.number(rulerValue("monthly_income"))) · \(ZaxinFormat.number(rulerValue("work_days_per_month"))) 计薪日 × \(ZaxinFormat.number(rulerValue("work_hours_per_day"))) 小时",
            exception: nil, editablePriceID: nil, editableRulerID: "monthly_income")

        return [market, school, worktime]
    }

    /// 仅当输入句明确命中频率词时生成年度累积；不默认每天，不写评价句
    func annualProjection(for amount: Double, parsed: ParsedInput) -> AnnualProjection? {
        guard let freq = parsed.frequency, let total = parsed.annual, total.isFinite, total > 0 else { return nil }
        let rice = priceOf("rice")
        let riceText = rice > 0 ? "\(ZaxinFormat.quantity(total / rice, unit: "斤"))大米" : "—"
        let workText = hourly > 0 ? "\(ZaxinFormat.workTime(total / hourly))劳动" : "—"
        let times = amount > 0 ? Int((total / amount).rounded()) : 0
        let note = ZaxinData.copy.annualNoteTemplate
            .replacingOccurrences(of: "{frequency}", with: freq)
            .replacingOccurrences(of: "{amount}", with: ZaxinFormat.number(amount))
        return AnnualProjection(
            frequency: freq, total: total,
            equation: "¥\(ZaxinFormat.number(amount)) × \(times) = ¥\(ZaxinFormat.grouped(ZaxinFormat.number(total)))",
            rice: riceText, work: workText, note: note)
    }

    func anchorTick(for amount: Double) -> ScaleTick? {
        guard let an = anchor, an.price > 0 else { return nil }
        let anchorValue = ZaxinFormat.quantity(amount / an.price, unit: an.unit)
        return ScaleTick(
            id: "unbought_anchor", label: "对照锚点",
            value: "\(anchorValue) \(an.name)", sub: "",
            note: "已自定 · ¥\(ZaxinFormat.number(an.price)) / \(an.unit)",
            equation: "¥\(ZaxinFormat.grouped(ZaxinFormat.number(amount))) ÷ ¥\(ZaxinFormat.number(an.price)) = \(anchorValue)",
            provenance: "已自定 · ¥\(ZaxinFormat.number(an.price)) / \(an.unit)",
            exception: nil, editablePriceID: nil, editableRulerID: nil)
    }

    func conversions(for scene: ZaxinData.Scene, amount: Double) -> [SceneConversion] {
        var out: [SceneConversion] = []
        if scene.id == "living" {
            let days = dailyRent > 0 ? ZaxinFormat.quantity(amount / dailyRent, unit: "天") : "—"
            out.append(SceneConversion(id: "__rent", name: "日均房租对照（按30天）", value: days, priceNote: "¥\(ZaxinFormat.money(dailyRent))/天"))
        }
        for it in scene.items {
            let p = priceOf(it.id)
            let valUnit = it.id == "taxi_start" ? "次起步" : it.unit
            let val = p > 0 ? ZaxinFormat.quantity(amount / p, unit: valUnit) : "—"
            let custom = state.priceOverrides[it.id] != nil ? " " + ZaxinData.display.customizedMark : ""
            out.append(SceneConversion(id: it.id, name: it.name + custom, value: val,
                                       priceNote: "¥\(ZaxinFormat.money(p))/\(it.displayUnit ?? it.unit)"))
        }
        return out
    }

    /// 场景内单个价签刻度：固定分组使用，含算式、出处与就地改价入口
    func itemTick(_ id: String, amount: Double) -> ScaleTick? {
        guard let item = ZaxinData.sceneItems.first(where: { $0.id == id }) else { return nil }
        let p = priceOf(id)
        let scene = ZaxinData.scenes.first { $0.items.contains { $0.id == id } }
        let unit = id == "taxi_start" ? "次起步" : (item.displayUnit ?? item.unit)
        let quantityUnit = id == "taxi_start" ? "次起步" : item.unit
        let val = p > 0 ? ZaxinFormat.quantity(amount / p, unit: quantityUnit) : "—"
        let custom = state.priceOverrides[id] != nil ? " " + ZaxinData.display.customizedMark : ""
        let a = ZaxinFormat.grouped(ZaxinFormat.number(amount))
        let authority = authorityLabel(id)
        let date = item.sourceDate ?? scene?.sourceDate ?? ZaxinData.UnifiedDate
        let region = scene?.sourceRegion ?? ZaxinData.UnifiedRegion
        let provenance = [authority, region, date].filter { !$0.isEmpty }.joined(separator: " · ")
        return ScaleTick(
            id: id,
            label: item.name + custom,
            value: val,
            sub: "",
            note: "¥\(ZaxinFormat.money(p))/\(unit)",
            equation: "¥\(a) ÷ ¥\(ZaxinFormat.money(p))/\(unit) = \(val)",
            provenance: provenance,
            exception: item.note,
            editablePriceID: id,
            editableRulerID: nil)
    }

    func authorityLabel(_ itemID: String) -> String {
        guard let item = ZaxinData.sceneItems.first(where: { $0.id == itemID }),
              let key = item.priceAuthority else { return "" }
        return ZaxinData.priceAuthorityLabels[key] ?? ""
    }

    func addTemplate(_ t: ZaxinData.CustomUnitTemplate) {
        let u = CustomUnit(id: "u_\(UUID().uuidString)", name: t.name, price: t.price, unit: t.unit, note: t.note)
        state.customUnits.append(u)
        if state.anchorId == nil { state.anchorId = u.id }
        persist()
    }

    func addUnit(name: String, price: Double, unit: String) {
        guard !name.isEmpty, price > 0, !unit.isEmpty else { return }
        let u = CustomUnit(id: "u_\(UUID().uuidString)", name: name, price: price, unit: unit, note: "用户自建，自报示例")
        state.customUnits.append(u)
        if state.anchorId == nil { state.anchorId = u.id }
        persist()
    }

    func restorePrices() {
        state.rulerOverrides = [:]
        state.priceOverrides = [:]
        persist()
    }

    func clearAll() {
        state = UserState(tailNote: state.tailNote)
        persist()
    }

    func exportJSON() -> String {
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? enc.encode(state), let s = String(data: data, encoding: .utf8) else { return "{}" }
        return s
    }

    func importJSON(_ text: String) -> Bool {
        guard let data = text.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(UserState.self, from: data) else { return false }
        state = decoded
        persist()
        return true
    }
}
