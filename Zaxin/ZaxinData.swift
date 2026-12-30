// 扎心 · 离线固定数据字典（v3.2.0，统一城市：江苏兴化 · 主基准日 2026-11-30）
// 由 zaxin_data.json 生成，勿手工修改。固定数据随版本打包，不联网、不装实时。
// 每条价签标注来源、地区、日期与定价方式；用户自改项标「已自定」，升级不覆盖。
import Foundation

enum ZaxinData {
  struct Ruler { let id: String; let name: String; let value: Double; let unit: String; let editable: Bool; let kind: String; let basis: String }
  struct Derived { let id: String; let name: String; let formula: String; let example: Double; let unit: String }
  struct SceneItem { let id: String; let name: String; let unit: String; let displayUnit: String?; let price: Double; let sourceType: String; let priceAuthority: String?; let aggregation: String?; let source: String?; let sourceDate: String?; let formula: String?; let note: String? }
  struct Scene { let id: String; let name: String; let unit: String; let bundleUnit: String?; let bundleRuler: String?; let primaryItem: String?; let primaryLabel: String?; let source: String; let sourceDate: String; let sourceRegion: String; let basis: String; let note: String; let items: [SceneItem] }
  struct TimeDimension { let id: String; let name: String; let unit: String; let bundleUnit: String; let hourlyRuler: String; let dailyRuler: String; let rentRuler: String; let note: String }
  struct FrequencyWord { let words: [String]; let timesPerYear: Int; let label: String }
  struct EntertainmentExample { let id: String; let category: String; let featured: Bool; let label: String; let sentence: String; let amount: Double; let unit: String; let sourceType: String }
  struct ExampleCategory { let id: String; let name: String }
  struct CustomUnitTemplate { let name: String; let price: Double; let unit: String; let note: String }
  struct Scale { let rail: String; let mainTicks: [String]; let summaryRulers: [String]; let inspectOnTap: String; let perceptionTicks: [String]; let perceptionPlacement: String; let noImages: Bool; let appIconOnlyImage: Bool }
  struct CopyRules { let groupObjects: String; let groupTime: String; let groupLongTerm: String; let noJudgement: String; let annualPrefix: String; let annualNoteTemplate: String; let homeTitle: String; let homePrompt: String; let homeExampleHeading: String; let homeExampleSub: String; let homePlaceholder: String; let sceneHeadingTemplate: String; let viewAllItemsTemplate: String; let hideAllItems: String }
  struct OtherLifeRoute { let place: String; let itemID: String; let shortName: String }
  struct OtherLife { let button: String; let lineTemplate: String; let footer: String; let swap: String; let topLines: [String: [String]]; let bottomLines: [String: [String]]; let defaultTop: String; let defaultBottom: String; let pairing: String; let middleGroups: [[OtherLifeRoute]] }
  struct Display { let mainRows: [String]; let mainRowCount: Int; let expandScenes: [String]; let sceneItemSelection: String; let sourcePlacement: String; let sourceExternalLink: Bool; let customizedMark: String; let tone: String; let precision: [String: Int]; let unitPrecisionMap: [String: String]; let discreteUnits: [String]; let copy: CopyRules; let otherLife: OtherLife; let scale: Scale; let assumptionNotice: String; let priceDateNotice: String; let copyResult: Bool }
  struct FrequencyExample { let sentence: String; let matched: String?; let annual: Double?; let reason: String? }
  struct MultiplicityExample { let sentence: String; let amount: Double; let count: Int; let note: String }
  struct InputParsing { let engine: String; let amount: String; let multipleAmounts: String; let frequency: String; let frequencyExamples: [FrequencyExample]; let multiplicity: String; let multiplicityExamples: [MultiplicityExample]; let description: String }
  struct FormulaRule { let id: String; let name: String; let formula: String; let unit: String }
  struct CalculationRules { let inputParsing: InputParsing; let formulas: [FormulaRule]; let precision: String; let unitDisplay: String; let boundary: String; let customPrice: String; let rulerSync: String; let customUnits: String; let longTerm: String }
  struct StorageLayer { let id: String; let name: String; let editable: Bool?; let replaceOnUpgrade: Bool?; let key: String?; let record: [String]?; let mark: String?; let note: String? }
  struct RestoreLevel { let id: String; let name: String; let effect: String }
  struct UserDataPolicy { let storage: String; let layers: [StorageLayer]; let migration: String; let idMigrationMap: [String: String]; let conflict: String; let restoreLevels: [RestoreLevel]; let backup: String; let firstLaunch: String }
  struct DataVersionNote { let current: String; let date: String; let changelog: [String]; let upgradeRule: String }
  struct ExtensionSource { let scene: String; let name: String; let url: String?; let note: String? }

  static let App = "扎心"
  static let Tagline = "钱是抽象的，生活不是"
  static let Core = "把数字还原成生活，让人重新感受到钱的重量"
  static let CurrencySymbol = "¥"
  static let PricingNote = "固定参考价，以江苏兴化城区 2026-11-30 为主基准。市场价取三家中位数；水价按已生效的兴发改发〔2026〕43号到户标准（同日 11-30 监测表仍列旧价 2.94，本包以调价文件为准）；油价按省级零售上限。教材、物业和停车均为指定时期或项目的样本。各项适用条件、定价方式与日期见条目和来源表。"
  static let DesignPrinciple = "先做数据，再做 UI；数据字典是唯一事实来源。不评判贵贱，不出现警告色与总结句，只把同一笔钱并排翻译成不同生活单位。"
  static let UnifiedRegion = "江苏兴化（城区）"
  static let UnifiedDate = "2026-11-30"
  static let PriceAggregation = "农贸市场按城西、城北、长安排列，粮油店按老吴、吉祥、向阳排列。原表单位均为元/500克。每项取三个成交价的中位数，代表当日样本，不代表全市均价或政府定价。"
  static let SchoolSourceException = "苏发改收费发〔2026〕308号（2026-04-01 落款，04-19 上网）。采用江苏省 2025–2026 学年六本指定版本的核定零售价。义务教育阶段正式注册学籍学生免费获得教科书。"
  static let ScalePrinciple = "把结果区做成一把尺：同一笔钱落在三个主刻度上，尺子假设可见，点刻度检视算法；三个主刻度之后以同权重续出感知刻度，不评判、不强调、只并置。"
  static let CopyPrinciple = "不告诉用户什么东西值得买，什么东西不值得买。只让用户看见，同样一笔钱，可以通往多少种不同的生活。不评价、不劝诫、不写解释句与总结句；全部只给数字与量词，判断权留给用户。"
  static let priceAuthorityLabels: [String: String] = ["government_fixed": "政府定价／核定零售价", "price_cap": "最高零售限价", "market_median": "市场成交中位数", "market_negotiated": "市场议价", "self_reported": "自报示例"]
  static let sourceTypeDefinitions: [String: String] = ["official": "政府定价、核定零售价或政府监测表直接列出的价格，附出处与日期", "derived": "由官方价或尺子按明示公式推导的值（含三家中位数、教材均价、电价折算），formula 必须写清；derived 不等于动态行情", "self_reported": "用户自报或演示用示例金额，不冒充政府出处"]
  static let DataVersion = "3.2.0"
  static let DataDate = "2026-11-30"
  static let baselineYear = 2026
  static let offline = true
  static let networkRequired = false

