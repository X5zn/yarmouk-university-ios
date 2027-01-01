import UIKit

// MARK: - On-Device Lecture PDF Generator for Instant In-App PDFKit Preview
// In Phase 1, generates clean, multi-page Yarmouk-branded lecture PDF documents locally
// so tapping any material opens a real PDFKit viewer with download & share support.
// In Phase 2, downloaded remote Moodle PDFs replace this cache transparently.

enum SamplePDFGenerator {
    static func localURL(for material: CourseMaterial, course: Course) -> URL? {
        let safeID = material.id.replacingOccurrences(of: "/", with: "_")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("YU_\(course.code.replacingOccurrences(of: " ", with: ""))_\(safeID).pdf")

        if FileManager.default.fileExists(atPath: url.path) {
            return url
        }

        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        do {
            let data = renderer.pdfData { ctx in
                let totalPages = max(2, material.pageCount)
                for pageIndex in 1...totalPages {
                    ctx.beginPage()
                    drawPage(
                        in: pageRect,
                        pageNumber: pageIndex,
                        totalPages: totalPages,
                        material: material,
                        course: course
                    )
                }
            }
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    private static func drawPage(in rect: CGRect, pageNumber: Int, totalPages: Int, material: CourseMaterial, course: Course) {
        let emerald = UIColor(hex: 0x006B3F)
        let forest = UIColor(hex: 0x0B251B)
        let gold = UIColor(hex: 0xC9A227)
        let textDark = UIColor(hex: 0x0F1D17)
        let textMuted = UIColor(hex: 0x5E7068)
        let cardBg = UIColor(hex: 0xF5F7F6)

        // Header strip
        forest.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: rect.width, height: 88))
        gold.setFill()
        UIRectFill(CGRect(x: 0, y: 88, width: rect.width, height: 3))

        let rtlStyle = NSMutableParagraphStyle()
        rtlStyle.alignment = .right
        rtlStyle.baseWritingDirection = .rightToLeft

        let headerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 17, weight: .bold),
            .foregroundColor: UIColor.white,
            .paragraphStyle: rtlStyle
        ]
        ("جامعة اليرموك  ·  \(course.code)" as NSString).draw(
            in: CGRect(x: 36, y: 24, width: rect.width - 72, height: 28),
            withAttributes: headerAttrs
        )

        let subHeaderAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .regular),
            .foregroundColor: UIColor(hex: 0xA8C0B4),
            .paragraphStyle: rtlStyle
        ]
        ("\(course.title)  ·  \(course.professorName)" as NSString).draw(
            in: CGRect(x: 36, y: 52, width: rect.width - 72, height: 22),
            withAttributes: subHeaderAttrs
        )

        // Title Card
        let titleCard = UIBezierPath(roundedRect: CGRect(x: 36, y: 120, width: rect.width - 72, height: 100), cornerRadius: 16)
        cardBg.setFill()
        titleCard.fill()

        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 20, weight: .bold),
            .foregroundColor: textDark,
            .paragraphStyle: rtlStyle
        ]
        (material.title as NSString).draw(
            in: CGRect(x: 56, y: 138, width: rect.width - 112, height: 34),
            withAttributes: titleAttrs
        )

        let descAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: emerald,
            .paragraphStyle: rtlStyle
        ]
        ("\(material.weekLabel)  ·  \(material.kind.label)  ·  \(material.subtitle)" as NSString).draw(
            in: CGRect(x: 56, y: 178, width: rect.width - 112, height: 24),
            withAttributes: descAttrs
        )

        // Body Content
        var yPos: CGFloat = 256
        let sectionTitleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 15, weight: .semibold),
            .foregroundColor: textDark,
            .paragraphStyle: rtlStyle
        ]
        let heading = pageNumber == 1 ? "المحاور الأساسية في هذه المحاضرة:" : "ملاحظات دراسية وتمارين الصفحة \(pageNumber):"
        (heading as NSString).draw(in: CGRect(x: 36, y: yPos, width: rect.width - 72, height: 28), withAttributes: sectionTitleAttrs)
        yPos += 42

        let bodyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .regular),
            .foregroundColor: textMuted,
            .paragraphStyle: rtlStyle
        ]

        let bullets = pageNumber == 1
            ? material.summaryBullets
            : [
                "راجع الأمثلة المحلولة في الكتاب المرجعي وأعد تطبيقها يدوياً.",
                "تأكد من مقارنة الحلول الزمنية والمساحية لكل حالة اختبارية.",
                "هذه نسخة معاينة داخلية (المرحلة الأولى) وتُستبدل تلقائياً بملفات منصة التعلم الإلكتروني في المرحلة الثانية."
            ]

        for (idx, item) in bullets.enumerated() {
            let rowRect = CGRect(x: 36, y: yPos, width: rect.width - 72, height: 56)
            let box = UIBezierPath(roundedRect: rowRect, cornerRadius: 12)
            UIColor.white.setFill()
            box.fill()
            UIColor(hex: 0xE6ECE9).setStroke()
            box.lineWidth = 1
            box.stroke()

            ("\(idx + 1).  \(item)" as NSString).draw(
                in: rowRect.insetBy(dx: 16, dy: 14),
                withAttributes: bodyAttrs
            )
            yPos += 72
        }

        // Footer
        let footerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .regular),
            .foregroundColor: textMuted,
            .paragraphStyle: rtlStyle
        ]
        ("صفحة \(pageNumber) من \(totalPages)  ·  منصة جامعة اليرموك الذكية" as NSString).draw(
            in: CGRect(x: 36, y: rect.height - 46, width: rect.width - 72, height: 22),
            withAttributes: footerAttrs
        )
    }
}
