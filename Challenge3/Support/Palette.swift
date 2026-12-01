import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
enum Palette {
    static let accent = Color(red: 0.33, green: 0.62, blue: 1.0)
    static let gold = Color(red: 0.92, green: 0.72, blue: 0.36)
    static let structure = Color(red: 0.95, green: 0.45, blue: 0.45)
    static let chord = Color(red: 0.45, green: 0.75, blue: 0.55)
    static let drum = Color(red: 0.95, green: 0.65, blue: 0.30)
    static let melody = Color(red: 0.70, green: 0.55, blue: 0.95)
    static let background = dynamic(
        light: .init(red: 0.96, green: 0.97, blue: 1.0, alpha: 1),
        dark: .init(red: 0.043, green: 0.06, blue: 0.12, alpha: 1)
    )
    static let panel = dynamic(
        light: .init(white: 1.0, alpha: 1),
        dark: .init(red: 0.1, green: 0.14, blue: 0.24, alpha: 1)
    )
    static let cream = dynamic(
        light: .init(red: 0.08, green: 0.10, blue: 0.16, alpha: 1),
        dark: .init(red: 0.93, green: 0.95, blue: 1.0, alpha: 1)
    )
    static let subtle = dynamic(
        light: .init(red: 0.90, green: 0.93, blue: 0.98, alpha: 1),
        dark: .init(red: 0.08, green: 0.11, blue: 0.18, alpha: 1)
    )
    static let muted = Color.secondary
    private static func dynamic(light: UIColor, dark: UIColor) -> Color {
        #if canImport(UIKit)
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        })
        #elseif canImport(AppKit)
        Color(NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
        })
        #else
        Color(light)
        #endif
    }
}
