import SwiftUI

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
    var body: some View {
        InfoPage(
            title: "关于扎心",
            intro: "扎心 · Life, Instead\nMoney, translated into life.",
            sections: [
                InfoSection(title: "钱是抽象的，生活不是", body: "扎心把一笔消费翻译回白菜、教材、工时和生活里的其他去处。扎的是抽象，不是人；不评判，也不替你下结论。"),
                InfoSection(title: "一把有限的尺", body: "它只量有价签的部分。价格与来源可以查看，个人尺度可以修改，剩余的判断留给你。"),
                InfoSection(title: "离线而克制", body: "没有账号、推送、排行榜和实时行情。你输入的内容不留历史，修改只存本机。")
            ],
            footer: "版本 \(ZaxinData.DataVersion)\n数据地区：\(ZaxinData.UnifiedRegion)\n价格基准日：\(ZaxinData.UnifiedDate)"
        )
    }
}
