import SwiftUI
import WidgetKit
import UIKit

enum QuoteWidgetStyle: String, CaseIterable, Identifiable {
    case light
    case dark
    var id: String { rawValue }
    var title: String { self == .light ? "سفید" : "مشکی" }
    var defaultBackground: String { self == .light ? "#FFFFFF" : "#000000" }
    var defaultText: String { self == .light ? "#000000" : "#FFFFFF" }
}

struct WidgetSettings {
    var backgroundColor: String
    var textColor: String
    var fontSize: Double
    var lineSpacing: Double
    var padding: Double

    static func defaults(for style: QuoteWidgetStyle) -> WidgetSettings {
        WidgetSettings(backgroundColor: style.defaultBackground, textColor: style.defaultText,
                       fontSize: 17, lineSpacing: 4, padding: 14)
    }

    // SideStore appends the free-team identifier to provisioned App Group IDs.
    // Prefer that runtime identifier, while retaining the unsuffixed ID for Xcode installs.
    static let appGroupIDs = [
        "group.ir.starlights.energywidget.G89KJY2877",
        "group.ir.starlights.energywidget"
    ]

    static var resolvedAppGroupID: String? {
        appGroupIDs.first {
            FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) != nil
        }
    }

    static var appGroupAvailable: Bool {
        resolvedAppGroupID != nil
    }

    private static func sharedStore() -> UserDefaults? {
        guard let groupID = resolvedAppGroupID else { return nil }
        return UserDefaults(suiteName: groupID)
    }

    static func load(for style: QuoteWidgetStyle) -> WidgetSettings {
        guard let store = sharedStore() else {
            return .defaults(for: style)
        }
        let base = "widget.\(style.rawValue)."
        let fallback = WidgetSettings.defaults(for: style)
        return WidgetSettings(
            backgroundColor: store.string(forKey: base + "background") ?? fallback.backgroundColor,
            textColor: store.string(forKey: base + "text") ?? fallback.textColor,
            fontSize: store.object(forKey: base + "fontSize") == nil ? fallback.fontSize : store.double(forKey: base + "fontSize"),
            lineSpacing: store.object(forKey: base + "lineSpacing") == nil ? fallback.lineSpacing : store.double(forKey: base + "lineSpacing"),
            padding: store.object(forKey: base + "padding") == nil ? fallback.padding : store.double(forKey: base + "padding")
        )
    }

    @discardableResult
    func save(for style: QuoteWidgetStyle) -> Bool {
        guard let defaults = Self.sharedStore() else { return false }
        let base = "widget.\(style.rawValue)."
        defaults.set(backgroundColor, forKey: base + "background")
        defaults.set(textColor, forKey: base + "text")
        defaults.set(fontSize, forKey: base + "fontSize")
        defaults.set(lineSpacing, forKey: base + "lineSpacing")
        defaults.set(padding, forKey: base + "padding")
        let saved = defaults.synchronize()
        WidgetCenter.shared.reloadAllTimelines()
        return saved
    }

    
}

extension Color {
    init(hex: String) {
        let value = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let number = UInt64(value, radix: 16) ?? 0
        self.init(.sRGB, red: Double((number >> 16) & 0xFF) / 255,
                  green: Double((number >> 8) & 0xFF) / 255,
                  blue: Double(number & 0xFF) / 255, opacity: 1)
    }
}

extension Color {
    func toHex() -> String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
