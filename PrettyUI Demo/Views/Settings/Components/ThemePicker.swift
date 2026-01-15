//
//  ThemePicker.swift
//  PrettyUI Demo
//
//  Theme picker modal showcasing theme switching functionality.
//

import SwiftUI
import PrettyUI

struct ThemePicker: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.pModalDismiss) private var modalDismiss
    @EnvironmentObject var toastManager: PToastManager
    @AppStorage("selectedTheme") private var selectedTheme = "sky"
    
    let onDismiss: () -> Void
    
    // Theme colors with their hex values
    private let themeColors: [(id: String, name: String, color: Color)] = [
        // Row 1 - Warm colors
        ("coral", "Coral", Color(hex: "#FF6B6B")),
        ("rose", "Rose", Color(hex: "#F43F7E")),
        ("pink", "Pink", Color(hex: "#E879F9")),
        ("purple", "Purple", Color(hex: "#A78BFA")),
        ("indigo", "Indigo", Color(hex: "#6366F1")),
        ("sky", "Sky", Color(hex: "#1DA1F2")),
        
        // Row 2 - Cool colors
        ("brown", "Brown", Color(hex: "#8B4513")),
        ("cyan", "Cyan", Color(hex: "#06B6D4")),
        ("teal", "Teal", Color(hex: "#14B8A6")),
        ("emerald", "Emerald", Color(hex: "#10B981")),
        ("green", "Green", Color(hex: "#22C55E")),
        ("lime", "Lime", Color(hex: "#84CC16")),
        
        // Row 3 - Warm/Neutral colors
        ("amber", "Amber", Color(hex: "#F59E0B")),
        ("orange", "Orange", Color(hex: "#F97316")),
        ("red", "Red Orange", Color(hex: "#FF6347")),
        ("tomato", "Tomato", Color(hex: "#FF4757")),
        ("navy", "Navy", Color(hex: "#1E3A5F")),
        ("slate", "Slate", Color(hex: "#334155"))
    ]
    
    // Main themes that actually change the app theme
    private let mainThemes = ["sky", "indigo", "emerald", "amber"]
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        VStack(spacing: 0) {
            // Header
            headerView(colors: colors)
            
            Divider()
                .padding(.top, theme.spacing.md)
            
            // Preview Circle
            previewCircle(colors: colors)
                .padding(.top, theme.spacing.xl)
            
            // Color Grid
            colorGrid(colors: colors)
                .padding(.top, theme.spacing.xl)
            
            Spacer()
            
            HStack {
                // Save Button
                PButton("Cancel") {
                    if let dismissAction = modalDismiss {
                        dismissAction.dismiss()
                    } else {
                        onDismiss()
                    }
                }
                .variant(.secondary)
                .fullWidth()
                
                // Save Button
                PButton("Save") {
                    if let dismissAction = modalDismiss {
                        dismissAction.dismiss()
                    } else {
                        onDismiss()
                    }
                }
                .variant(.primary)
                .fullWidth()
            }
            .padding(.top, theme.spacing.lg)
        }
        .padding(theme.spacing.lg)
        .frame(maxWidth: .infinity)
        .background(colors.card)
        .clipShape(RoundedRectangle(cornerRadius: theme.radius.xxl, style: .continuous))
        .shadow(
            color: Color.black.opacity(0.12),
            radius: 32,
            x: 0,
            y: -12
        )
    }
    
    // MARK: - Header View
    
    private func headerView(colors: ColorTokens) -> some View {
        HStack {
            Text("Choose Theme")
                .font(.system(size: theme.typography.sizes.xl, weight: .bold))
                .foregroundColor(colors.foreground)
            
            Spacer()
            
            Button {
                if let dismissAction = modalDismiss {
                    dismissAction.dismiss()
                } else {
                    onDismiss()
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(colors.mutedForeground)
                    .padding(10)
                    .background(
                        Circle()
                            .fill(colors.muted)
                    )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Preview Circle
    
    private func previewCircle(colors: ColorTokens) -> some View {
        let selectedColor = themeColors.first { $0.id == selectedTheme }?.color ?? colors.primary
        
        return ZStack {
            // Large preview circle
            Circle()
                .fill(selectedColor)
                .frame(width: 120, height: 120)
            
            // Theme icon
            Image(systemName: "paintpalette.fill")
                .font(.system(size: 44, weight: .medium))
                .foregroundColor(.white)
            
            // Edit badge
            Circle()
                .fill(colors.card)
                .frame(width: 36, height: 36)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                .overlay(
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(colors.mutedForeground)
                )
                .offset(x: 42, y: 42)
        }
    }
    
    // MARK: - Color Grid
    
    private func colorGrid(colors: ColorTokens) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: theme.spacing.md), count: 6)
        
        return LazyVGrid(columns: columns, spacing: theme.spacing.md) {
            ForEach(themeColors, id: \.id) { themeOption in
                colorButton(
                    id: themeOption.id,
                    color: themeOption.color,
                    isSelected: selectedTheme == themeOption.id,
                    colors: colors
                )
            }
        }
    }
    
    // MARK: - Color Button
    
    private func colorButton(
        id: String,
        color: Color,
        isSelected: Bool,
        colors: ColorTokens
    ) -> some View {
        Button {
            selectTheme(id)
        } label: {
            ZStack {
                // Outer ring (always present for layout stability)
                Circle()
                    .stroke(color.opacity(isSelected ? 0.3 : 0), lineWidth: 3)
                    .frame(width: 50, height: 50)
                
                // Main color circle
                Circle()
                    .fill(color)
                    .frame(width: 44, height: 44)
                
                // Inner selection ring
                Circle()
                    .stroke(colors.card, lineWidth: 3)
                    .frame(width: 38, height: 38)
                    .opacity(isSelected ? 1 : 0)
            }
            .frame(width: 50, height: 50) // Fixed frame to prevent layout shifts
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
    }
    
    // MARK: - Theme Selection
    
    private func selectTheme(_ themeId: String) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            selectedTheme = themeId
        }
        
        // Only show toast for main themes
        if mainThemes.contains(themeId) {
            toastManager.show("Theme changed to \(themeId.capitalized)", variant: .success)
        } else {
            toastManager.show("Color: \(themeId.capitalized)", variant: .info)
        }
        
        // Trigger haptic feedback
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        #endif
    }
}

// MARK: - Color Extension for Hex

extension Color {
    init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let red = Double((rgb & 0xFF0000) >> 16) / 255.0
        let green = Double((rgb & 0x00FF00) >> 8) / 255.0
        let blue = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue)
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.5)
            .ignoresSafeArea()
        
        VStack {
            Spacer()
            ThemePicker(onDismiss: {})
        }
    }
    .environmentObject(PToastManager())
    .prettyTheme(.sky)
}
