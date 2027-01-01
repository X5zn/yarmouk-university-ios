import UIKit

// MARK: - Auto Brightness Boost Controller for Digital ID QR Scanning
@MainActor
final class BrightnessController {
    private var previousBrightness: CGFloat?

    func boostForScanning() {
        if previousBrightness == nil {
            previousBrightness = UIScreen.main.brightness
        }
        UIScreen.main.brightness = 1.0
    }

    func restoreIfNeeded() {
        guard let saved = previousBrightness else { return }
        UIScreen.main.brightness = saved
        previousBrightness = nil
    }
}
