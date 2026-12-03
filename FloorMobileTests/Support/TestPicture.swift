//
//  TestPicture.swift
//  FloorMobileTests
//

import CoreGraphics
import Testing

/// Pictures drawn in a test, pixel by pixel, and their pixels read back.
enum TestPicture {

    /// A `side` × `side` picture, each pixel coloured by `color(x, y)` as RGBA
    /// from 0 to 255, (0, 0) at the top left.
    static func make(side: Int = 48, _ color: (Int, Int) -> (UInt8, UInt8, UInt8, UInt8)) throws -> CGImage {
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        for y in 0..<side {
            for x in 0..<side {
                let (red, green, blue, alpha) = color(x, y)
                let index = (y * side + x) * 4
                // Premultiplied, as the context stores it.
                let scale = Double(alpha) / 255
                pixels[index] = UInt8(Double(red) * scale)
                pixels[index + 1] = UInt8(Double(green) * scale)
                pixels[index + 2] = UInt8(Double(blue) * scale)
                pixels[index + 3] = alpha
            }
        }
        let context = try pixels.withUnsafeMutableBytes { buffer in
            try context(data: buffer.baseAddress, width: side, height: side)
        }
        return try #require(context.makeImage())
    }

    /// The pixel at (x, y) of `image`, premultiplied, (0, 0) at the top left.
    static func pixel(
        of image: CGImage, x: Int, y: Int
    ) throws -> (red: UInt8, green: UInt8, blue: UInt8, alpha: UInt8) {
        let context = try context(data: nil, width: image.width, height: image.height)
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let data = try #require(context.data)
        let pixels = data.bindMemory(to: UInt8.self, capacity: image.width * image.height * 4)
        let index = (y * image.width + x) * 4
        return (pixels[index], pixels[index + 1], pixels[index + 2], pixels[index + 3])
    }

    /// An sRGB context of 8-bit RGBA, premultiplied.
    private static func context(data: UnsafeMutableRawPointer?, width: Int, height: Int) throws -> CGContext {
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        return try #require(CGContext(
            data: data, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
    }
}