  static let rulers: [Ruler] = [
    Ruler(id: "monthly_income", name: "到手月薪", value: 5000, unit: "元/月", editable: true, kind: "assumption", basis: "示例假设，可按个人到手月薪修改。"),
    Ruler(id: "work_days_per_month", name: "月计薪天数", value: 21.75, unit: "天", editable: false, kind: "statutory", basis: "人社部发〔2025〕2号第二条。月计薪天数为 21.75，月平均制度工作日为 20.67，两者用途不同。"),
    Ruler(id: "work_hours_per_day", name: "日工作时长", value: 8, unit: "小时", editable: false, kind: "statutory", basis: "《国务院关于职工工作时间的规定》第三条，标准工时每日8小时、每周40小时。特殊工时另计。"),
    Ruler(id: "monthly_rent", name: "月租", value: 3000, unit: "元/月", editable: true, kind: "assumption", basis: "示例假设，按每月30天估算日租，可修改月租。"),
    Ruler(id: "bag_jin", name: "每袋重量", value: 10, unit: "斤/袋", editable: true, kind: "packaging", basis: "默认 10 斤/袋，仅作打包换算，可修改。"),
    Ruler(id: "semester_books", name: "每组教材本数", value: 6, unit: "本/组", editable: true, kind: "packaging", basis: "默认六本，仅决定折算组数。调整本数后仍使用六本样书的均价。"),
    Ruler(id: "no_pain_threshold", name: "单笔无感线", value: 20, unit: "元/笔", editable: true, kind: "perception", basis: "示例假设，非真实统计：单笔低于此金额时痛感不明显，可按个人感受修改。只用于「无感笔数」感知刻度，不参与任何价格换算。"),
  ]

  /// 派生尺子：由当前 rulers 实时计算，不使用写死数值。
  static func rulerValue(_ id: String) -> Double { rulers.first { $0.id == id }?.value ?? 0 }
  static var hourlyWage: Double { rulerValue("monthly_income") / (rulerValue("work_days_per_month") * rulerValue("work_hours_per_day")) }
  static var dailyWage: Double { rulerValue("monthly_income") / rulerValue("work_days_per_month") }
  static var dailyRent: Double { rulerValue("monthly_rent") / 30.0 }
  static var noPainThreshold: Double { rulerValue("no_pain_threshold") }

  static let derived: [Derived] = [
    Derived(id: "hourly_wage", name: "到手月薪折合时薪", formula: "monthly_income / (work_days_per_month * work_hours_per_day)", example: 28.74, unit: "元/小时"),
    Derived(id: "daily_wage", name: "到手月薪折合日薪", formula: "monthly_income / work_days_per_month", example: 229.89, unit: "元/天"),
    Derived(id: "daily_rent", name: "日均租金（按30天折算）", formula: "monthly_rent / 30", example: 100, unit: "元/天"),
  ]

