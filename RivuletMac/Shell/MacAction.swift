// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
// Copyright (C) 2025-2026 Bain Gurley

import Foundation

/// A comparable box around a stored action closure, for `@Entry` environment
/// values. The `@Entry` macro compares old against new to decide whether
/// dependents invalidate; closures are never `==`, so a bare closure warns
/// ("may invalidate dependents on every update"). This box compares by identity,
/// which is exactly as stable as the closure it wraps. The zero-argument shape
/// (`MacAction<Void>`) gets its own no-argument call forms below, since Swift
/// does not let a `Void` parameter be omitted at a call site.
struct MacAction<Argument>: Equatable {
    private final class Box {
        let action: (Argument) -> Void
        init(_ action: @escaping (Argument) -> Void) { self.action = action }
    }

    private let box: Box

    init(_ action: @escaping (Argument) -> Void) { box = Box(action) }

    static func == (lhs: MacAction, rhs: MacAction) -> Bool { lhs.box === rhs.box }

    /// Lets the box be called like the closure it wraps (`action(value)`).
    func callAsFunction(_ argument: Argument) { box.action(argument) }
}

extension MacAction where Argument == Void {
    /// The no-argument call forms for the `Void` shape.
    func callAsFunction() { box.action(()) }
}