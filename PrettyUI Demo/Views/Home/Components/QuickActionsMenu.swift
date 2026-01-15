//
//  QuickActionsMenu.swift
//  PrettyUI Demo
//
//  Morphing FAB menu component showcasing PMorphingFAB with expandable actions.
//

import SwiftUI
import PrettyUI

@available(iOS 17.0, *)
struct QuickActionsMenu: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    
    @Binding var isExpanded: Bool
    
    let onSend: () -> Void
    let onReceive: () -> Void
    let onSwap: () -> Void
    let onBuy: () -> Void
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        PExpandableFAB(isExpanded: $isExpanded) {
            // FAB Icon
            Image(systemName: isExpanded ? "xmark" : "plus")
                .font(.title2.bold())
                .rotationEffect(.degrees(isExpanded ? 90 : 0))
        } menu: {
            // Menu Content
            VStack(spacing: theme.spacing.sm) {
                menuItem(icon: "arrow.up.right", title: "Send", color: colors.primary, colors: colors) {
                    isExpanded = false
                    onSend()
                }
                
                Divider()
                    .background(colors.border)
                
                menuItem(icon: "arrow.down.left", title: "Receive", color: colors.success, colors: colors) {
                    isExpanded = false
                    onReceive()
                }
                
                Divider()
                    .background(colors.border)
                
                menuItem(icon: "arrow.triangle.2.circlepath", title: "Swap", color: colors.accent, colors: colors) {
                    isExpanded = false
                    onSwap()
                }
                
                Divider()
                    .background(colors.border)
                
                menuItem(icon: "creditcard", title: "Buy", color: colors.warning, colors: colors) {
                    isExpanded = false
                    onBuy()
                }
            }
            .padding(theme.spacing.md)
        } detail: {
            // No detail view needed
            EmptyView()
        }
        .size(60)
    }
    
    @ViewBuilder
    private func menuItem(
        icon: String,
        title: String,
        color: Color,
        colors: ColorTokens,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: theme.spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.body.bold())
                        .foregroundStyle(color)
                }
                
                PText(title)
                    .style(.body)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(colors.mutedForeground)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    if #available(iOS 17.0, *) {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    QuickActionsMenu(
                        isExpanded: .constant(true),
                        onSend: {},
                        onReceive: {},
                        onSwap: {},
                        onBuy: {}
                    )
                    .padding()
                }
            }
        }
        .prettyTheme(.sky)
    }
}
