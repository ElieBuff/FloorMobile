//
//  Array+Replacing.swift
//  FloorMobile
//

import Foundation

nonisolated extension Array where Element: Identifiable {
    /// Puts `element` in the place of the one with its `id`; nothing when
    /// there is none.
    ///
    /// For a value the server answered an edit with: what shows it — a
    /// list's pages (`SearchPages.replace`), the recent clients — takes it
    /// where the earlier one stood, its order kept.
    mutating func replace(_ element: Element) {
        guard let index = firstIndex(where: { $0.id == element.id }) else { return }
        self[index] = element
    }
}
