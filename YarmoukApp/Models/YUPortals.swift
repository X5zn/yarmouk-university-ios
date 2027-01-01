import Foundation

// MARK: - Complete Official Yarmouk University Digital Ecosystem Directory (30 Real Verified Portals)
struct YUPortalLink: Identifiable, Hashable {
    enum Category: String, CaseIterable, Identifiable {
        case essential  = "البوابات الأساسية"
        case newsMedia  = "الأخبار والإعلام والمجلات"
        case libraryRes = "المكتبة والبحث والمراكز"
        case sciTech    = "الكليات العلمية والهندسية"
        case humanities = "الكليات الإنسانية والإدارية"

        var id: String { rawValue }

        var iconName: String {
            switch self {
            case .essential:  return "star.circle.fill"
            case .newsMedia:  return "newspaper.fill"
            case .libraryRes: return "building.columns.fill"
            case .sciTech:    return "cpu.fill"
            case .humanities: return "books.vertical.fill"
            }
        }
    }

    let id: String
    let title: String
    let subtitle: String
    let urlString: String
    let shortDomain: String
    let category: Category
    let iconName: String
    let isOfficialVerified: Bool

    var webDestination: WebPortalDestination {
        WebPortalDestination(id: id, title: title, subtitle: shortDomain, urlString: urlString)
    }

