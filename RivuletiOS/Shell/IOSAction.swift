// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
// Copyright (C) 2025-2026 Bain Gurley

import Foundation

/// A comparable box around a stored action closure, for `@Entry` environment
/// values. The `@Entry` macro compares old against new to decide whether
/// dependents invalidate; closures are never `==`, so a bare closure warns
/// ("may invalidate dependents on every update"). This box compares by identity,
/// which is exactly as stable as the closure it wraps.
struct IOSAction: Equatable {
    private let box: Box

    private final class Box {
        let action: () -> Void
        init(_ action: @escaping () -> Void) { self.action = action }
    }

    init(_ action: @escaping () -> Void) { box = Box(action) }

    /// The empty action, for the environment values' defaults.
    static let noop = IOSAction {}

    static func == (lhs: IOSAction, rhs: IOSAction) -> Bool { lhs.box === rhs.box }

    /// Runs the wrapped action.
    func call() { box.action() }

    /// Lets the box be called like the closure it wraps (`action()`).
    func callAsFunction() { box.action() }
}
