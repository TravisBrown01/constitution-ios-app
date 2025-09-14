//
//  Theme.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

// MARK: - Theme Colors
extension Color {
    // Primary Colors (using auto-generated asset symbols)
    // static let constitutionBlue - auto-generated
    // static let foundersGold - auto-generated
    // static let libertyRed - auto-generated
    static let parchmentCream = Color("ParchmentCream")
    
    // Neutral Colors
    static let constitutionGray = Color("ConstitutionGray")
    static let constitutionLightGray = Color("ConstitutionLightGray")
    // static let constitutionDarkGray - auto-generated
    
    // Semantic Colors
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    // static let cardBackground - auto-generated
    // static let screenBackground - auto-generated
    
    // Accent Colors
    // static let successGreen - auto-generated
    static let warningOrange = Color("WarningOrange")
    static let errorRed = Color("ErrorRed")
}

// MARK: - Typography
extension Font {
    // Display Fonts
    static let largeTitle = Font.largeTitle.weight(.bold)
    static let title1 = Font.title.weight(.semibold)
    static let title2 = Font.title2.weight(.semibold)
    static let title3 = Font.title3.weight(.medium)
    
    // Body Fonts
    static let bodyLarge = Font.body.weight(.regular)
    static let bodyMedium = Font.callout.weight(.regular)
    static let bodySmall = Font.footnote.weight(.regular)
    
    // Constitution-specific fonts
    static let constitutionTitle = Font.custom("Georgia", size: 24).weight(.bold)
    static let constitutionBody = Font.custom("Georgia", size: 16).weight(.regular)
    static let constitutionCaption = Font.custom("Georgia", size: 14).weight(.regular)
    
    // Dynamic fonts based on user settings
    static func constitutionBodyDynamic(size: Double) -> Font {
        return Font.custom("Georgia", size: size).weight(.regular)
    }
    
    static func bodyMediumDynamic(size: Double) -> Font {
        return Font.system(size: size).weight(.regular)
    }
}

// MARK: - Spacing
enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius
enum CornerRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let extraLarge: CGFloat = 24
}

// MARK: - Shadow
struct AppShadow {
    static let light = Shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    static let medium = Shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
    static let heavy = Shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - View Modifiers
extension View {
    func cardStyle() -> some View {
        self
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.medium)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    func primaryButtonStyle() -> some View {
        self
            .font(.bodyLarge)
            .foregroundColor(.white)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(Color.constitutionBlue)
            .cornerRadius(CornerRadius.medium)
    }
    
    func secondaryButtonStyle() -> some View {
        self
            .font(.bodyLarge)
            .foregroundColor(.constitutionBlue)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .stroke(Color.constitutionBlue, lineWidth: 1)
            )
    }
    
    func constitutionTextStyle() -> some View {
        self
            .font(.constitutionBody)
            .foregroundColor(.primaryText)
            .lineSpacing(4)
    }
    
    func constitutionTextStyleDynamic(fontSize: Double) -> some View {
        self
            .font(.constitutionBodyDynamic(size: fontSize))
            .foregroundColor(.primaryText)
            .lineSpacing(4)
    }
    
    func sectionHeaderStyle() -> some View {
        self
            .font(.title3)
            .foregroundColor(.constitutionBlue)
            .padding(.bottom, Spacing.sm)
    }
}