    static let all: [YUPortalLink] = [
        // 1. Essential & Student Portals
        YUPortalLink(id: "yu-main", title: "الموقع الرسمي لجامعة اليرموك", subtitle: "البوابة الرئيسية والأخبار والخدمات", urlString: "https://www.yu.edu.jo", shortDomain: "yu.edu.jo", category: .essential, iconName: "globe", isOfficialVerified: true),
        YUPortalLink(id: "yu-sis", title: "نظام معلومات الطلبة (SIS)", subtitle: "الجدول، العلامات، السجل، والتسجيل", urlString: "https://sis.yu.edu.jo", shortDomain: "sis.yu.edu.jo", category: .essential, iconName: "person.badge.key.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-elearn", title: "منصة التعلم الإلكتروني (Moodle)", subtitle: "المحاضرات، الملفات، والواجبات", urlString: "https://elearning.yu.edu.jo", shortDomain: "elearning.yu.edu.jo", category: .essential, iconName: "graduationcap.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-adm", title: "القبول والتسجيل", subtitle: "مواعيد القبول والتقويم والخطط", urlString: "https://admission.yu.edu.jo", shortDomain: "admission.yu.edu.jo", category: .essential, iconName: "checklist.checked", isOfficialVerified: true),
        YUPortalLink(id: "yu-qubul", title: "بوابة طلبات القبول", subtitle: "متابعة طلبات الالتحاق بالجامعة", urlString: "https://qubul.yu.edu.jo", shortDomain: "qubul.yu.edu.jo", category: .essential, iconName: "doc.badge.plus", isOfficialVerified: true),
        YUPortalLink(id: "yu-students", title: "بوابة شؤون الطلبة", subtitle: "الأنشطة، الأندية، والخدمات الطلابية", urlString: "https://students.yu.edu.jo", shortDomain: "students.yu.edu.jo", category: .essential, iconName: "person.3.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-adminsis", title: "بوابة خدمات SIS الإدارية", subtitle: "البوابات المكمّلة للسجلات", urlString: "https://adminsis.yu.edu.jo", shortDomain: "adminsis.yu.edu.jo", category: .essential, iconName: "server.rack", isOfficialVerified: true),

        // 2. News, Magazine, Radio & Journals
        YUPortalLink(id: "yu-news", title: "أخبار جامعة اليرموك الرسمية", subtitle: "البيانات الرسمية وفعاليات الحرم", urlString: "https://news.yu.edu.jo", shortDomain: "news.yu.edu.jo", category: .newsMedia, iconName: "newspaper.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-fm", title: "إذاعة يرموك FM 105.7", subtitle: "البث الإذاعي والبرامج الجامعية", urlString: "https://yarmoukfm.yu.edu.jo", shortDomain: "yarmoukfm.yu.edu.jo", category: .newsMedia, iconName: "radio.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-journals", title: "المجلات العلمية المحكّمة", subtitle: "إصدارات اليرموك البحثية والدوريات", urlString: "https://journals.yu.edu.jo", shortDomain: "journals.yu.edu.jo", category: .newsMedia, iconName: "book.pages.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-repo", title: "المستودع الرقمي المؤسسي", subtitle: "الرسائل الجامعية والأبحاث المنشورة", urlString: "https://repository.yu.edu.jo", shortDomain: "repository.yu.edu.jo", category: .newsMedia, iconName: "archivebox.fill", isOfficialVerified: true),

        // 3. Library, Research & Centers
        YUPortalLink(id: "yu-lib", title: "مكتبة الحسين بن طلال", subtitle: "الفهرس الرقمي وقواعد البيانات", urlString: "https://library.yu.edu.jo", shortDomain: "library.yu.edu.jo", category: .libraryRes, iconName: "building.columns.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-grad", title: "عمادة الدراسات العليا", subtitle: "برامج الماجستير والدكتوراه", urlString: "https://grad.yu.edu.jo", shortDomain: "grad.yu.edu.jo", category: .libraryRes, iconName: "scroll.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-res", title: "عمادة البحث العلمي", subtitle: "المنح البحثية والمؤتمرات الدولية", urlString: "https://research.yu.edu.jo", shortDomain: "research.yu.edu.jo", category: .libraryRes, iconName: "flask.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-cc", title: "مركز الحاسب والمعلومات", subtitle: "الدعم الفني، البريد، والشبكة", urlString: "https://cc.yu.edu.jo", shortDomain: "cc.yu.edu.jo", category: .libraryRes, iconName: "wifi.router.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-elc", title: "مركز التعلم الإلكتروني", subtitle: "أدلة التعليم المدمج والامتحانات", urlString: "https://elc.yu.edu.jo", shortDomain: "elc.yu.edu.jo", category: .libraryRes, iconName: "play.rectangle.fill", isOfficialVerified: true),

        // 4. Science, Medical & Engineering Faculties
        YUPortalLink(id: "yu-it", title: "كلية تكنولوجيا المعلومات وعلوم الحاسوب", subtitle: "CS · CIS · IT · الأمن السيبراني", urlString: "https://it.yu.edu.jo", shortDomain: "it.yu.edu.jo", category: .sciTech, iconName: "chevron.left.forwardslash.chevron.right", isOfficialVerified: true),
        YUPortalLink(id: "yu-hij", title: "كلية الحجاوي للهندسة التكنولوجية", subtitle: "الهندسة الكهربائية والمدنية والحاسوب", urlString: "https://hijjawi.yu.edu.jo", shortDomain: "hijjawi.yu.edu.jo", category: .sciTech, iconName: "gearshape.2.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-med", title: "كلية الطب", subtitle: "دكتور في الطب والعلوم السريرية", urlString: "https://medicine.yu.edu.jo", shortDomain: "medicine.yu.edu.jo", category: .sciTech, iconName: "stethoscope", isOfficialVerified: true),
        YUPortalLink(id: "yu-pharm", title: "كلية الصيدلة", subtitle: "العلوم الصيدلانية والسريرية", urlString: "https://pharmacy.yu.edu.jo", shortDomain: "pharmacy.yu.edu.jo", category: .sciTech, iconName: "pills.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-sci", title: "كلية العلوم", subtitle: "الرياضيات، الفيزياء، الكيمياء، والأحياء", urlString: "https://science.yu.edu.jo", shortDomain: "science.yu.edu.jo", category: .sciTech, iconName: "atom", isOfficialVerified: true),

        // 5. Humanities, Business, Law & Media Faculties
        YUPortalLink(id: "yu-bus", title: "كلية الأعمال والاقتصاد", subtitle: "المحاسبة، المالية، وإدارة الأعمال", urlString: "https://business.yu.edu.jo", shortDomain: "business.yu.edu.jo", category: .humanities, iconName: "chart.bar.doc.horizontal.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-law", title: "كلية القانون", subtitle: "القانون العام والخاص", urlString: "https://law.yu.edu.jo", shortDomain: "law.yu.edu.jo", category: .humanities, iconName: "scale.3d", isOfficialVerified: true),
        YUPortalLink(id: "yu-arts", title: "كلية الآداب", subtitle: "اللغة العربية، الإنجليزية، والتاريخ", urlString: "https://arts.yu.edu.jo", shortDomain: "arts.yu.edu.jo", category: .humanities, iconName: "text.book.closed.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-sharia", title: "كلية الشريعة والدراسات الإسلامية", subtitle: "الفقه وأصول الدين", urlString: "https://sharia.yu.edu.jo", shortDomain: "sharia.yu.edu.jo", category: .humanities, iconName: "book.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-edu", title: "كلية العلوم التربوية", subtitle: "التربية، الإرشاد، وتكنولوجيا التعليم", urlString: "https://education.yu.edu.jo", shortDomain: "education.yu.edu.jo", category: .humanities, iconName: "person.crop.rectangle.stack.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-mc", title: "كلية الإعلام", subtitle: "الصحافة، الإذاعة، والعلاقات العامة", urlString: "https://masscomm.yu.edu.jo", shortDomain: "masscomm.yu.edu.jo", category: .humanities, iconName: "mic.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-tour", title: "كلية السياحة والفنادق", subtitle: "إدارة السياحة والضيافة", urlString: "https://tourism.yu.edu.jo", shortDomain: "tourism.yu.edu.jo", category: .humanities, iconName: "suitcase.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-arch", title: "كلية الآثار والأنثروبولوجيا", subtitle: "التراث الأردني والدراسات الأثرية", urlString: "https://archaeology.yu.edu.jo", shortDomain: "archaeology.yu.edu.jo", category: .humanities, iconName: "building.2.crop.circle.fill", isOfficialVerified: true),
        YUPortalLink(id: "yu-fa", title: "كلية الفنون الجميلة", subtitle: "التصميم، الموسيقى، والدراما", urlString: "https://finearts.yu.edu.jo", shortDomain: "finearts.yu.edu.jo", category: .humanities, iconName: "paintpalette.fill", isOfficialVerified: true)
    ]
}
