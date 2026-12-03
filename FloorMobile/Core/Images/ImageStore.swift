//
//  ImageStore.swift
//  FloorMobile
//

import CoreGraphics
import Foundation
import ImageIO

/// Pictures from the network, each downloaded, shrunk to the size its screen
/// asks for and prepared once (`prepare`), then kept in memory by URL and
/// size, the way an image cache does; `URLSession` keeps its HTTP cache under
/// it.
///
/// What to prepare is the user's — a product's subject lifted out of its
/// background (`ProductImage`), or nothing (`ImageStore { $0 }`). The
/// prepared picture is what is kept, so costly work is done once. One store
/// per kind of picture, held by what shows it (`ProductThumbnail.store`).
///
/// A screen asks for the picture at the size it shows it — its points times
/// the screen's scale —, Apple's practice: never a full picture decoded for a
/// small tile, never a small copy stretched on a large one. The same picture
/// at two sizes is two copies.
///
/// Two screens asking for the same picture at the same size at once share one
/// download. A picture that cannot be had — no answer, not an image — is not
/// kept: the next one asks again.
actor ImageStore<Prepared: Sendable> {
    /// `NSCache` wants a class.
    private final class Entry {
        let picture: Prepared
        init(_ picture: Prepared) { self.picture = picture }
    }

    /// What is done to each picture once downloaded and shrunk.
    private let prepare: @Sendable (CGImage) -> Prepared
    /// The pictures kept, by `key(_:_:)`.
    private let cache = NSCache<NSString, Entry>()
    /// The downloads under way, by `key(_:_:)`.
    private var loading: [String: Task<Prepared?, Never>] = [:]

    init(prepare: @escaping @Sendable (CGImage) -> Prepared) {
        self.prepare = prepare
    }

    /// The picture at `url`, its longest side `maxPixelSize` pixels at most,
    /// prepared; `nil` when it cannot be had.
    func image(for url: URL, maxPixelSize: Int) async -> Prepared? {
        let key = Self.key(url, maxPixelSize)
        if let entry = cache.object(forKey: key as NSString) {
            return entry.picture
        }
        if let task = loading[key] {
            return await task.value
        }
        let prepare = prepare
        let task = Task { await Self.load(url, maxPixelSize: maxPixelSize, prepare: prepare) }
        loading[key] = task
        let picture = await task.value
        loading[key] = nil
        if let picture {
            cache.setObject(Entry(picture), forKey: key as NSString)
        }
        return picture
    }

    /// One copy of a picture: its URL at one size.
    private static func key(_ url: URL, _ maxPixelSize: Int) -> String {
        "\(maxPixelSize) \(url.absoluteString)"
    }

    /// Downloads, shrinks and prepares the picture, away from the store and
    /// the main actor.
    @concurrent
    private static func load(
        _ url: URL, maxPixelSize: Int, prepare: @Sendable (CGImage) -> Prepared
    ) async -> Prepared? {
        guard let (data, response) = try? await URLSession.shared.data(from: url),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? true,
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                  kCGImageSourceCreateThumbnailFromImageAlways: true,
                  kCGImageSourceCreateThumbnailWithTransform: true,
                  kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
              ] as CFDictionary)
        else { return nil }
        return prepare(image)
    }
}
