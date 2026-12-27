import SafariServices
import SwiftUI
import UIKit

struct ContentView: View {
    var body: some View {
        TabView {
            URLCleanerView()
                .tabItem {
                    Label("链接净化", systemImage: "link.badge.plus")
                }
            SafariBlockerView()
                .tabItem {
                    Label("网页过滤", systemImage: "shield.lefthalf.filled")
                }
        }
    }
}

struct URLCleanerView: View {
    @State private var input: String = ""
    @State private var cleaned: String = ""
    @State private var toast: String = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("粘贴从微信、微博、抖音、淘宝等分享出来的链接，自动去掉 utm、spm、渠道号等追踪参数后再打开或转发。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    TextEditor(text: $input)
                        .frame(minHeight: 120)
                        .padding(8)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                        .onChange(of: input) { newValue in
                            refreshCleaned(from: newValue)
                        }

                    HStack(spacing: 12) {
                        Button {
                            if let text = UIPasteboard.general.string {
                                input = URLCleaner.extractURL(from: text)
                            } else {
                                showToast("剪贴板里没有文字或链接")
                            }
                        } label: {
                            Label("读取剪贴板", systemImage: "doc.on.clipboard")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        Button("清空") {
                            input = ""
                            cleaned = ""
                        }
                        .buttonStyle(.bordered)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("净化结果")
                            .font(.headline)
                        Text(cleaned.isEmpty ? "输入链接后在这里显示" : cleaned)
                            .font(.callout)
                            .foregroundColor(cleaned.isEmpty ? .secondary : .primary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(10)
                    }

                    Button {
                        UIPasteboard.general.string = cleaned
                        showToast("已复制净化后的链接")
                    } label: {
                        Label("复制净化链接", systemImage: "doc.on.doc")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(cleaned.isEmpty)

                    Button {
                        if let url = URL(string: cleaned) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("用浏览器打开", systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(cleaned.isEmpty || URL(string: cleaned) == nil)

                    if !toast.isEmpty {
                        Text(toast)
                            .font(.footnote)
                            .foregroundColor(.green)
                    }
                }
                .padding()
            }
            .navigationTitle("链接净化")
            .onAppear {
                if input.isEmpty, let text = UIPasteboard.general.string,
                   URLCleaner.extractURL(from: text).contains("http") {
                    input = URLCleaner.extractURL(from: text)
                }
            }
        }
    }

    private func refreshCleaned(from raw: String) {
        let extracted = URLCleaner.extractURL(from: raw)
        cleaned = URLCleaner.clean(extracted)
    }

    private func showToast(_ message: String) {
        toast = message
    }
}

struct SafariBlockerView: View {
    @State private var isEnabled: Bool = false
    @State private var statusMessage: String = "正在检查扩展状态…"
    @State private var busy: Bool = false

    private var blockerIdentifier: String {
        if let bundleId = Bundle.main.bundleIdentifier {
            return bundleId + ".AdBlocker"
        }
        return "com.autoskip.adskip.ios.AdBlocker"
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: isEnabled ? "checkmark.shield.fill" : "exclamationmark.shield")
                            .font(.title2)
                            .foregroundColor(isEnabled ? .green : .orange)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(isEnabled ? "Safari 广告拦截：已开启" : "Safari 广告拦截：未开启")
                                .font(.headline)
                            Text(statusMessage)
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }

                    Button {
                        busy = true
                        SFContentBlockerManager.reloadContentBlocker(withIdentifier: blockerIdentifier) { error in
                            DispatchQueue.main.async {
                                if let error = error {
                                    statusMessage = "重新加载规则失败：\(error.localizedDescription)"
                                } else {
                                    statusMessage = "规则已重新加载"
                                }
                                refreshState()
                                busy = false
                            }
                        }
                    } label: {
                        Label("重新加载拦截规则", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(busy)

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("打开系统设置", systemImage: "gear")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    GroupBox("开启步骤") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("1. 打开 iPhone「设置」。")
                            Text("2. 下滑找到「Safari 浏览器」（iOS 18 在「设置 → App → Safari 浏览器」）。")
                            Text("3. 点「扩展」，在列表里找到「清爽助手」的网页过滤扩展并打开。")
                            Text("4. 权限选择「允许」所有网站，然后回到本页点「重新加载拦截规则」。")
                        }
                        .font(.footnote)
                    }

                    GroupBox("能力边界说明（重要）") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("• 能拦截：Safari 浏览器里的弹窗广告、悬浮横幅、贴片广告和常见广告脚本。")
                            Text("• 不能拦截：微信、淘宝、抖音等第三方 App 内部的开屏广告。iOS 沙盒禁止普通 App 跨应用读取界面或模拟点击，任何不越狱的 App 都做不到。")
                            Text("• 想减少 App 间互相唤醒：可在「设置 → Safari 浏览器 → 高级 → 阻止跨网站跟踪」开启保护，并谨慎点击网页里的跳转提示。")
                        }
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("网页过滤")
            .onAppear {
                refreshState()
            }
        }
    }

    private func refreshState() {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: blockerIdentifier) { state, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.statusMessage = "无法读取状态：\(error.localizedDescription)"
                    return
                }
                let enabled = state?.isEnabled ?? false
                self.isEnabled = enabled
                self.statusMessage = enabled ? "拦截规则已生效，请用 Safari 打开网页测试" : "按下方步骤去 Safari 扩展设置里开启"
            }
        }
    }
}
