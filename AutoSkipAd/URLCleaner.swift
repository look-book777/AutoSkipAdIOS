import Foundation

enum URLCleaner {
    struct Result {
        let url: URL
        let removedCount: Int
    }

    private static let exactKeys: Set<String> = [
        "spm", "gclid", "fbclid", "msclkid", "yclid", "ttclid", "dclid", "wbraid",
        "gbraid", "twclid", "li_fat_id", "mc_cid", "mc_eid", "igshid", "mkt_tok",
        "ref_src", "pk_campaign", "pk_kwd", "pk_medium", "pk_source"
    ]
    private static let sensitiveKeys: Set<String> = [
        "signature", "sig", "sign", "token", "access_token", "auth_token",
        "code", "state", "oauth_signature", "x-amz-signature", "x-goog-signature"
    ]
    private static let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)

    static func clean(_ text: String) -> Result? {
        guard let url = firstWebURL(in: text) else {
            return nil
        }
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let query = parts.percentEncodedQuery else {
            return Result(url: url, removedCount: 0)
        }

        // Keep each surviving field in its original encoded form and order.
        let fields = query.split(separator: "&", omittingEmptySubsequences: false)
        let names = fields.map { field in
            let encoded = field.prefix { $0 != "=" }
            return encoded.removingPercentEncoding?.lowercased() ?? ""
        }
        if names.contains(where: sensitiveKeys.contains) {
            return Result(url: url, removedCount: 0)
        }

        var removedCount = 0
        let kept = zip(fields, names).compactMap { field, name -> Substring? in
            if exactKeys.contains(name) || name.hasPrefix("utm_") || name.hasPrefix("spm_") {
                removedCount += 1
                return nil
            }
            return field
        }
        guard removedCount > 0 else {
            return Result(url: url, removedCount: 0)
        }
        parts.percentEncodedQuery = kept.allSatisfy(\.isEmpty) ? nil : kept.joined(separator: "&")
        guard let cleaned = parts.url else {
            return Result(url: url, removedCount: 0)
        }
        return Result(url: cleaned, removedCount: removedCount)
    }

    private static func firstWebURL(in text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.contains(where: \.isWhitespace), let fullURL = URL(string: trimmed),
           isWebURL(fullURL) {
            return fullURL
        }
        let range = NSRange(trimmed.startIndex..., in: trimmed)
        guard let detector = detector else {
            return nil
        }
        var firstURL: URL?
        detector.enumerateMatches(in: trimmed, options: [], range: range) { match, _, stop in
            if let url = match?.url, isWebURL(url) {
                firstURL = url
                stop.pointee = true
            }
        }
        return firstURL
    }

    private static func isWebURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http" else {
            return false
        }
        return !(url.host ?? "").isEmpty
    }
}
