//
//  BalanceCard.swift
//  PrettyUI Demo
//
//  Total balance card component showcasing PCard, PSkeleton, and loading states.
//

import SwiftUI
import PrettyUI

struct BalanceCard: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    
    let balance: Double
    let currency: String
    let isLoading: Bool
    
    @State private var isBalanceHidden = false
    
    private var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: balance)) ?? "$0.00"
    }
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        PCard(radius: .xxl, shadow: .lg) {
            VStack(spacing: theme.spacing.lg) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                        PText("Total Balance")
                            .style(.caption)
                            .foregroundStyle(colors.mutedForeground)
                        
                        if isLoading {
                            PSkeleton(shape: .rectangle(.sm))
                                .frame(height: 32)
                                .frame(maxWidth: 180)
                        } else {
                            HStack(alignment: .center, spacing: theme.spacing.sm) {
                                if isBalanceHidden {
                                    Text("••••••")
                                        .font(.system(size: 32, weight: .bold, design: .rounded))
                                        .foregroundStyle(colors.foreground)
                                } else {
                                    Text(formattedBalance)
                                        .font(.system(size: 32, weight: .bold, design: .rounded))
                                        .foregroundStyle(colors.foreground)
                                }
                                
                                PIconButton(isBalanceHidden ? "eye.slash" : "eye") {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        isBalanceHidden.toggle()
                                    }
                                }
                                .variant(.ghost)
                                .size(.sm)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Trend Indicator
                    trendIndicator(colors: colors)
                }
                
                // Stats Row
                if !isLoading {
                    statsRow(colors: colors)
                }
            }
            .padding(theme.spacing.lg)
        }
        .variant(.elevated)
    }
    
    // MARK: - Trend Indicator
    
    private func trendIndicator(colors: ColorTokens) -> some View {
        VStack(alignment: .trailing, spacing: theme.spacing.xxs) {
            HStack(spacing: theme.spacing.xxs) {
                Image(systemName: "arrow.up.right")
                    .font(.caption.bold())
                
                Text("+12.5%")
                    .font(.subheadline.bold())
            }
            .foregroundStyle(colors.success)
            
            Text("This month")
                .font(.caption)
                .foregroundStyle(colors.mutedForeground)
        }
        .padding(.horizontal, theme.spacing.sm)
        .padding(.vertical, theme.spacing.sm)
        .background(colors.success.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: theme.radius.lg, style: .continuous))
    }
    
    // MARK: - Stats Row
    
    private func statsRow(colors: ColorTokens) -> some View {
        HStack(spacing: theme.spacing.lg) {
            statItem(
                title: "Income",
                value: "$2,450.00",
                icon: "arrow.down.left",
                color: colors.success,
                colors: colors
            )
            
            Divider()
                .frame(height: 40)
            
            statItem(
                title: "Expenses",
                value: "$1,250.00",
                icon: "arrow.up.right",
                color: colors.destructive,
                colors: colors
            )
        }
    }
    
    private func statItem(title: String, value: String, icon: String, color: Color, colors: ColorTokens) -> some View {
        HStack(spacing: theme.spacing.sm) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .font(.caption.bold())
                    .foregroundStyle(color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(colors.mutedForeground)
                
                Text(isBalanceHidden ? "••••" : value)
                    .font(.subheadline.bold())
                    .foregroundStyle(colors.foreground)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: 20) {
        BalanceCard(balance: 12450.50, currency: "USD", isLoading: false)
        BalanceCard(balance: 12450.50, currency: "USD", isLoading: true)
    }
    .padding()
    .prettyTheme(.sky)
}
