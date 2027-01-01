import Foundation
import WebKit

@main
struct Verify {
    @MainActor
    static func main() async throws {
        check("https://example.com/?q=%2f+%20&utm_source=x&q=%26#p?&",
              "https://example.com/?q=%2f+%20&q=%26#p?&", 1)
        check("看看这个 https://example.com/?%55TM_SOURCE=x&spm=1#intro",
              "https://example.com/#intro", 2)
        check("https://example.com/?channel=live&share_token=invite&ref_url=%2f&utm_source=x",
              "https://example.com/?channel=live&share_token=invite&ref_url=%2f", 1)
        check("https://example.com/download?X-Amz-Signature=demo&utm_source=x",
              "https://example.com/download?X-Amz-Signature=demo&utm_source=x", 0)
        check("https://example.com/?code=demo&utm_source=x",
              "https://example.com/?code=demo&utm_source=x", 0)
        precondition(URLCleaner.clean("mailto:hello@example.com") == nil)
        precondition(URLCleaner.clean("请明天再看") == nil)

        let rules = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
        _ = try await WKContentRuleListStore.default()
            .compileContentRuleList(forIdentifier: "AutoSkipAd-CI", encodedContentRuleList: rules)
    }

    private static func check(_ input: String, _ expected: String, _ count: Int) {
        let result = URLCleaner.clean(input)
        precondition(result?.url.absoluteString == expected && result?.removedCount == count,
                     "Unexpected result for \(input): \(String(describing: result))")
    }
}
