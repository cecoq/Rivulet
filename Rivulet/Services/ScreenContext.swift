// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
// Copyright (C) 2025-2026 Bain Gurley

//
//  ScreenContext.swift
//  Rivulet
//
//  UIScreen.main is deprecated (iOS/tvOS 26). Callers here all run with a
//  connected UI, so resolve the screen from the app's window scenes instead.
//

#if canImport(UIKit)
import UIKit

enum ScreenContext {
    /// The app's main screen, from the first connected window scene; nil when
    /// no scene is connected yet.
    static var screen: UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.screen }
            .first
    }

    /// The main screen's bounds.
    static var bounds: CGRect { screen?.bounds ?? .zero }
}
#endif
