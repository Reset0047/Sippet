import CoreGraphics
import JavaScriptCore
import SwiftUI
import UIKit
import WidgetKit

/// Runs Resources/art.js and hands its pixels to SwiftUI.
public final class ArtEngine {
    public static let shared = ArtEngine()
    private let context: JSContext?
    private let art: JSValue?

    private init() {
        let context = JSContext()
        if let url = Bundle.main.url(forResource: "art", withExtension: "js"),
           let code = try? String(contentsOf: url, encoding: .utf8) {
            _ = context?.evaluateScript(code)
        }
        self.context = context
        art = context?.objectForKeyedSubscript("art")
    }

    public func draw(_ picture: String, _ arguments: [Any]) -> CGImage? {
        guard let context,
              let canvas = art?.invokeMethod(picture, withArguments: arguments), canvas.isObject,
              let pixels = canvas.forProperty("px"), pixels.isObject,
              let width = canvas.forProperty("w")?.toInt32(), let height = canvas.forProperty("h")?.toInt32(),
              width > 0, height > 0,
              let bytes = JSObjectGetTypedArrayBytesPtr(context.jsGlobalContextRef, pixels.jsValueRef, nil)
        else { return nil }
        let w = Int(width), h = Int(height)
        let data = Data(bytes: bytes, count: w * h * 4)
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                       space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }

    /// A finished picture: the scenery of a place with everything else on top of it.
    public static func picture(_ place: String, _ look: Look) -> CGImage? {
        guard let front = shared.draw(place, [look.js]) else { return nil }
        guard let back = scenery(place, look.theme),
              let canvas = CGContext(data: nil, width: front.width, height: front.height, bitsPerComponent: 8, bytesPerRow: 0,
                                     space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return front }
        let all = CGRect(x: 0, y: 0, width: front.width, height: front.height)
        canvas.interpolationQuality = .none
        canvas.draw(back, in: all)
        canvas.draw(front, in: all)
        return canvas.makeImage()
    }

    public static func scenery(_ place: String, _ theme: String) -> CGImage? {
        UIImage(named: "\(place)_\(theme)")?.cgImage
    }
}

/// A picture whose pixels stay square and sharp.
public struct Pixels: View {
    let image: CGImage?

    public init(image: CGImage?) {
        self.image = image
    }

    public var body: some View {
        if let image {
            Image(decorative: image, scale: 1)
                .resizable()
                .interpolation(.none)
                .keepingItsColors()
        }
    }
}

extension Image {
    /// Without this, a tinted Home Screen would turn the lake into one flat color.
    @ViewBuilder
    func keepingItsColors() -> some View {
        if #available(iOS 18.0, *) {
            widgetAccentedRenderingMode(.fullColor)
        } else {
            self
        }
    }
}
