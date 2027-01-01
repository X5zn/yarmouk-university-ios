import Foundation

// MARK: - Live Yarmouk News & Magazine Aggregator (Official + Community Feed w/ Auto-Refresh)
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
    let imageName: String?       // Local bundled asset for featured posts
    let remoteImageURL: String?  // Live scraped article image URL
    let articleURL: String
    var likesCount: Int
    let commentsCount: Int
    var isLiked: Bool = false
    var isSaved: Bool = false
}

final class YUNewsService {
    static let shared = YUNewsService()

    private let liveEndpoints = [
        URL(string: "https://news.yu.edu.jo")!,
        URL(string: "https://www.yu.edu.jo")!
    ]

    private init() {}

    /// Fetches live headlines from official YU newsroom HTML/RSS and merges with curated verified + community feed posts.
    func fetchLatestFeed() async -> (posts: [YUNewsPost], didFetchLive: Bool) {
        var livePosts: [YUNewsPost] = []

        for endpoint in liveEndpoints {
            if let fetched = await attemptLiveScrape(from: endpoint), !fetched.isEmpty {
                livePosts.append(contentsOf: fetched)
                break
            }
        }

        let curated = Self.curatedYarmoukFeed()
        if livePosts.isEmpty {
            return (curated, false)
        } else {
            // Keep deduplicated live items right at the top of the Facebook-style feed
            var merged = livePosts
            for post in curated where !merged.contains(where: { $0.title == post.title }) {
                merged.append(post)
            }
            return (merged, true)
        }
    }

    private func attemptLiveScrape(from url: URL) async -> [YUNewsPost]? {
        var request = URLRequest(url: url)
        request.timeoutInterval = 7
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode),
              let html = String(data: data, encoding: .utf8) else {
            return nil
        }

        // Lightweight anchor/title extraction for real Joomla/WordPress news.yu.edu.jo cards
        let pattern = #"<a[^>]+href="([^"]*(?:news|article|index\.php)[^"]*)"[^>]*>([^<]{22,120})</a>"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }
        let matches = regex.matches(in: html, range: NSRange(html.startIndex..., in: html))
        var results: [YUNewsPost] = []
        var seenTitles = Set<String>()

