import SwiftUI
import Testing
import UIKit
@testable import ChoppedUI

@MainActor
@Suite struct GalleryTests {
    @Test(arguments: ComponentGallery.Page.allCases)
    func drawsEveryComponent(page: ComponentGallery.Page) throws {
        let image = render(ComponentGallery(page: page).environment(\.skipsEntranceMotion, true))
        #expect(image.size.width == 393)
        #expect(distinctColorCount(in: try #require(image.cgImage)) > 50)
        if let folder = ProcessInfo.processInfo.environment["GALLERY_OUTPUT"] {
            let file = URL(fileURLWithPath: folder).appendingPathComponent("\(page.rawValue).png")
            try #require(image.pngData()).write(to: file)
        }
    }

    private func render(_ view: some View) -> UIImage {
        let host = UIHostingController(rootView: view)
        host.safeAreaRegions = []
        let window = UIWindow(frame: CGRect(origin: .zero, size: host.sizeThatFits(in: CGSize(width: 393, height: 10_000))))
        window.overrideUserInterfaceStyle = .dark
        window.rootViewController = host
        window.isHidden = false
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(1))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        return UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { window.layer.render(in: $0.cgContext) }
    }

    private func distinctColorCount(in image: CGImage) -> Int {
        let side = 200
        var pixels = [UInt32](repeating: 0, count: side * side)
        pixels.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            context?.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
        }
        return Set(pixels).count
    }
}
