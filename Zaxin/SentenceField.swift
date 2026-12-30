import SwiftUI
import UIKit

/// 输入框与「换算成生活」按钮之间的直接通道。
/// 按钮点下时同步读取 UITextField 当前显示的文字，不依赖 SwiftUI 状态刷新时机，
/// 避免中文输入法最后一帧绑定未同步时把输入框覆盖成旧值、提交空串。
final class SentenceFieldBridge: ObservableObject {
    weak var textField: UITextField?
    var onCommit: ((String) -> Void)?

    func commit() {
        guard let tf = textField else { return }
        let value = tf.text ?? ""
        tf.resignFirstResponder()
        onCommit?(value)
    }
}

/// 中文输入法稳定输入：UIKit UITextField 包装，组合期（markedTextRange）不覆盖文本
struct SentenceField: UIViewRepresentable {
    @Binding var text: String
    let placeholder: String
    var textColor: UIColor? = nil
    var placeholderColor: UIColor? = nil
    let bridge: SentenceFieldBridge
    var onCommit: ((String) -> Void)? = nil

    func makeUIView(context: Context) -> UITextField {
        let tf = UITextField()
        tf.font = .systemFont(ofSize: 17)
        tf.textColor = textColor ?? .label
        applyPlaceholder(tf)
        applyStyle(tf)
        tf.keyboardType = .default
        tf.autocorrectionType = .no
        tf.autocapitalizationType = .none
        tf.spellCheckingType = .no
        tf.returnKeyType = .done
        tf.clearButtonMode = .whileEditing
        tf.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        tf.delegate = context.coordinator
        tf.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        context.coordinator.bridge = bridge
        bridge.textField = tf
        return tf
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        applyStyle(uiView)
        applyPlaceholder(uiView)
        context.coordinator.onCommit = onCommit
        bridge.onCommit = onCommit
        // 外部改了文本（例如点了推荐例句）而输入法仍在组合中时，先结束编辑再同步，
        // 否则组合态会吞掉这次赋值，输入框显示的和 SwiftUI 的 sentence 就会各说各话
        if uiView.text != text {
            context.coordinator.applyingExternalText = true
            if uiView.markedTextRange != nil {
                uiView.resignFirstResponder()
            }
            uiView.text = text
            context.coordinator.applyingExternalText = false
        }
    }

    private func applyStyle(_ tf: UITextField) {
        tf.textColor = textColor ?? .label
    }

    private func applyPlaceholder(_ tf: UITextField) {
        if let placeholderColor {
            tf.attributedPlaceholder = NSAttributedString(
                string: placeholder,
                attributes: [.foregroundColor: placeholderColor]
            )
        } else if tf.placeholder != placeholder {
            tf.placeholder = placeholder
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        /// 外部正在把新值写进 UITextField，期间忽略 UIKit 回传，避免把旧文本写回 SwiftUI
        var applyingExternalText = false
        var bridge: SentenceFieldBridge?
        var onCommit: ((String) -> Void)? = nil

        init(text: Binding<String>) { self._text = text }

        @objc func changed(_ tf: UITextField) {
            guard !applyingExternalText else { return }
            text = tf.text ?? ""
            // 中文输入法候选上屏的最后一帧偶尔不触发 editingChanged，补一次延后核对
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak tf] in
                guard let tf, !self.applyingExternalText, tf.markedTextRange == nil else { return }
                let value = tf.text ?? ""
                if self.text != value { self.text = value }
            }
        }

        func textFieldShouldReturn(_ tf: UITextField) -> Bool {
            tf.resignFirstResponder()
            let value = tf.text ?? ""
            if text != value { text = value }
            onCommit?(value)
            return true
        }

        // 中文输入法候选确认 / 选区变化时补一次同步，防止最后一段上屏未触发 editingChanged
        func textFieldDidChangeSelection(_ tf: UITextField) {
            guard !applyingExternalText, tf.markedTextRange == nil else { return }
            let value = tf.text ?? ""
            if text != value { text = value }
        }

        func textFieldDidEndEditing(_ tf: UITextField) {
            guard !applyingExternalText else { return }
            let value = tf.text ?? ""
            if text != value { text = value }
        }
    }
}
