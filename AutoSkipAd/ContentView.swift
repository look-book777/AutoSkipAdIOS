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
    @State private var result: URLCleaner.Result?

    private var cleaned: String { result?.url.absoluteString ?? "" }

    private var resultPlaceholder: String {
        input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "输入链接后在这里显示"
            : "没有找到 HTTP 或 HTTPS 链接"
    }
    @State private var toast: String = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("粘贴分享文字或网址，移除常见追踪参数后再打开或转发。剪贴板仅在你点击读取时访问。")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    TextEditor(text: $input)
                        .accessibilityLabel("分享文字或网址")
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .frame(minHeight: 120)
                        .padding(8)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                        .onChange(of: input) { newValue in
                            result = URLCleaner.clean(newValue)
                            toast = ""
                        }

                    HStack(spacing: 12) {
                        Button {
                            if let text = UIPasteboard.general.string {
                                input = text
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
                            result = nil
                            toast = ""
                        }
                        .buttonStyle(.bordered)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("净化结果")
                            .font(.headline)
                        Text(cleaned.isEmpty ? resultPlaceholder : cleaned)
                            .font(.callout)
                            .foregroundColor(cleaned.isEmpty ? .secondary : .primary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(10)
                        if let result = result {
                            Text(result.removedCount == 0 ? "已保留原链接" : "已移除 \(result.removedCount) 个追踪参数")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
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
                        if let url = result?.url {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("用浏览器打开", systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(result == nil)

                    if !toast.isEmpty {
                        Text(toast)
                            .font(.footnote)
                            .foregroundColor(.green)
                    }
                }
                .padding()
            }
            .navigationTitle("链接净化")

        }
    }

    private func showToast(_ message: String) {
        toast = message
    }
}

struct SafariBlockerView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var isEnabled: Bool?
    @State private var stateRequestID = UUID()
    @State private var reloadMessage: String?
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
                        Image(systemName: isEnabled == true ? "checkmark.shield.fill" : "shield")
                            .font(.title2)
                            .foregroundColor(isEnabled == true ? .green : .secondary)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(isEnabled.map { $0 ? "Safari 网页过滤已开启" : "Safari 网页过滤未开启" } ?? "Safari 网页过滤")
                                .font(.headline)
                            Text(statusMessage)
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }

                    Button {
                        busy = true
                        reloadMessage = nil
                        SFContentBlockerManager.reloadContentBlocker(withIdentifier: blockerIdentifier) { error in
                            DispatchQueue.main.async {
                                if let error = error {
                                    reloadMessage = "重新加载规则失败：\(error.localizedDescription)"
                                } else {
                                    reloadMessage = "规则已重新加载"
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
                    if let message = reloadMessage {
                        Text(message).font(.footnote).foregroundColor(.secondary)
                    }

                    GroupBox("开启步骤") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("1. 打开 iPhone「设置」。")
                            Text("2. 下滑找到「Safari 浏览器」（iOS 18 在「设置 → App → Safari 浏览器」）。")
                            Text("3. 点「扩展」，在列表里找到「清爽助手」的网页过滤扩展并打开。")
                            Text("4. 回到本页确认状态，再用 Safari 打开网页测试。")
                        }
                        .font(.footnote)
                    }

                    Text("过滤范围限于 Safari 网页。遇到网站异常，可通过 Safari 的网页菜单为该网站关闭内容拦截器。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationTitle("网页过滤")
            .onAppear { refreshState() }
            .onChange(of: scenePhase) { phase in
                if phase == .active { refreshState() }
            }
        }
    }

    private func refreshState() {
        let requestID = UUID()
        stateRequestID = requestID
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: blockerIdentifier) { state, error in
            DispatchQueue.main.async {
                guard stateRequestID == requestID else { return }
                if let error = error {
                    self.isEnabled = nil
                    self.statusMessage = "无法读取状态：\(error.localizedDescription)"
                    return
                }
                guard let enabled = state?.isEnabled else {
                    self.isEnabled = nil
                    self.statusMessage = "暂时无法确认扩展状态，请检查 Safari 扩展设置。"
                    return
                }
                self.isEnabled = enabled
                self.statusMessage = enabled ? "拦截规则已生效，请用 Safari 打开网页测试" : "按下方步骤去 Safari 扩展设置里开启"
            }
        }
    }
}
