//
//  CGImage+LiftingSubject.swift
//  FloorMobile
//

import CoreGraphics
import CoreVideo
import Vision

extension CGImage {
    /// The picture's subject — a product, the model wearing it — lifted out of
    /// whatever is around it, which is made transparent: Apple's subject
    /// lifting (Vision), the long press on a photo in Photos. Any background —
    /// white, a studio's grey, a gradient, a street —, nothing to tune.
    ///
    /// `nil` when Vision finds no subject — a pattern, a landscape — or
    /// cannot run.
    nonisolated func liftingSubject() -> (image: CGImage, touchesEdge: Bool)? {
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: self)
        guard (try? handler.perform([request])) != nil,
              let observation = request.results?.first,
              let mask = try? observation.generateScaledMaskForImage(
                  forInstances: observation.allInstances, from: handler
              )
        else { return nil }

        CVPixelBufferLockBaseAddress(mask, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
        guard CVPixelBufferGetWidth(mask) == width, CVPixelBufferGetHeight(mask) == height,
              let base = CVPixelBufferGetBaseAddress(mask)
        else { return nil }
        let bytesPerRow = CVPixelBufferGetBytesPerRow(mask)
        // One 32-bit float per pixel, from 0 (around) to 1 (subject).
        return masked { x, y in
            Double(base.advanced(by: y * bytesPerRow).assumingMemoryBound(to: Float.self)[x])
        }
    }

    /// This picture with each pixel as opaque as `opacity(x, y)` says, from 0
    /// to 1, (0, 0) at the top left — a subject's mask.
    ///
    /// Also tells whether the subject touches the picture's edge — a model cut
    /// at the knees — rather than standing clear of it: a fifth or more of a
    /// side more than half opaque, which a sleeve's tip is not.
    ///
    /// `nil` when the picture cannot be redrawn.
    nonisolated func masked(by opacity: (_ x: Int, _ y: Int) -> Double) -> (image: CGImage, touchesEdge: Bool)? {
        let width = self.width, height = self.height
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                  data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                  space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ),
              let data = context.data
        else { return nil }
        context.draw(self, in: CGRect(x: 0, y: 0, width: width, height: height))

        // Premultiplied: colour and alpha scale together.
        let pixels = data.bindMemory(to: UInt8.self, capacity: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let scale = min(1, max(0, opacity(x, y)))
                let offset = (y * width + x) * 4
                for channel in 0..<4 {
                    pixels[offset + channel] = UInt8((Double(pixels[offset + channel]) * scale).rounded())
                }
            }
        }

        // Top, bottom, left, right.
        let sides = [
            (0..<width).map { ($0, 0) },
            (0..<width).map { ($0, height - 1) },
            (0..<height).map { (0, $0) },
            (0..<height).map { (width - 1, $0) },
        ]
        let touchesEdge = sides.contains { side in
            side.filter { opacity($0.0, $0.1) > 0.5 }.count * 5 >= side.count
        }
        return context.makeImage().map { ($0, touchesEdge) }
    }
}
