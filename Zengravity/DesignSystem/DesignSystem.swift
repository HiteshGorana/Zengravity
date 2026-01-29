//
//  DesignSystem.swift
//  Zengravity
//
//  Created for the "Premium Travel App" aesthetic.
//  Centralizes Colors, Fonts, and common UI modifiers.
//

import SwiftUI

// MARK: - Colors

extension Color {
    /// The main background color for the app (Void Black).
    static let zgBackground = Color(hex: "0A0A0A") // Deep void black
    
    /// The surface color for cards and floating elements (slightly lighter than background).
    static let zgSurface = Color(hex: "1C1C1E")
    
    /// Primary Accent Color (Vibrant Purple/Indigo).
    static let zgAccent = Color(hex: "5E5CE6")
    
    /// Secondary Accent (Soft Teal/Cyan for positive indicators).
    static let zgSecondary = Color(hex: "64D2FF")
    
    /// Text Colors
    static let zgTextPrimary = Color.white
    static let zgTextSecondary = Color.white.opacity(0.7)
    static let zgTextTertiary = Color.white.opacity(0.4)
    /// Semantic Colors
    static let zgSuccess = Color(hex: "34C759") // Green
    static let zgError = Color(hex: "FF3B30")   // Red
    static let zgWarning = Color(hex: "FFCC00") // Yellow
}

// MARK: - Hex Initialization
// (Extensions moved to bottom or kept in place if separate)

// MARK: - Typography
// (ZGFont is separate)

// MARK: - Modifiers

// ... GlassCardModifier ...

extension View {
    /// Secondary button style (bordered/glass).
    func secondaryButtonStyle() -> some View {
        self
            .font(ZGFont.headline)
            .foregroundStyle(Color.zgTextPrimary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}

// MARK: - Animation Extensions

extension Animation {
    static var zgSpring: Animation {
        .spring(response: 0.4, dampingFraction: 0.7)
    }
    
    static var zgEaseOut: Animation {
        .easeOut(duration: 0.2)
    }
}

struct ListItemStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .glassCard(cornerRadius: 16)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
    }
}

extension View {
    func listItemStyle() -> some View {
        modifier(ListItemStyle())
    }
}

// MARK: - Hex Initialization
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography

struct ZGFont {
    /// Large title for page headers.
    static let largeTitle = Font.system(.largeTitle, design: .rounded).weight(.bold)
    
    /// Title for section headers.
    static let title = Font.system(.title, design: .rounded).weight(.semibold)
    
    /// Title 2 for card elements.
    static let title2 = Font.system(.title2, design: .rounded).weight(.semibold)
    
    /// Title 3 for minor headers.
    static let title3 = Font.system(.title3, design: .rounded).weight(.medium)
    
    /// Headline for prominent info.
    static let headline = Font.system(.headline, design: .rounded).weight(.semibold)
    
    /// Body text for descriptions.
    static let body = Font.system(.body, design: .rounded)
    
    /// Caption for metadata.
    static let caption = Font.system(.caption, design: .rounded)
}

// MARK: - Modifiers

struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(.regularMaterial) // Native macOS glass effect
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}

extension View {
    /// Applies a glassmorphism card style.
    func glassCard(cornerRadius: CGFloat = 16) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
    
    /// Applies the standard app background.
    func zgBackground() -> some View {
        self.background(Color.zgBackground.ignoresSafeArea())
    }
    
    /// Standard primary button style.
    func primaryButtonStyle() -> some View {
        self
            .font(ZGFont.headline)
            .foregroundStyle(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.zgAccent)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color.zgAccent.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Animation

struct Motion {
    /// Snappy spring for interactive elements (buttons, toggles).
    static let snappy = Animation.spring(response: 0.3, dampingFraction: 0.6)
    
    /// Smooth spring for layout changes and page transitions.
    static let smooth = Animation.spring(response: 0.5, dampingFraction: 0.8)
    
    /// Stagger delay for list items.
    static func stagger(index: Int) -> Double {
        return Double(index) * 0.05
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(Motion.snappy, value: configuration.isPressed)
    }
}

