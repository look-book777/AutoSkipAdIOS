import Foundation

enum URLCleaner {
    private static let exactKeys: Set<String> = [
        "spm", "scm", "scm_id", "gclid", "fbclid", "msclkid", "yclid", "ttclid",
        "dclid", "wbraid", "gbraid", "twclid", "li_fat_id", "mc_cid", "mc_eid",
        "share_token", "share_source", "share_medium", "share_plat", "share_from",
        "share_id", "share_tag", "tt_from", "tt_campaign", "from_channel",
        "channel", "channelid", "channel_id", "clickid", "click_id", "ad_id",
        "adgroup_id", "campaign_id", "creative_id", "adx_id", "trace_id",
        "track_id", "tracking_id", "referrer", "_campaign", "igshid", "mkt_tok",
        "aff_id", "affiliate_id", "ref_src", "ref_url"
    ]

    private static let prefixKeys: [String] = [
        "utm_", "spm_", "pk_campaign", "pk_kwd", "pk_medium", "pk_source"
    ]

    static func isTrackingKey(_ name: String) -> Bool {
        let lower = name.lowercased()
        if exactKeys.contains(lower) {
            return true
        }
        return prefixKeys.contains { lower.hasPrefix($0) }
    }

    static func clean(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed),
              var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return trimmed
        }
        if let queryItems = components.queryItems {
            let kept = queryItems.filter { !isTrackingKey($0.name) }
            components.queryItems = kept.isEmpty ? nil : kept
        }
        var result = components.string ?? trimmed
        while result.contains("?&") {
            result = result.replacingOccurrences(of: "?&", with: "?")
        }
        if result.hasSuffix("?") {
            result.removeLast()
        }
        return result
    }

    static func extractURL(from text: String) -> String {
        if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) {
            let range = NSRange(text.startIndex..., in: text)
            if let match = detector.firstMatch(in: text, options: [], range: range),
               let url = match.url {
                return url.absoluteString
            }
        }
        return text
    }
}
