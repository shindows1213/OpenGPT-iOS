import UIKit

enum AppTheme: String, CaseIterable {
    case classicDark = "classic_dark"
    case classicLight = "classic_light"
    case frutigerAero = "frutiger_aero"
    case liquidGlass = "liquid_glass"

    var title: String {
        switch self {
        case .classicDark: return "Classic Dark"
        case .classicLight: return "Classic Light"
        case .frutigerAero: return "Frutiger Aero"
        case .liquidGlass: return "Liquid Glass"
        }
    }
}

struct ThemePalette {
    let background: UIColor
    let secondaryBackground: UIColor
    let surface: UIColor
    let primaryText: UIColor
    let secondaryText: UIColor
    let accent: UIColor
    let separator: UIColor
    let userBubble: UIColor
    let assistantBubble: UIColor
    let inputBackground: UIColor
    let placeholder: UIColor
    let blurStyle: UIBlurEffect.Style
}

final class ThemeManager {
    static let shared = ThemeManager()
    static let didChangeNotification = Notification.Name("OpenGPTThemeDidChange")

    private let storageKey = "opengpt.selectedTheme"

    private(set) var currentTheme: AppTheme

    var palette: ThemePalette {
        switch currentTheme {
        case .classicDark:
            return ThemePalette(
                background: UIColor(hex: 0x101216),
                secondaryBackground: UIColor(hex: 0x171A20),
                surface: UIColor(hex: 0x232831),
                primaryText: UIColor(hex: 0xF2F4F8),
                secondaryText: UIColor(hex: 0x8992A2),
                accent: UIColor(hex: 0x526FE8),
                separator: UIColor(hex: 0x292E38),
                userBubble: UIColor(hex: 0x334B79),
                assistantBubble: UIColor(hex: 0x232831),
                inputBackground: UIColor(hex: 0x242933),
                placeholder: UIColor(hex: 0x7E8797),
                blurStyle: .dark
            )
        case .classicLight:
            return ThemePalette(
                background: UIColor(hex: 0xF4F6FA),
                secondaryBackground: UIColor(hex: 0xFFFFFF),
                surface: UIColor(hex: 0xFFFFFF),
                primaryText: UIColor(hex: 0x172033),
                secondaryText: UIColor(hex: 0x68748A),
                accent: UIColor(hex: 0x4267D5),
                separator: UIColor(hex: 0xDCE2EC),
                userBubble: UIColor(hex: 0xDCE8FF),
                assistantBubble: UIColor(hex: 0xFFFFFF),
                inputBackground: UIColor(hex: 0xE9EDF5),
                placeholder: UIColor(hex: 0x8993A5),
                blurStyle: .light
            )
        case .frutigerAero:
            return ThemePalette(
                background: UIColor(hex: 0xC8EDFA),
                secondaryBackground: UIColor(hex: 0xE8FAFF),
                surface: UIColor(hex: 0xDDF7FF),
                primaryText: UIColor(hex: 0x123B59),
                secondaryText: UIColor(hex: 0x477A96),
                accent: UIColor(hex: 0x168DCE),
                separator: UIColor(hex: 0xA6DDED),
                userBubble: UIColor(hex: 0x9BDCF5),
                assistantBubble: UIColor(hex: 0xE8FAFF),
                inputBackground: UIColor(hex: 0xD5F2FC),
                placeholder: UIColor(hex: 0x6496AC),
                blurStyle: .light
            )
        case .liquidGlass:
            return ThemePalette(
                background: UIColor(hex: 0x171B29),
                secondaryBackground: UIColor(hex: 0x22283A),
                surface: UIColor(hex: 0x30394F),
                primaryText: UIColor(hex: 0xF5F7FF),
                secondaryText: UIColor(hex: 0xAAB5CD),
                accent: UIColor(hex: 0x8CAEFF),
                separator: UIColor(hex: 0x46516A),
                userBubble: UIColor(hex: 0x465F91),
                assistantBubble: UIColor(hex: 0x30394F),
                inputBackground: UIColor(hex: 0x343E55),
                placeholder: UIColor(hex: 0x9AA8C2),
                blurStyle: .dark
            )
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: storageKey)
        currentTheme = AppTheme(rawValue: saved ?? "") ?? .classicDark
    }

    func setTheme(_ theme: AppTheme) {
        guard currentTheme != theme else { return }
        currentTheme = theme
        UserDefaults.standard.set(theme.rawValue, forKey: storageKey)
        NotificationCenter.default.post(
            name: ThemeManager.didChangeNotification,
            object: self
        )
    }

    func apply(to window: UIWindow?) {
        guard let window = window else { return }

        if #available(iOS 13.0, *) {
            switch currentTheme {
            case .classicLight, .frutigerAero:
                window.overrideUserInterfaceStyle = .light
            case .classicDark, .liquidGlass:
                window.overrideUserInterfaceStyle = .dark
            }
        }

        window.backgroundColor = palette.background
    }
}
