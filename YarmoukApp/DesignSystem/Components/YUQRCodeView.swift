import SwiftUI
import CoreImage.CIFilterBuiltins

// MARK: - Crisp Native CoreImage QR Code Generator for Digital Student ID
struct YUQRCodeView: View {
    let payload: String
    var size: CGFloat = 190

    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()

    var body: some View {
        Group {
            if let image = generateQRCode(from: payload) {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "qrcode")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(YUTheme.Colors.deepForest)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel("رمز الاستجابة السريعة للبطاقة الجامعية")
    }

    private func generateQRCode(from string: String) -> UIImage? {
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"

        guard let outputImage = filter.outputImage else { return nil }
        let scaled = outputImage.transformed(by: CGAffineTransform(scaleX: 12, y: 12))
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