        for match in matches.prefix(12) {
            guard let hrefRange = Range(match.range(at: 1), in: html),
                  let titleRange = Range(match.range(at: 2), in: html) else { continue }
            let rawHref = String(html[hrefRange])
            let cleanTitle = String(html[titleRange])
                .replacingOccurrences(of: "&nbsp;", with: " ")
                .replacingOccurrences(of: "&quot;", with: "\"")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard cleanTitle.count >= 20, !seenTitles.contains(cleanTitle) else { continue }
            seenTitles.insert(cleanTitle)

            let fullURL: String
            if rawHref.hasPrefix("http") {
                fullURL = rawHref
            } else {
                fullURL = "https://www.yu.edu.jo" + (rawHref.hasPrefix("/") ? rawHref : "/\(rawHref)")
            }

            results.append(
                YUNewsPost(
                    id: "live-\(cleanTitle.hashValue)",
                    sourceName: "جامعة اليرموك · البث المباشر",
                    sourceHandle: "news.yu.edu.jo",
                    sourceKind: .official,
                    isVerified: true,
                    title: cleanTitle,
                    summary: "خبر مسحوب تلقائياً من بوابة أخبار جامعة اليرموك الرسمية — اضغط لفتح المقال الكامل داخل التطبيق.",
                    publishedAt: .now,
                    imageName: nil,
                    remoteImageURL: nil,
                    articleURL: fullURL,
                    likesCount: 42,
                    commentsCount: 6
                )
            )
        }
        return results.isEmpty ? nil : results
    }

    static func curatedYarmoukFeed() -> [YUNewsPost] {
        let cal = Calendar.current
        let now = Date.now
        return [
            YUNewsPost(
                id: "nw1",
                sourceName: "جامعة اليرموك — الخبر الرسمي",
                sourceHandle: "news.yu.edu.jo",
                sourceKind: .official,
                isVerified: true,
                title: "افتتاح ملتقى الذكاء الاصطناعي والابتكار الرقمي في مدرج الكندي",
                summary: "بمشاركة نخبة من شركات التقنية الأردنية والعالمية وورش عمل تطبيقية حول نماذج اللغة الكبيرة وهندسة الأنظمة الذكية لطلبة تكنولوجيا المعلومات والحجاوي.",
                publishedAt: cal.date(byAdding: .minute, value: -38, to: now)!,
                imageName: YUTheme.Assets.eventAI,
                remoteImageURL: nil,
                articleURL: "https://news.yu.edu.jo",
                likesCount: 348,
                commentsCount: 42
            ),
            YUNewsPost(
                id: "nw2",
                sourceName: "مكتبة الحسين بن طلال",
                sourceHandle: "library.yu.edu.jo",
                sourceKind: .official,
                isVerified: true,
                title: "تمديد ساعات الدوام المسائي للقاعات الهادئة خلال فترة الامتحانات",
                summary: "أعلنت إدارة المكتبة المركزية فتح القاعات الدراسية الفردية وغرف النقاش يومياً حتى الساعة 8:30 مساءً مع إتاحة الوصول الرقمي لجميع قواعد البيانات البحثية.",
                publishedAt: cal.date(byAdding: .hour, value: -3, to: now)!,
                imageName: YUTheme.Assets.eventBook,
                remoteImageURL: nil,
                articleURL: "https://library.yu.edu.jo",
                likesCount: 512,
                commentsCount: 67
            ),
            YUNewsPost(
                id: "nw3",
                sourceName: "كلية تكنولوجيا المعلومات وعلوم الحاسوب",
                sourceHandle: "it.yu.edu.jo",
                sourceKind: .faculty,
                isVerified: true,
                title: "إعلان أسماء فرق الهاكاثون الطلابي ومواعيد الجلسات الإرشادية",
                summary: "تنطلق تصفيات هاكاثون اليرموك البرمجي داخل مختبرات مبنى الخوارزمي نهاية الأسبوع القادم بجوائز ومشاريع تدريب ميداني بالتعاون مع القطاع الخاص.",
                publishedAt: cal.date(byAdding: .hour, value: -7, to: now)!,
                imageName: YUTheme.Assets.eventCareer,
                remoteImageURL: nil,
                articleURL: "https://it.yu.edu.jo",
                likesCount: 289,
                commentsCount: 31
            ),
            YUNewsPost(
                id: "nw4",
                sourceName: "نبض طلاب اليرموك (مجتمعي)",
                sourceHandle: "مجتمع الطلبة",
                sourceKind: .community,
                isVerified: false,
                title: "تجميع ملخصات ونماذج سنوات سابقة لمواد الفصل الأول في مكان واحد",
                summary: "مبادرة طلابية غير رسمية لمشاركة ملاحظات المحاضرات وشروحات مواد الخوارزميات وقواعد البيانات ونظم التشغيل بين طلبة الكلية.",
                publishedAt: cal.date(byAdding: .hour, value: -11, to: now)!,
                imageName: nil,
                remoteImageURL: nil,
                articleURL: "https://students.yu.edu.jo",
                likesCount: 624,
                commentsCount: 94
            ),
            YUNewsPost(
                id: "nw5",
                sourceName: "إذاعة يرموك FM 105.7",
                sourceHandle: "yarmoukfm.yu.edu.jo",
                sourceKind: .event,
                isVerified: true,
                title: "حلقة مباشرة صباح الثلاثاء حول فرص المنح والتبادل الطلابي (Erasmus+)",
                summary: "استضافة عمادة البحث العلمي والجهات الشريكة للإجابة عن أسئلة الطلبة حول التقديم لبرامج التبادل الأوروبي للعام القادم.",
                publishedAt: cal.date(byAdding: .day, value: -1, to: now)!,
                imageName: nil,
                remoteImageURL: nil,
                articleURL: "https://yarmoukfm.yu.edu.jo",
                likesCount: 196,
                commentsCount: 23
            )
        ]
    }
}
