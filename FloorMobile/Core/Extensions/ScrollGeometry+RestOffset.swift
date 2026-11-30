//
//  ScrollGeometry+RestOffset.swift
//  FloorMobile
//

import SwiftUI

extension ScrollGeometry {
    /// How far the content has scrolled from its rest position: 0 at rest,
    /// negative while it is pulled down past its top.
    ///
    /// From rest, not from the content's origin: under a navigation bar a
    /// scrollable at rest sits at minus its top inset. The one place this is
    /// worked out — the ambient background, which its shapes follow
    /// (`AmbientBackgroundModifier`), and a client's profile, whose header
    /// folds on it (`ProfileHeaderScroll`), must agree on where rest is.
    var offsetFromRest: CGFloat {
        contentOffset.y + contentInsets.top
    }
}
