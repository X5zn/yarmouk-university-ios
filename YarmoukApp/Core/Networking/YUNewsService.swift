import Foundation

// MARK: - Live Yarmouk News Aggregator (Real `yu.edu.jo/index.php/newsevents/yu-news-ar` Parser)
// Pulls real headlines, real article links, real thumbnail photos, and real Arabic publication dates.

struct YUNewsPost: Identifiable, Codable, Hashable {
    enum SourceKind: String, Codable, Hashable {
        case official   = "رسمي"
        case faculty    = "كليات"
        case event      = "فعاليات"
        case community  = "مجتمعي"
    }

    let id: String
    let sourceName: String
    let sourceHandle: String
    let sourceKind: SourceKind
    let isVerified: Bool
    let title: String
    let summary: String
    let publishedAt: Date
    let publishedLabel: String?
    let imageName: String?
    let remoteImageURL: String?
    let articleURL: String
    var likesCount: Int
    let commentsCount: Int
    var isLiked: Bool = false
    var isSaved: Bool = false
}

final class YUNewsService {
    static let shared = YUNewsService()

    private let newsURL = AppEnvironmentConfig.Endpoints.officialNewsAR
    private let siteOrigin = "https://www.yu.edu.jo"

    private init() {}

    func fetchLatestFeed() async -> (posts: [YUNewsPost], didFetchLive: Bool) {
        if let realPosts = await scrapeOfficialYUNews(), !realPosts.isEmpty {
            return (realPosts, true)
        }
        return ([], false)
    }

    private func scrapeOfficialYUNews() async -> [YUNewsPost]? {
        var request = URLRequest(url: newsURL)
        request.timeoutInterval = 14
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148",
            forHTTPHeaderField: "User-Agent"
        )
        request.setValue("ar-JO,ar;q=0.9,en;q=0.8", forHTTPHeaderField: "Accept-Language")

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode),
              let html = String(data: data, encoding: .utf8) else {
            return nil
        }

        // Split directly by Joomla SPPB article blocks (`class="sppb-addon-article"`)
        let blocks = html.components(separatedBy: "class=\"sppb-addon-article\"")
        guard blocks.count > 1 else { return nil }

        var results: [YUNewsPost] = []
        var seen = Set<String>()

        for rawBlock in blocks.dropFirst().prefix(20) {
            let block = String(rawBlock.prefix(3500))

            guard let href = firstMatch(in: block, pattern: #"<h3>\s*<a[^>]+href="([^"]+)"[^>]*>"#),
                  let rawTitle = firstMatch(in: block, pattern: #"<h3>\s*<a[^>]+>([\s\S]*?)</a>\s*</h3>"#) else {
                continue
            }

            let title = decodeHTMLEntities(stripTags(rawTitle)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard title.count >= 8, !seen.contains(title) else { continue }
            seen.insert(title)

            let fullURL = resolveURL(href)
            let imgSrc = firstMatch(in: block, pattern: #"<img[^>]+src="(/images/[^"]+)""#)
            let fullImageURL = imgSrc.map { encodeImageURL(resolveURL($0)) }
            let dateText = firstMatch(in: block, pattern: #"itemprop="dateCreated"[^>]*>([^<]+)<"#)
                .map { decodeHTMLEntities($0).trimmingCharacters(in: .whitespacesAndNewlines) }

            let intro = firstMatch(in: block, pattern: #"class="sppb-article-introtext"[^>]*>([\s\S]*?)</div>"#)
                .map { decodeHTMLEntities(stripTags($0)).trimmingCharacters(in: .whitespacesAndNewlines) }

            let kind: YUNewsPost.SourceKind = {
                if title.contains("كلية") || title.contains("إعلام") || title.contains("الحجاوي") || title.contains("الطب") {
                    return .faculty
                } else if title.contains("ورشة") || title.contains("مؤتمر") || title.contains("ندوة") || title.contains("ملتقى") || title.contains("فعالية") {
                    return .event
                }
                return .official
            }()

            results.append(
                YUNewsPost(
                    id: "yu-\(abs(title.hashValue))",
                    sourceName: "جامعة اليرموك",
                    sourceHandle: "yu.edu.jo",
                    sourceKind: kind,
                    isVerified: true,
                    title: title,
                    summary: (intro?.isEmpty == false ? intro! : "اضغط لقراءة تفاصيل الخبر الكامل على الموقع الرسمي لجامعة اليرموك."),
                    publishedAt: .now,
                    publishedLabel: dateText,
                    imageName: nil,
                    remoteImageURL: fullImageURL,
                    articleURL: fullURL,
                    likesCount: 0,
                    commentsCount: 0
                )
            )
        }
        return results.isEmpty ? nil : results
    }

    private func firstMatch(in text: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              match.numberOfRanges >= 2,
              let range = Range(match.range(at: 1), in: text) else {
            return nil
        }
        return String(text[range])
    }

    private func resolveURL(_ path: String) -> String {
        if path.hasPrefix("http") { return path }
        return siteOrigin + (path.hasPrefix("/") ? path : "/\(path)")
    }

    private func encodeImageURL(_ raw: String) -> String {
        raw.replacingOccurrences(of: " ", with: "%20")
    }

    private func stripTags(_ html: String) -> String {
        html.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
    }

    private func decodeHTMLEntities(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#34;", with: "\"")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&#039;", with: "'")
            .replacingOccurrences(of: "&apos;", with: "'")
            .replacingOccurrences(of: "&laquo;", with: "«")
            .replacingOccurrences(of: "&raquo;", with: "»")
    }

    /// Empty default — app never displays invented news!
    static func curatedYarmoukFeed() -> [YUNewsPost] { [] }
}