  static let scenes: [Scene] = [
    Scene(id: "market", name: "菜场", unit: "斤", bundleUnit: "袋", bundleRuler: "bag_jin", primaryItem: "rice", primaryLabel: "约合", source: "兴化市发改委《2026年11月30日兴化市城区主要农贸市场食品价格行情表》《2026年11月30日兴化市城区粮油店价格行情表》", sourceDate: "2026-11-30", sourceRegion: "江苏兴化（城区）", basis: "三个监测点零售成交价的中位数，元/斤（500克）", note: "肉、蛋、鱼和蔬菜取自农贸市场表，大米取自粮油店表。均为历史市场调节价。袋重可自定。", items: [
      SceneItem(id: "pork_lean", name: "鲜猪肉（后腿精瘦肉）", unit: "斤", displayUnit: nil, price: 12, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(12.00, 12.00, 13.00)", note: "农贸市场表第1项，后腿-精瘦肉。三家报价 12.00/12.00/13.00 元/斤，取中位数。"),
      SceneItem(id: "pork_rib", name: "鲜猪肉（肋条带皮去骨）", unit: "斤", displayUnit: nil, price: 11, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(10.00, 11.00, 11.00)", note: "农贸市场表第2项，肋条肉-带皮去骨。三家报价 10.00/11.00/11.00 元/斤，取中位数。"),
      SceneItem(id: "chicken", name: "白条鸡（开膛鸡场鸡）", unit: "斤", displayUnit: nil, price: 8, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(8.00, 8.00, 8.00)", note: "农贸市场表第4项，开膛鸡场鸡。三家报价 8.00/8.00/8.00 元/斤，取中位数。"),
      SceneItem(id: "egg", name: "洋鸡蛋", unit: "斤", displayUnit: nil, price: 5.5, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(5.50, 6.00, 5.50)", note: "农贸市场表第5项，新鲜。三家报价 5.50/6.00/5.50 元/斤，取中位数。"),
      SceneItem(id: "hairtail", name: "带鱼（冰鲜250g左右）", unit: "斤", displayUnit: nil, price: 13, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(13.00, 13.00, 13.00)", note: "农贸市场表第7项，冰鲜250g左右。三家报价 13.00/13.00/13.00 元/斤，取中位数。"),
      SceneItem(id: "crucian_carp", name: "鲫鱼（活350g左右）", unit: "斤", displayUnit: nil, price: 13, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(13.00, 13.00, 13.00)", note: "农贸市场表第9项，活350g左右。三家报价 13.00/13.00/13.00 元/斤，取中位数。"),
      SceneItem(id: "grass_carp", name: "草鱼（活1500g左右）", unit: "斤", displayUnit: nil, price: 8, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(8.00, 8.50, 8.00)", note: "农贸市场表第13项，活1500g左右。三家报价 8.00/8.50/8.00 元/斤，取中位数。"),
      SceneItem(id: "bok_choy", name: "本地大青菜", unit: "斤", displayUnit: nil, price: 3, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(3.00, 3.00, 3.00)", note: "农贸市场表第18项，新鲜一级。三家报价 3.00/3.00/3.00 元/斤，取中位数。"),
      SceneItem(id: "cabbage", name: "大白菜", unit: "斤", displayUnit: nil, price: 1.5, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(1.50, 2.00, 1.50)", note: "农贸市场表第17项，新鲜一级。三家报价 1.50/2.00/1.50 元/斤，取中位数。"),
      SceneItem(id: "cucumber", name: "黄瓜", unit: "斤", displayUnit: nil, price: 4, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(5.00, 4.00, 4.00)", note: "农贸市场表第19项，新鲜一级。三家报价 5.00/4.00/4.00 元/斤，取中位数。"),
      SceneItem(id: "tomato", name: "西红柿", unit: "斤", displayUnit: nil, price: 4, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(4.00, 5.00, 4.00)", note: "农贸市场表第22项，新鲜一级。三家报价 4.00/5.00/4.00 元/斤，取中位数。"),
      SceneItem(id: "potato", name: "土豆", unit: "斤", displayUnit: nil, price: 3, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(3.00, 4.00, 3.00)", note: "农贸市场表第23项，新鲜一级。三家报价 3.00/4.00/3.00 元/斤，取中位数。"),
      SceneItem(id: "rice", name: "苏北大米（二级）", unit: "斤", displayUnit: nil, price: 2.5, sourceType: "derived", priceAuthority: "market_median", aggregation: "median", source: nil, sourceDate: nil, formula: "median(2.50, 2.30, 2.50)", note: "粮油店表第1项，二级。三家报价 2.50/2.30/2.50 元/斤，取中位数。"),
    ]),
    Scene(id: "school", name: "学校", unit: "本", bundleUnit: "组", bundleRuler: "semester_books", primaryItem: "textbook_avg", primaryLabel: "按零售价约合", source: "江苏省发展改革委、省新闻出版局《江苏省2025-2026学年中小学教材零售价格表》（苏发改收费发〔2026〕308号）", sourceDate: "2026-04-01", sourceRegion: "江苏省（2025–2026 学年）", basis: "一年级上册六本样书的核定零售价，元/本", note: "只比较指定版本的零售价值。江苏义务教育阶段正式注册学籍学生免费获得教科书。六本为应用选取的样本，不代表学校整学期书单或家庭支出。", items: [
      SceneItem(id: "chinese_g1", name: "语文一年级上册（人教社）", unit: "本", displayUnit: nil, price: 7.29, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "省核定零售价表「小学」I17，2022版课标修订。"),
      SceneItem(id: "math_g1", name: "数学一年级上册（苏教社）", unit: "本", displayUnit: nil, price: 6.61, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "省核定零售价表「小学」I89，2022版课标修订。"),
      SceneItem(id: "morality_g1", name: "道德与法治一年级上册（人教社）", unit: "本", displayUnit: nil, price: 4.57, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "省核定零售价表「小学」I3，2022版课标修订。"),
      SceneItem(id: "music_g1", name: "艺术·音乐一年级上册（五线谱，苏少社）", unit: "本", displayUnit: nil, price: 8.79, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "省核定零售价表「小学」I185，2022版课标修订。"),
      SceneItem(id: "art_g1", name: "艺术·美术一年级上册（苏少社）", unit: "本", displayUnit: nil, price: 6.61, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "省核定零售价表「小学」I149，2022版课标修订。"),
      SceneItem(id: "science_g1", name: "科学一年级上册（苏教社）", unit: "本", displayUnit: nil, price: 4.57, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "省核定零售价表「小学」I227，2022版课标修订。"),
      SceneItem(id: "textbook_avg", name: "一年级上册样书均价（6本）", unit: "本", displayUnit: nil, price: 6.406666667, sourceType: "derived", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: "(chinese_g1 + math_g1 + morality_g1 + music_g1 + art_g1 + science_g1) / 6", note: "默认六本合计 38.44 元，均价显示为 6.41 元。换算按未舍入的均值，默认每组六本按总价计算。"),
    ]),
    Scene(id: "living", name: "生活", unit: "各用量单位", bundleUnit: nil, bundleRuler: nil, primaryItem: nil, primaryLabel: nil, source: "兴化市发改委《2026年11月30日兴化市城市公用事业价格监测表》。水价和物业另列来源。", sourceDate: "2026-11-30", sourceRegion: "江苏兴化（城区）", basis: "按各项单位折算，水电气取居民第一阶梯，其他按项目说明。", note: "按单价比较等值用量，未累计跨档费用、优惠和套餐。实际账单以用户类别和用量为准。", items: [
      SceneItem(id: "water", name: "居民一档到户水价", unit: "立方米", displayUnit: "立方米", price: 3.29, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: "兴化市发改委、市住建局《市发展改革委 市住房城乡建设局关于调整我市污水处理收费标准的通知》兴发改发〔2026〕43号附件", sourceDate: "2026-05-29", formula: nil, note: "兴发改发〔2026〕43号附件，2026-07-01 售水量起执行，普通户年用水量≤240立方米。基本水价 1.64、水资源税 0.20、污水处理费 1.45 元/立方米，合计到户价 3.29 元/立方米。多人口增量及困难群体优惠另计。11-30 城市公用事业监测表仍列旧价 2.94（≤192立方米），本项以已生效调价文件为准。"),
      SceneItem(id: "electricity", name: "居民一档用电（不满1千伏）", unit: "度", displayUnit: nil, price: 0.5283, sourceType: "derived", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: "52.83 / 100", note: "监测表（二）7，年用电量≤2760千瓦时。52.83 元/百千瓦时折合 0.5283 元/度，不分峰谷。"),
      SceneItem(id: "gas", name: "居民管道天然气（一档）", unit: "立方米", displayUnit: nil, price: 3.03, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "监测表（二）11，普通户年用气量≤400立方米，多人口增量及困难群体优惠另计。"),
      SceneItem(id: "cable_tv", name: "数字电视收视维护费（城镇）", unit: "户·月", displayUnit: "户·月", price: 23, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "监测表（三）4，城镇每户每月的收视维护费，不含初装费。"),
      SceneItem(id: "phone_call", name: "本地网营业区内通话（首次3分钟）", unit: "次", displayUnit: "次（每次首3分钟）", price: 0.2, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "监测表（四）1，只比较每次通话的首个三分钟计费段，不代表手机每分钟资费或整通话费。"),
      SceneItem(id: "lpg", name: "液化石油气（14.5公斤装）", unit: "罐", displayUnit: "罐（14.5公斤）", price: 160, sourceType: "official", priceAuthority: "market_negotiated", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "监测表（二）15，民用议价，每罐14.5公斤，不含运费。"),
      SceneItem(id: "property_fee", name: "南亭雅苑（东五里二期）有电梯高层前期物业公共服务费", unit: "平方米·月", displayUnit: "平方米·月", price: 0.6, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: "兴化市住建局发布的南亭雅苑（东五里二期）安置房前期物业管理服务项目招标公告，项目编号 XHGT（招采）2025011号", sourceDate: "2025-08-05", formula: nil, note: "仅用该项目招标公告中的收费标准作示例。有电梯高层按四级标准服务、二级标准收费。仅计前期物业公共服务费，不能推及全市或认定为住户实付。"),
    ]),
    Scene(id: "travel", name: "出行", unit: "升 / 人次 / 起步次数 / 连续停放当日上限", bundleUnit: nil, bundleRuler: nil, primaryItem: nil, primaryLabel: nil, source: "兴化市发改委《2026年11月30日兴化市城市公用事业价格监测表》、江苏省成品油价格调整公告（2026年第21号）及兴化市交投公司提案答复", sourceDate: "2026-11-30", sourceRegion: "江苏兴化（城区）", basis: "汽柴油取当期最高零售价，公交和出租车取监测表价格，停车取2021年历史优惠上限。", note: "各项分别折算。油站成交价和出行实付金额可能不同，停车上限不能推算停车时长。", items: [
      SceneItem(id: "gasoline_92", name: "92号国VIB汽油（最高零售价）", unit: "升", displayUnit: "升", price: 7.99, sourceType: "official", priceAuthority: "price_cap", aggregation: nil, source: "江苏省发改委《江苏省成品油价格调整公告》（2026年第21号）及兴化市 11 月 30 日监测表", sourceDate: "2026-11-26", formula: nil, note: "省公告自 2026-11-26 24时起执行，取每升最高零售价。与 11 月 30 日市监测表（二）16数值一致，油品规格采用省公告。"),
      SceneItem(id: "diesel_0", name: "0号国VI柴油（最高零售价）", unit: "升", displayUnit: "升", price: 7.65, sourceType: "official", priceAuthority: "price_cap", aggregation: nil, source: "江苏省发改委《江苏省成品油价格调整公告》（2026年第21号）及兴化市 11 月 30 日监测表", sourceDate: "2026-11-26", formula: nil, note: "省公告自 2026-11-26 24时起执行，取每升最高零售价。与 11 月 30 日市监测表（二）18数值一致，油品规格采用省公告。"),
      SceneItem(id: "bus", name: "空调公交车（一票制全票）", unit: "人次", displayUnit: "人次", price: 2, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "监测表（一）1、2。普通客车另为 1 元/人次，乘车优惠另计。"),
      SceneItem(id: "taxi_start", name: "出租车起步价（普通车）", unit: "3公里", displayUnit: "次起步（每次3公里）", price: 9, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: nil, sourceDate: nil, formula: nil, note: "监测表（一）3、4。普通车起步价 9 元/3公里，另列租价 1.80 元/公里。这里只换算起步次数。"),
      SceneItem(id: "parking_daily_cap", name: "一类道路小型车连续停放上限（2021年优惠）", unit: "天", displayUnit: "天（按单次连续停放当日上限折算）", price: 30, sourceType: "official", priceAuthority: "government_fixed", aggregation: nil, source: "兴化市交通产业投资有限公司 2021-04-15 对市政协第085号提案的答复第三至五点，兴政发〔2019〕116号附件2提供原规则", sourceDate: "2021-02-05", formula: nil, note: "2021-02-05 起的历史优惠示例。每日 8:00–21:00 计费，30分钟内免费，超时从驶入起算。首小时3元，后每半小时1.5元。30元仅为当日连续停放上限，多次停车分别计费。现行优惠未核实。"),
    ]),
  ]

  static let timeDimension = TimeDimension(id: "worktime", name: "工作时间（按计薪口径）", unit: "小时", bundleUnit: "计薪日", hourlyRuler: "hourly_wage", dailyRuler: "daily_wage", rentRuler: "daily_rent", note: "按到手月薪、月计薪 21.75 天、每日 8 小时折算，仅比较收入等值时间。实际出勤、加班及工资结算另计。")

  static let frequencyWords: [FrequencyWord] = [
    FrequencyWord(words: ["每天", "每日", "天天", "每一天"], timesPerYear: 365, label: "每天"),
    FrequencyWord(words: ["每周", "每星期", "每一周", "每个星期"], timesPerYear: 52, label: "每周"),
    FrequencyWord(words: ["每月", "每个月"], timesPerYear: 12, label: "每月"),
  ]
  static let frequencyRule = "仅在所选金额所在分句出现一个明确的重复频率时估算全年。一天、一周、一个月等单独时长不表示重复。按每天365次、每周52次、每月12次估算。"

  static let exampleCategories: [ExampleCategory] = [
    ExampleCategory(id: "recommended", name: "推荐"),
    ExampleCategory(id: "fun", name: "娱乐消费"),
    ExampleCategory(id: "digital", name: "数字娱乐"),
    ExampleCategory(id: "social", name: "社交与休闲"),
    ExampleCategory(id: "interest", name: "兴趣与个人享受"),
  ]

  static let entertainmentExamples: [EntertainmentExample] = [
    EntertainmentExample(id: "taxi_home", category: "social", featured: true, label: "我打车回了家", sentence: "我打车回了家 ¥16", amount: 16, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "milk_tea", category: "fun", featured: true, label: "我点了一杯奶茶", sentence: "我点了一杯奶茶 ¥18", amount: 18, unit: "杯", sourceType: "self_reported"),
    EntertainmentExample(id: "takeout", category: "social", featured: true, label: "我点了一份外卖", sentence: "我点了一份外卖 ¥32", amount: 32, unit: "份", sourceType: "self_reported"),
    EntertainmentExample(id: "coffee", category: "fun", featured: true, label: "我买了一杯咖啡", sentence: "我买了一杯咖啡 ¥38", amount: 38, unit: "杯", sourceType: "self_reported"),
    EntertainmentExample(id: "late_snack", category: "social", featured: true, label: "我吃了一次夜宵", sentence: "我吃了一次夜宵 ¥40", amount: 40, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "movie", category: "fun", featured: true, label: "我买了一张电影票", sentence: "我买了一张电影票 ¥45", amount: 45, unit: "张", sourceType: "self_reported"),
    EntertainmentExample(id: "bbq", category: "fun", featured: true, label: "我吃了一顿烧烤", sentence: "我吃了一顿烧烤 ¥88", amount: 88, unit: "顿", sourceType: "self_reported"),
    EntertainmentExample(id: "game_skin", category: "digital", featured: true, label: "我买了一款游戏皮肤", sentence: "我买了一款游戏皮肤 ¥88", amount: 88, unit: "款", sourceType: "self_reported"),
    EntertainmentExample(id: "flowers", category: "social", featured: true, label: "我买了一束鲜花", sentence: "我买了一束鲜花 ¥99", amount: 99, unit: "束", sourceType: "self_reported"),
    EntertainmentExample(id: "hotpot", category: "fun", featured: true, label: "我吃了一顿火锅", sentence: "我吃了一顿火锅 ¥128", amount: 128, unit: "顿", sourceType: "self_reported"),
    EntertainmentExample(id: "lipstick", category: "interest", featured: true, label: "我买了一支口红", sentence: "我买了一支口红 ¥199", amount: 199, unit: "支", sourceType: "self_reported"),
    EntertainmentExample(id: "concert", category: "fun", featured: true, label: "我买了一张演唱会门票", sentence: "我买了一张演唱会门票 ¥680", amount: 680, unit: "张", sourceType: "self_reported"),
    EntertainmentExample(id: "cigarette", category: "fun", featured: false, label: "我抽了一包烟", sentence: "我抽了一包烟 ¥20", amount: 20, unit: "包", sourceType: "self_reported"),
    EntertainmentExample(id: "ktv", category: "fun", featured: false, label: "我唱了两小时KTV", sentence: "我唱了两小时KTV ¥98", amount: 98, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "arcade", category: "fun", featured: false, label: "我去了一次电玩城", sentence: "我去了一次电玩城 ¥60", amount: 60, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "snack", category: "fun", featured: false, label: "我买了一包零食", sentence: "我买了一包零食 ¥15", amount: 15, unit: "包", sourceType: "self_reported"),
    EntertainmentExample(id: "video_vip", category: "digital", featured: false, label: "我开了一个月视频网站会员", sentence: "我开了一个月视频网站会员 ¥25", amount: 25, unit: "月", sourceType: "self_reported"),
    EntertainmentExample(id: "game_buy", category: "digital", featured: false, label: "我买了一款游戏", sentence: "我买了一款游戏 ¥128", amount: 128, unit: "款", sourceType: "self_reported"),
    EntertainmentExample(id: "game_topup", category: "digital", featured: false, label: "我给游戏充了100元", sentence: "我给游戏充了100元", amount: 100, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "music_vip", category: "digital", featured: false, label: "我开了一个月音乐会员", sentence: "我开了一个月音乐会员 ¥15", amount: 15, unit: "月", sourceType: "self_reported"),
    EntertainmentExample(id: "live_gift", category: "digital", featured: false, label: "我买了一次直播礼物", sentence: "我买了一次直播礼物 ¥50", amount: 50, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "live_tip", category: "digital", featured: false, label: "我开了一次直播打赏", sentence: "我开了一次直播打赏 ¥100", amount: 100, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "game_item", category: "digital", featured: false, label: "我买了一款手机游戏道具", sentence: "我买了一款手机游戏道具 ¥30", amount: 30, unit: "款", sourceType: "self_reported"),
    EntertainmentExample(id: "treat_milk_tea", category: "social", featured: false, label: "我请朋友喝了一杯奶茶", sentence: "我请朋友喝了一杯奶茶 ¥36", amount: 36, unit: "杯", sourceType: "self_reported"),
    EntertainmentExample(id: "treat_meal", category: "social", featured: false, label: "我请朋友吃了一顿饭", sentence: "我请朋友吃了一顿饭 ¥150", amount: 150, unit: "顿", sourceType: "self_reported"),
    EntertainmentExample(id: "billiards", category: "social", featured: false, label: "我打了一场台球", sentence: "我打了一场台球 ¥40", amount: 40, unit: "场", sourceType: "self_reported"),
    EntertainmentExample(id: "mahjong", category: "social", featured: false, label: "我打了一小时麻将", sentence: "我打了一小时麻将 ¥30", amount: 30, unit: "小时", sourceType: "self_reported"),
    EntertainmentExample(id: "escape_room", category: "social", featured: false, label: "我玩了一次密室逃脱", sentence: "我玩了一次密室逃脱 ¥128", amount: 128, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "script_kill", category: "social", featured: false, label: "我玩了一次剧本杀", sentence: "我玩了一次剧本杀 ¥88", amount: 88, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "bar", category: "social", featured: false, label: "我去了一次酒吧", sentence: "我去了一次酒吧 ¥200", amount: 200, unit: "次", sourceType: "self_reported"),
    EntertainmentExample(id: "comic", category: "interest", featured: false, label: "我买了一本漫画", sentence: "我买了一本漫画 ¥35", amount: 35, unit: "本", sourceType: "self_reported"),
    EntertainmentExample(id: "novel", category: "interest", featured: false, label: "我买了一本小说", sentence: "我买了一本小说 ¥32", amount: 32, unit: "本", sourceType: "self_reported"),
    EntertainmentExample(id: "perfume", category: "interest", featured: false, label: "我买了一瓶香水", sentence: "我买了一瓶香水 ¥399", amount: 399, unit: "瓶", sourceType: "self_reported"),
    EntertainmentExample(id: "tshirt", category: "interest", featured: false, label: "我买了一件潮牌T恤", sentence: "我买了一件潮牌T恤 ¥299", amount: 299, unit: "件", sourceType: "self_reported"),
    EntertainmentExample(id: "gym_pass", category: "interest", featured: false, label: "我买了一张健身次卡", sentence: "我买了一张健身次卡 ¥50", amount: 50, unit: "张", sourceType: "self_reported"),
    EntertainmentExample(id: "exhibition", category: "interest", featured: false, label: "我买了一张展览门票", sentence: "我买了一张展览门票 ¥60", amount: 60, unit: "张", sourceType: "self_reported"),
    EntertainmentExample(id: "photography", category: "interest", featured: false, label: "我买了一次摄影体验", sentence: "我买了一次摄影体验 ¥199", amount: 199, unit: "次", sourceType: "self_reported")
  ]
  static let entertainmentNote = "示例金额只为演示，可自行修改。全部为自报示例金额（self_reported），不冒充政府定价或本地统计；首页默认展示 8 条推荐，其余按娱乐消费、数字娱乐、社交与休闲、兴趣与个人享受四类分组供选择。填入时只使用一次金额。"

  static let customUnitsEnabled = true
  static let customUnitsStoredLocally = true
  static let customUnitsMark = "已自定"
  static let customUnitsDefaultVisibleOnMain = false
  static let customUnitTemplates: [CustomUnitTemplate] = [
    CustomUnitTemplate(name: "一顿早餐", price: 8, unit: "顿", note: "示例占位，由用户自行填写"),
    CustomUnitTemplate(name: "一次打车", price: 25, unit: "次", note: "示例占位，由用户自行填写"),
    CustomUnitTemplate(name: "一小时兴趣班", price: 100, unit: "小时", note: "示例占位，由用户自行填写"),
    CustomUnitTemplate(name: "一张电影票", price: 45, unit: "张", note: "示例占位，由用户自行填写"),
    CustomUnitTemplate(name: "当时没买的那件", price: 299, unit: "件", note: "示例占位，由用户自行填写；对应「嫌 ¥299 开衫太贵没买，转而买大量低价商品」的对照锚点，可改名改价，不预装"),
  ]
  static let customUnitsNote = "模板不预装进用户数据；仅作添加时的填写示意。用户自建单位与政府价签分开列，不混进主屏三行。其中「当时没买的那件」可作感知对照锚点，仍属自报示例，不冒充政府价签。"

  static let copy = CopyRules(groupObjects: "物的价值", groupTime: "时间的价值", groupLongTerm: "{frequency}如此，一年", noJudgement: "不告诉用户什么东西值得买，什么东西不值得买；只让用户看见，同样一笔钱，可以通往多少种不同的生活", annualPrefix: "一年", annualNoteTemplate: "按{frequency} · 每笔 ¥{amount} 推算", homeTitle: "扎心", homePrompt: "最近有什么让你开心的消费？", homeExampleHeading: "你最近享受了什么？", homeExampleSub: "选一笔消费，看看它的另一种价值。", homePlaceholder: "我买了一杯咖啡 ¥38", sceneHeadingTemplate: "{scene}", viewAllItemsTemplate: "看全部 {count} 项", hideAllItems: "收起全部")
  static let otherLife = OtherLife(button: "为你写诗", lineTemplate: "如果这笔钱去了{place}，\n它可以换来 {quantity}{item}。", footer: "一笔钱只有一个价，生活却有很多种去处。", swap: "再拆一封信", topLines: ["A": ["花出去只是一瞬间，赚回来却需要时间。", "这笔钱，曾经需要你花时间赚来。", "你可能没觉得贵，只是还没换算过。", "每一笔消费，都有它看不见的来处。", "钱花出去的时候，从来不会提醒你。", "你记得买了什么，却未必记得花了多少。", "一笔小小的消费，也有它自己的重量。", "钱很轻，赚到它的过程却不轻。"], "B": ["你花掉的，真的只是这点钱吗？", "如果换一种方式，这笔钱还能做什么？", "同样的钱，你会选择另一种生活吗？", "这笔钱，除了眼前的快乐，还有什么可能？", "如果没有买下它，你会留下什么？", "你有没有想过，它还可以成为别的东西？", "一次消费，是否也意味着一次选择？", "你买到的东西，真的是你最想要的吗？"], "C": ["时间换来的钱，最后去了哪里？", "你花掉的是钱，背后却是时间。", "赚钱需要时间，消费只需要一瞬间。", "这一笔钱，需要多少时间才能重新赚回来？", "你用劳动换来的东西，正在变成什么？", "时间不会标价，但每笔钱都有它的影子。", "钱只有一种价格，生活却有很多种可能。", "同一个数字，可以通往不同的生活。"], "D": ["价格是确定的，价值却不止一种。", "每一次选择，都让另一种可能留在原地。", "钱没有消失，只是换了一种存在方式。", "生活的尺度，从来不止一种。", "你选择了此刻，也放下了另一种可能。", "有些价值，不在你买下的东西里。"]], bottomLines: ["A": ["同样的钱，可以有完全不同的去处。", "有些东西消失了，有些东西留下来。", "一种选择，换来一种生活。", "你买下了一种可能，其他可能仍在那里。", "钱的去处不同，生活的模样也不同。", "同样的价格，装着不同的日常。", "一边是片刻，一边是日常。", "生活从来不只有一种算法。"], "B": ["花钱很快，时间很慢。", "钱可以重新赚，时间不能重新过。", "每一笔消费，都有一段看不见的劳动。", "价格写在标签上，时间藏在背后。", "你付出的不只是金额，还有换来它的时间。", "钱会再次来到，今天却不会重来。", "消费结束了，时间的痕迹还在。"], "C": ["钱只有一个价，生活却有很多种去处。", "价格可以计算，生活无法穷尽。", "能被换算的只是物，不能被换算的是人生。", "每一种价值，都有自己的尺度。", "数字有答案，生活没有标准答案。", "你看见了价格，也看见了另一种可能。", "不是所有重要的东西，都有价格。", "生活的价值，不止于账单。"], "D": ["许多小钱，最后都成了大数字。", "你觉得不贵，只是因为它没有单独出现。", "每天一点点，最后就是一大笔。", "有些消费，当下很轻，累积起来很重。", "你可能忘了这次消费，却不会忘记它们累积的结果。", "花掉的每一笔钱，都曾经有别的可能。"]], defaultTop: "花出去只是一瞬间，赚回来却需要时间。", defaultBottom: "一笔钱只有一个价，生活却有很多种去处。", pairing: "同组随机：A×A、B×B、C×C、D×D，不跨组；中间固定四场景（菜场/学校/家里/路上）各一句，「再拆一封信」切换物品组合；首次打开展示 defaultTop + defaultBottom", middleGroups: [[OtherLifeRoute(place: "菜场", itemID: "rice", shortName: "苏北大米"), OtherLifeRoute(place: "学校", itemID: "textbook_avg", shortName: "教材"), OtherLifeRoute(place: "家里", itemID: "electricity", shortName: "电"), OtherLifeRoute(place: "路上", itemID: "gasoline_92", shortName: "汽油")], [OtherLifeRoute(place: "菜场", itemID: "pork_lean", shortName: "鲜猪肉"), OtherLifeRoute(place: "学校", itemID: "chinese_g1", shortName: "语文课本"), OtherLifeRoute(place: "家里", itemID: "water", shortName: "水"), OtherLifeRoute(place: "路上", itemID: "bus", shortName: "空调公交车")], [OtherLifeRoute(place: "菜场", itemID: "egg", shortName: "洋鸡蛋"), OtherLifeRoute(place: "学校", itemID: "math_g1", shortName: "数学课本"), OtherLifeRoute(place: "家里", itemID: "gas", shortName: "天然气"), OtherLifeRoute(place: "路上", itemID: "parking_daily_cap", shortName: "道路停车")], [OtherLifeRoute(place: "菜场", itemID: "bok_choy", shortName: "本地大青菜"), OtherLifeRoute(place: "学校", itemID: "music_g1", shortName: "音乐课本"), OtherLifeRoute(place: "家里", itemID: "cable_tv", shortName: "电视收视费"), OtherLifeRoute(place: "路上", itemID: "gasoline_92", shortName: "汽油")], [OtherLifeRoute(place: "菜场", itemID: "cabbage", shortName: "大白菜"), OtherLifeRoute(place: "学校", itemID: "art_g1", shortName: "美术课本"), OtherLifeRoute(place: "家里", itemID: "phone_call", shortName: "通话"), OtherLifeRoute(place: "路上", itemID: "diesel_0", shortName: "柴油")], [OtherLifeRoute(place: "菜场", itemID: "chicken", shortName: "白条鸡"), OtherLifeRoute(place: "学校", itemID: "science_g1", shortName: "科学课本"), OtherLifeRoute(place: "家里", itemID: "lpg", shortName: "液化气"), OtherLifeRoute(place: "路上", itemID: "bus", shortName: "空调公交车")], [OtherLifeRoute(place: "菜场", itemID: "tomato", shortName: "西红柿"), OtherLifeRoute(place: "学校", itemID: "morality_g1", shortName: "道德与法治课本"), OtherLifeRoute(place: "家里", itemID: "electricity", shortName: "电"), OtherLifeRoute(place: "路上", itemID: "parking_daily_cap", shortName: "道路停车")], [OtherLifeRoute(place: "菜场", itemID: "grass_carp", shortName: "草鱼"), OtherLifeRoute(place: "学校", itemID: "textbook_avg", shortName: "教材"), OtherLifeRoute(place: "家里", itemID: "property_fee", shortName: "物业费"), OtherLifeRoute(place: "路上", itemID: "gasoline_92", shortName: "汽油")]])
  static let scale = Scale(rail: "单一竖向细刻度：1px 细线 + 11px 短横，无拟物装饰、无配色分级、无图片", mainTicks: ["market", "school", "worktime"], summaryRulers: ["monthly_income", "work_days_per_month", "bag_jin", "semester_books", "no_pain_threshold"], inspectOnTap: "点任一刻度展开当行公式与定价方式（priceAuthority），属解析说明，不生成外链", perceptionTicks: ["no_pain_count", "unbought_anchor"], perceptionPlacement: "三个主刻度之后以一条细分隔线接出，同字重、同线宽、无警告色，不写总结句与消费建议", noImages: true, appIconOnlyImage: true)
  static let display = Display(mainRows: ["market", "school", "worktime"], mainRowCount: 3, expandScenes: ["living", "travel"], sceneItemSelection: "每个场景在本场景全部价签中只显示换算数量最大的一项（单价最低者，同值按场景内顺序取先者），不随机、不设候选组切换；全部价签由「看全部 N 项」按需展开", sourcePlacement: "主屏不标来源；点开某一项显示当行算式与出处；展开区每组末尾一行纯文本；设置页汇总", sourceExternalLink: false, customizedMark: "已自定", tone: "沉默结果：不评判、不出现警告色、不写总结句与消费建议，只并排呈现单位与数字，留白让人自己停留", precision: ["jin": 1, "bag": 1, "book": 1, "hour": 1, "workday": 1, "count": 0, "countApprox": 1, "smallUnit": 1, "group": 1], unitPrecisionMap: ["斤": "jin", "袋": "bag", "本": "book", "组": "group", "小时": "hour", "计薪日": "workday", "笔": "count", "件": "countApprox", "人次": "countApprox", "次": "countApprox", "次起步": "countApprox", "3公里": "countApprox", "罐": "smallUnit", "升": "smallUnit", "度": "smallUnit", "立方米": "smallUnit", "平方米·月": "smallUnit", "户·月": "smallUnit", "天": "smallUnit"], discreteUnits: ["本", "袋", "件", "组", "笔", "人次", "次", "次起步", "3公里", "罐"], copy: copy, otherLife: otherLife, scale: scale, assumptionNotice: "默认到手月薪 5,000 元、月租 3,000 元、单笔无感线 20 元、对照锚点「当时没买的那件」299 元，均为可修改的示例假设，非真实统计。工资按月计薪 21.75 天、每天 8 小时折算，日租按 30 天/月估算。", priceDateNotice: "固定参考价 · 江苏兴化 · 主基准日 2026-11-30 · 版本 3.2.0。教材按 2025–2026 学年零售价，水价按 2026-07-01 起执行的调价文件，物业和停车为历史样本，来源及适用范围见各项说明。", copyResult: true)

  static let frequencyExamples: [FrequencyExample] = [
    FrequencyExample(sentence: "我每天工作，但每周买一次咖啡 ¥38", matched: "每周", annual: 1976, reason: nil),
    FrequencyExample(sentence: "我每天工作每周买咖啡 ¥38", matched: nil, annual: nil, reason: "同一分句内两个频率词，判定失败，仅出单次"),
    FrequencyExample(sentence: "我续了一个月会员 ¥25", matched: nil, annual: nil, reason: "单次时长"),
    FrequencyExample(sentence: "我每月续一次会员 ¥25", matched: "每月", annual: 300, reason: nil),
    FrequencyExample(sentence: "我一周花了 ¥100", matched: nil, annual: nil, reason: "单次统计周期"),
  ]
  static let multiplicityExamples: [MultiplicityExample] = [
    MultiplicityExample(sentence: "我买了 30 次 ¥9.9 的小东西", amount: 297, count: 30, note: "按 ¥297 一笔计算，感知刻度显示 30 笔；不存明细"),
  ]
  static let inputParsing = InputParsing(engine: "离线轻量规则解析，不接 NLP、不接模型、不联网", amount: "有意设计为「一句话 = 一笔消费」：只提取句子中第一个正数金额，兼容中文口语写法——¥/￥/RMB/人民币 + 数字（含千分位如 ¥50,000）、数字 + 元/块/块钱/圆（含中文数字如「三十块」「两百元」）；整句无货币标记且只有一个裸数字（后不接次/包/年/公里等量词）时按该数字计入；无金额则不出结果。", multipleAmounts: "检测到 ≥2 个金额时不猜测、不求和、不静默丢弃：仍按第一笔计算，但结果区显式回显「按 ¥X 计算」并给一行解析提示「一句话只算一笔」；此提示属解析说明，不是消费评判", frequency: "先按标点与转折词切分，保留金额内的小数点。只在所选金额分句中按完整频率词匹配，重叠取最长。一个匹配才估算全年，零个只算单次，多个只算单次并提示「频率未识别」。", frequencyExamples: frequencyExamples, multiplicity: "可选解析扩展：同一句内出现「N 次 × 单价」结构（如「我买了 30 次 ¥9.9 的小东西」）时，按次数×单价合并为一个金额，仍属「一句话 = 一笔消费」，同时保留笔数 N 供无感刻度显示；不存流水、不留历史。未出现该结构时仍按 amount 规则取第一个正数金额。", multiplicityExamples: multiplicityExamples, description: "剔除金额与频率词后的剩余文本原样作为描述，不校验、不纠错、不推测场景")
  static let formulas: [FormulaRule] = [
    FormulaRule(id: "amount_to_quantity", name: "金额换基本量", formula: "amount / item.price", unit: "由 item.unit 决定"),
    FormulaRule(id: "amount_to_bundle", name: "金额换打包量", formula: "amount / (item.price * ruler[bundleRuler])", unit: "由 scene.bundleUnit 决定"),
    FormulaRule(id: "amount_to_work_hours", name: "金额换工作时间", formula: "amount / derived.hourly_wage", unit: "小时"),
    FormulaRule(id: "amount_to_workdays", name: "金额换计薪日", formula: "amount / derived.daily_wage", unit: "计薪日"),
    FormulaRule(id: "amount_to_rent_days", name: "金额换房租天数", formula: "amount / derived.daily_rent", unit: "天"),
    FormulaRule(id: "annual_total", name: "全年估算", formula: "amount * matchedFrequency.timesPerYear", unit: "元/年；再代入上述公式得年度各项数量"),
    FormulaRule(id: "amount_to_no_pain_count", name: "金额换无感笔数", formula: "amount / ruler[no_pain_threshold]", unit: "笔（按单笔无感线折算的感知次数，非真实交易笔数）"),
    FormulaRule(id: "amount_to_anchor", name: "金额换对照锚点", formula: "amount / anchor.price", unit: "由用户自建对照锚点单位决定（示例：件）"),
  ]
  static let calculationRules = CalculationRules(inputParsing: inputParsing, formulas: formulas, precision: "保留计算全精度，最后按量词语义呈现，不裸显计算器小数。离散量（本、袋、件、组、笔、人次、次、次起步、3公里、罐）四舍五入取整，非整数前加「约」，小于 1 显示「<1」；连续量（斤、升、度、立方米、平方米·月、户·月、天、计薪日）≥10 取整，1≤v<10 保留 1 位并去尾零，0<v<1 保留 1 位、舍入为 0 显示「<0.1」；劳动时间不足 1 小时用「约 N 分钟」，1–10 小时非整数用「约 N 小时 M 分钟」，≥10 小时取整用「约 N 小时」。年度累积仅在输入句明确命中频率词时出现，按 frequency × 单次金额推算，并把年度总额再折回生活单位；月数与年数不同基数，不同时并列。", unitDisplay: "每项显示数值和单位，优先用 item.displayUnit，再用 item.unit。打包单位用 scene.bundleUnit，学校沿用 group 精度键，单位为组。工作时间按小时或计薪日显示。混合场景逐项显示原单位，不合并。感知刻度单位为「笔」与对照锚点自定义单位，必须写全语义，不裸显数字。", boundary: "空金额、非数值或非正金额不计算。价格、尺子（含 no_pain_threshold）、对照锚点价格、派生值缺失、非有限或不大于 0 时，相关行显示「—」。", customPrice: "用户自改单价按 item.id 存本地，标「已自定」，即时参与所有公式；版本升级只替换未自定项，绝不覆盖自定项。", rulerSync: "工资和日租由当前尺子实时推导，example 仅供展示。学校按六本有效单价之和除以 6 求均值，若任一本缺失或无效则暂不推导。默认六本一组直接使用六本合计，改组大小后按未舍入均价乘本数。若用户直接覆盖均价则该值优先。单笔无感线由当前 rulers 实时读取，修改后原地重算，不弹窗。", customUnits: "自定义生活单位按 amount / customUnit.price 计算，存本地，默认不进主屏三行，标「已自定」。其中「当时没买的那件」可作感知对照锚点，仅作并置，不附评价句。", longTerm: "仅当输入句内明确出现频率词时，在尺的末端以条件句「如果{frequency}如此」另起一段：给出年度总额与「斤大米 · 小时劳动」两项折算，并标注推算口径。不默认「每天」，不生成消费画像，不写劝诫或抒情总结句。")

  static let storageLayers: [StorageLayer] = [
    StorageLayer(id: "official_pack", name: "官方价签包", editable: false, replaceOnUpgrade: true, key: nil, record: nil, mark: nil, note: nil),
    StorageLayer(id: "price_overrides", name: "单价覆盖层", editable: nil, replaceOnUpgrade: nil, key: "item.id", record: ["price", "baseVersion", "modifiedAt"], mark: "已自定", note: nil),
    StorageLayer(id: "ruler_overrides", name: "尺子覆盖层", editable: nil, replaceOnUpgrade: nil, key: "ruler.id", record: ["value", "baseVersion", "modifiedAt"], mark: "已自定", note: nil),
    StorageLayer(id: "custom_units", name: "用户自建生活单位", editable: nil, replaceOnUpgrade: nil, key: "localUUID", record: ["name", "price", "unit", "createdAt"], mark: "已自定", note: nil),
    StorageLayer(id: "orphanedOverrides", name: "孤儿覆盖层", editable: nil, replaceOnUpgrade: nil, key: "原 item.id", record: ["price", "baseVersion", "modifiedAt", "orphanedAt"], mark: "已自定", note: "官方包升级后找不到对应 item.id 且 idMigrationMap 未命中时移入此层，设置页列出，不静默丢弃；clear_all 时一并清空"),
  ]
  static let restoreLevels: [RestoreLevel] = [
    RestoreLevel(id: "restore_prices", name: "恢复默认价格", effect: "清空 price_overrides 与 ruler_overrides，保留用户自建生活单位"),
    RestoreLevel(id: "clear_all", name: "清空全部自定义", effect: "清空全部覆盖层（含 orphanedOverrides）与自建单位，需二次确认"),
  ]
  static let userDataPolicy = UserDataPolicy(storage: "纯本机，无账号、无云同步、无网络请求。官方数据包只读，随版本替换；所有用户改动存在独立覆盖层。", layers: storageLayers, migration: "升级时按 schemaVersion 逐步迁移：先保留全部覆盖层与自建单位，再替换官方包；若某 item.id 被删除或改名，按 idMigrationMap 映射，映射不到则移入 orphanedOverrides 并在设置页列出，不静默丢弃。", idMigrationMap: [:], conflict: "新版本官方价变更而用户仍有自定值时，保留用户值；设置页可提示「该项官方参考价已更新为 ¥X，你仍使用自定 ¥Y」，由用户自行决定是否需要改回。", restoreLevels: restoreLevels, backup: "支持将覆盖层与自建单位导出为本地 JSON（走系统分享面板，不联网），并支持从该 JSON 导入恢复；重装或换机前可手动备份。", firstLaunch: "首次打开以 3.2.0 参考数据包与默认尺子呈现，不做引导、不弹窗、不索取权限。")

  static let dataVersionNote = DataVersionNote(current: "3.2.0", date: "2026-12-27", changelog: ["3.2.0（2026-12-27）：新增「尺度」界面规范（display.scale：单一竖刻度、尺子假设可见、点刻度检视算法、末端留白，界面零图片）；新增感知刻度——rulers.no_pain_threshold（单笔无感线 ¥20/笔，示例假设）与「当时没买的那件」对照锚点（¥299/件，自报示例），用于把「抠抠搜搜花一大笔钱」呈现为无感笔数与犹豫锚点，不记账、不评判；补 priceAuthority / priceAuthorityLabels / sourceTypeDefinitions 与 unitPrecisionMap；补 orphanedOverrides 层定义与 clear_all 口径；明确同日水价监测表与生效调价文件的差异。 修正 unitPrecisionMap：笔按 count 取整数，件/人次/次等约合个数按 countApprox 保留 1 位小数。 文案展示规则修订：离散量取整加「约」、连续量按量级去尾零、工时不足 1 小时改用分钟、删除「1笔没感觉」、新增「如果每天如此」的显式频率年度累积（折回生活单位），全篇不写解释性或评价性句子。 金额解析兼容中文口语写法（元/块/块钱/圆、中文数字、唯一裸数字兜底），并修正含表情符号时的分句 UTF-16 偏移。 文案原则明确为「不告诉用户什么值得买、什么不值得买，只让用户看见同样一笔钱可以通往多少种不同的生活」；劳动时间 1–10 小时改用「约 N 小时 M 分钟」。", "3.1.1（2026-12-25 核查）保留 2026-11-30 主基准。居民水价按兴发改发〔2026〕43号修正。限定油品、物业和停车口径，补齐一手资料。教材用未舍入均值，按组选取。更新计薪依据，区分消费时长和频率。旧版本记录仅描述当时的包。", "3.1.1（2026-12-25 核查）保留 2026-11-30 主基准。居民水价按兴发改发〔2026〕43号修正。限定油品、物业和停车口径，补齐一手资料。教材用未舍入均值，按组选取。更新计薪依据，区分消费时长和频率。旧版本记录仅描述当时的包。", "3.1.0：五项完善。①明确「一句话=一笔消费」，多金额时回显第一笔并提示「一句话只算一笔」；②去除频率优先级，改为只在含金额分句内匹配频率词，多频率判定失败仅出单次；③新增 displayUnit 与 unitDisplay 规则，所有结果强制带完整单位语义；④新增 user_data_policy（覆盖层、idMigrationMap、orphanedOverrides、两级恢复、本地 JSON 备份）；⑤补入兴化本地政府定价两条：前期物业备案标准 ¥0.60/平方米·月、一类区域道路临时停车当日封顶 ¥30/天，各单标日期与依据。", "3.0.0：口径修订与计算规则补齐。semester_books 由 8 改为 6，与学校场景 6 本一年级上册核定价同一套；textbook_avg 更名为「一年级上册教材均价（6本）」；删除娱乐示例 defaultFrequency，改以 exampleSentence 演示含频率词的输入，频率判定唯一依据 frequency_rule；会员示例改为「我续了一个月会员」；补充 assumptionNotice、priceDateNotice 与 calculation_rules 模块。", "2.0.0：统一到单一城市「江苏兴化（城区）」。菜场、生活、出行全部取自兴化市发改委 2026-11-30 同日三张监测表（农贸市场、粮油店、城市公用事业），菜场 13 条全为本地真价（三家中位数、元/500g 即元/斤），大米换为苏北大米二级 ¥2.50/斤；学校换为江苏省苏发改收费发〔2026〕308号一年级上册 6 本核定价（省级定价，同省非同日，单列标明）；医院场景因兴化同日表不含医疗服务价而暂撤；电影票保留全国均价并标明口径。", "1.0.1：对照官方原文逐项核对，撤韭菜、补豆腐、大米去占位、修正电影票价。", "1.0.0：首批固定离线数据。"], upgradeRule: "版本升级时在设置页展示「本版本更新了哪些参考价格」，避免历史价被误认为实时价；用户已改过的「已自定」项不被覆盖。")

  static let extensionSources: [ExtensionSource] = [
    ExtensionSource(scene: "market", name: "2026年11月30日兴化市城区主要农贸市场食品价格行情表", url: "https://www.xinghua.gov.cn/ztzl/xhszdlyxxgk/jgsf/art/2026/art_307f8d0feb7a453d817883c15193d4ae.html", note: "兴化市发改委。按商品序号核对城西、城北、长安三列。"),
    ExtensionSource(scene: "market", name: "2026年11月30日兴化市城区粮油店价格行情表", url: "https://www.xinghua.gov.cn/ztzl/xhszdlyxxgk/jgsf/art/2026/art_e8a5e537a3a24ce1aa51131578a5890b.html", note: "兴化市发改委。第1项苏北大米二级，按老吴、吉祥、向阳三列。"),
    ExtensionSource(scene: "school", name: "苏发改收费发〔2026〕308号", url: "https://fzggw.jiangsu.gov.cn/art/2026/4/19/art_51012_11807017.html", note: "2025–2026 学年零售价格通知，落款 2026-04-01，网页发布 2026-04-19。"),
    ExtensionSource(scene: "school", name: "江苏省2025–2026学年中小学教材零售价格表（原始附件）", url: "https://fzggw.jiangsu.gov.cn/module/download/downfile.jsp?filename=67a8e66f38a445599e62f6f63ae76966.xls&classid=0", note: "小学工作表，I17、I89、I3、I185、I149、I227。"),
    ExtensionSource(scene: "school", name: "江苏省学生资助政策简介（2025年版）", url: "https://jyt.jiangsu.gov.cn/art/2025/4/29/art_60306_11555460.html", note: "江苏省教育厅，第二部分第1项，义务教育阶段免费提供教科书。"),
    ExtensionSource(scene: "living", name: "2026年11月30日兴化市城市公用事业价格监测表", url: "https://www.xinghua.gov.cn/ztzl/xhszdlyxxgk/jgsf/art/2026/art_89d67b899eb24a35882de165e0ee3547.html", note: "（二）（三）（四）列电、气、数字电视和电话等。水价按已执行的调价文件替代。"),
    ExtensionSource(scene: "living", name: "兴发改发〔2026〕43号", url: "https://www.xinghua.gov.cn/fdzdgknr/zcwj/bmwj/art/2026/art_4237525ca1bd4c81aa6d04b49700de19.html", note: "正文第一条、附件居民生活用水第一阶梯及注1，2026-07-01 起。"),
    ExtensionSource(scene: "living", name: "江苏省电网销售电价表", url: "https://fg.suzhou.gov.cn/szfgw/msjg/201907/b9afd33f99e549e1a8885ea95af48f7b.shtml", note: "用于核对居民一档的电压和计价单位。价格以同期兴化监测表为准。"),
    ExtensionSource(scene: "living", name: "兴化发布转发的居民用气调价通知", url: "https://www.thepaper.cn/newsDetail_forward_26711308", note: "兴发改发〔2024〕14号。第一阶梯用量与兴化监测表一致。"),
    ExtensionSource(scene: "living", name: "南亭雅苑（东五里二期）安置房前期物业管理服务项目招标公告", url: "https://www.xinghua.gov.cn/xwzx/bmgg/art/2025/art_fda33a2e228f4cb186ae2c2c8c6d6033.html", note: "2025-08-05，项目基本情况中的物业费收费标准，仅取有电梯高层住宅样本。"),
    ExtensionSource(scene: "travel", name: "2026年11月30日兴化市城市公用事业价格监测表", url: "https://www.xinghua.gov.cn/ztzl/xhszdlyxxgk/jgsf/art/2026/art_89d67b899eb24a35882de165e0ee3547.html", note: "（一）第1至4项及（二）第16、18项。"),
    ExtensionSource(scene: "travel", name: "江苏省成品油价格调整公告（2026年第21号）", url: "https://fzggw.jiangsu.gov.cn/art/2026/11/26/art_284_11865992.html", note: "省发改委，汽柴油最高零售价格表的升价列。"),
    ExtensionSource(scene: "travel", name: "兴化市交通运输部门公交优惠卡答复", url: "https://www.xinghua.gov.cn/zmhd/dwzsk/jtys/art/2026/art_404991d3e27d41628141f11bb2f91f63.html", note: "普通全票以外另有优惠。"),
    ExtensionSource(scene: "travel", name: "兴政发〔2019〕116号及附件2", url: "https://www.xinghua.gov.cn/fdzdgknr/zcwj/szfwj/art/2019/art_cf30870478c644849bcf8074fddb7d78.html", note: "用于核对车型、道路临时停车及连续停放规则。优惠金额依据交投公司后续答复。"),
    ExtensionSource(scene: "travel", name: "兴化市交投公司对市政协第085号提案的答复", url: "http://zx.xinghua.gov.cn/zxta/art/2021/art_1b6e85fdd3eb40f7b967af9d633c2280.html", note: "答复落款 2021-04-15，正文第三至五点，核实 2021-02-05 起的一类道路优惠上限。"),
    ExtensionSource(scene: "travel", name: "兴化市市级政府定价的经营服务性收费目录清单（2026版）", url: "https://www.xinghua.gov.cn/fdzdgknr/zcwj/bmwj/art/2026/art_598e546a640a46b7891186628ca66ec1.html", note: "仅佐证物业与停车的管理范围，目录本身不足以确认某个小区或停车点实际收费。"),
    ExtensionSource(scene: "worktime", name: "人社部发〔2025〕2号", url: "https://app.www.gov.cn/govdata/gov/202501/02/523227/article.html", note: "第1至3部分分别说明制度工作时间、计薪折算和废止的旧文件。"),
    ExtensionSource(scene: "worktime", name: "国务院关于职工工作时间的规定", url: "https://xzfg.moj.gov.cn/front/law/detail?LawID=629", note: "1995年修订，第三条、第五条。"),
    ExtensionSource(scene: "entertainment", name: "央视新闻 2026-09-01 报道的暑期档统计", url: "https://arts.cctv.com/2026/09/01/ARTIq2at07c1r9Eet0Dy9z0J260901.shtml", note: "全国暑期档平均票价，每张36.74元，仅作示例。"),
    ExtensionSource(scene: "hospital", name: "医疗服务", url: nil, note: "当前数据包未纳入医疗项目。"),
  ]

  static let textbookIDs = ["chinese_g1", "math_g1", "morality_g1", "music_g1", "art_g1", "science_g1"]
  static let sceneItems: [SceneItem] = scenes.flatMap { $0.items }
  static let explicitlyExcluded = ["消费记录", "记账", "消费排行榜", "社交分享社区", "消费建议", "AI 消费分析", "网络实时价格", "消费成就系统", "跨国换算与汇率", "城市地区包", "定位与账号", "首屏引导与总结性评价", "跨省拼盘价格", "按块/按盒计价条目（豆腐）", "账单导入与消费明细", "无感指数与消费评分", "月末推送与提醒"]
}
