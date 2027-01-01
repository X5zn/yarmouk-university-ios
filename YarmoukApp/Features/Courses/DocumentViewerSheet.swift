import SwiftUI
import PDFKit

// MARK: - In-App Document Viewer (PDFKit + Native Share/Download Sheet)
// Never kicks the user out to Safari.

struct DocumentViewerSheet: View {
    let material: CourseMaterial
    let course: Course
    @Environment(\.dismiss) private var dismiss
    @State private var pdfURL: URL?
    @State private var showShareSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Metadata strip
                HStack(spacing: 10) {
                    YUStatusPill(text: material.kind.label, icon: material.kind.iconName, style: .emeraldSoft)
                    Text("\(material.weekLabel) · \(material.fileSizeText)")
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                    Spacer()
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, 10)
                .background(YUTheme.Colors.card)

                Divider().overlay(YUTheme.Colors.separator)

                if let pdfURL {
                    PDFKitRepresentable(url: pdfURL)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    VStack(spacing: 12) {
                        ProgressView().tint(YUTheme.Colors.primaryEmerald)
                        Text("جارٍ تجهيز المستند للعرض...")
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .background(YUTheme.Colors.canvas)
            .navigationTitle(material.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if pdfURL != nil {
                        Button {
                            YUHaptics.light()
                            showShareSheet = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "square.and.arrow.up")
                                Text("مشاركة")
                            }
                            .font(YUTheme.Typography.caption)
                        }
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let pdfURL {
                    ActivityShareSheet(items: [pdfURL])
                }
            }
            .task {
                pdfURL = SamplePDFGenerator.localURL(for: material, course: course)
            }
        }
    }
}

private struct PDFKitRepresentable: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.backgroundColor = UIColor.systemGroupedBackground
        pdfView.document = PDFDocument(url: url)
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document?.documentURL != url {
            uiView.document = PDFDocument(url: url)
        }
    }
}

private struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
