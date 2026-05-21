import SwiftUI

enum Theme {
    // Background palette (from HTML)
    static let bg        = Color(hex: "#080808")
    static let surface   = Color(hex: "#101010")
    static let surface2  = Color(hex: "#161616")
    static let border    = Color(hex: "#1e1e1e")
    static let border2   = Color(hex: "#2a2a2a")
    static let text      = Color(hex: "#e8e4dc")
    static let muted     = Color(hex: "#555555")
    static let muted2    = Color(hex: "#888888")

    // Per-week accent colors
    static let w1 = Color(hex: "#d4a853")          // gold
    static let w1Bg = Color(hex: "#1e1608")
    static let w2 = Color(hex: "#6baaff")          // blue
    static let w2Bg = Color(hex: "#080e1e")
    static let w3 = Color(hex: "#7ec87e")          // green
    static let w3Bg = Color(hex: "#081208")
    static let w4 = Color(hex: "#e07d9a")          // rose
    static let w4Bg = Color(hex: "#1e0810")

    // Day-type accents map to week colors
    static func dayTypeColor(_ type: String) -> Color {
        switch type {
        case "structure":   return w1
        case "voice":       return w2
        case "story":       return w3
        case "clarity":     return Color(hex: "#ffcc55")
        case "integration": return w4
        case "study":       return Color(hex: "#9f7fff")
        case "rest":        return Color(hex: "#888888")
        default:            return w1
        }
    }

    static func weekColor(_ num: Int) -> Color {
        switch num {
        case 1: return w1
        case 2: return w2
        case 3: return w3
        case 4: return w4
        default: return w1
        }
    }

    static func weekBg(_ num: Int) -> Color {
        switch num {
        case 1: return w1Bg
        case 2: return w2Bg
        case 3: return w3Bg
        case 4: return w4Bg
        default: return w1Bg
        }
    }

    static let cardCornerRadius: CGFloat = 14
    static let smallCornerRadius: CGFloat = 8
}

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        let r = Double((v >> 16) & 0xFF) / 255
        let g = Double((v >> 8) & 0xFF) / 255
        let b = Double(v & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    var hexString: String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r*255), Int(g*255), Int(b*255))
    }
}

extension Font {
    static let speakDisplay  = Font.system(size: 38, weight: .black, design: .serif)
    static let speakTitle    = Font.system(size: 24, weight: .bold, design: .serif)
    static let speakHeadline = Font.system(size: 17, weight: .semibold, design: .default)
    static let speakBody     = Font.system(size: 15, weight: .regular, design: .default)
    static let speakCaption  = Font.system(size: 13, weight: .regular, design: .default)
    static let speakMono     = Font.system(size: 11, weight: .semibold, design: .monospaced)
    static let speakMonoBig  = Font.system(size: 14, weight: .semibold, design: .monospaced)
}

struct CardStyle: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous)
                    .fill(Theme.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous)
                    .stroke(Theme.border, lineWidth: 1)
            )
    }
}

extension View {
    func speakCard(padding: CGFloat = 16) -> some View {
        modifier(CardStyle(padding: padding))
    }
}
