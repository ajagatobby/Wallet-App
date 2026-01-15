//
//  WalletCard.swift
//  PrettyUI Demo
//
//  Individual wallet card component showcasing PCard with pressable and selected states.
//

import SwiftUI
import PrettyUI

struct WalletCard: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    
    let wallet: Wallet
    let isSelected: Bool
    let onTap: () -> Void
    let onCopyAddress: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        VStack(alignment: .leading, spacing: 16) {
            // Header with icon and copy button
            HStack(alignment: .top) {
        
                    
                    PIconButton(wallet.icon)
                        .size(.lg)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(wallet.color)
                        .background(
                                LinearGradient(
                                    colors: [
                                        wallet.color.opacity(0.2),
                                        wallet.color.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        .clipShape(Circle())
                    
                
                
                Spacer()
                
                // Copy button
                PIconButton("doc.on.doc") {
                    onCopyAddress()
                }
                .size(.sm)
                .font(.caption.weight(.medium))
                .foregroundStyle(colors.mutedForeground)
                .background(colors.muted.opacity(0.8))
                .clipShape(Circle())
            }
            
            Spacer()
            
            // Wallet info
            VStack(alignment: .leading, spacing: 6) {
                PText(wallet.name)
                    .font(.headline)
                    .foregroundStyle(colors.foreground)
                
                PText(wallet.shortAddress)
                    .font(.caption)
                    .foregroundStyle(colors.mutedForeground)
            }
            
            // Balance with currency
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                if wallet.currency == "USD" {
                    PText("$")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(colors.mutedForeground)
                }
                
                PText(wallet.formattedBalance)
                    .font(.title2.bold())
                    .foregroundStyle(colors.foreground)
                
                if wallet.currency != "USD" {
                    PText(wallet.currency)
                        .font(.caption.bold())
                        .foregroundStyle(colors.mutedForeground)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(colors.muted)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(18)
        .frame(width: 180, height: 200)
        .background(
            ZStack {
                // Card background
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(colors.card)
                
                // Subtle gradient overlay for depth
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                wallet.color.opacity(isSelected ? 0.08 : 0.03),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Selection border
                if isSelected {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    wallet.color.opacity(0.8),
                                    wallet.color.opacity(0.4)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                }
            }
        )
        .shadow(
            color: isSelected ? wallet.color.opacity(0.2) : Color.black.opacity(0.06),
            radius: 12,
            y: 4
        )
        .pTapGesture {
            onTap()
        }
        
    }
    
}

#Preview {
    ScrollView(.horizontal) {
        HStack(spacing: 16) {
            WalletCard(
                wallet: MockData.wallets[0],
                isSelected: true,
                onTap: {},
                onCopyAddress: {}
            )
            
            WalletCard(
                wallet: MockData.wallets[1],
                isSelected: false,
                onTap: {},
                onCopyAddress: {}
            )
            
            if MockData.wallets.count > 2 {
                WalletCard(
                    wallet: MockData.wallets[2],
                    isSelected: false,
                    onTap: {},
                    onCopyAddress: {}
                )
            }
        }
        .padding(20)
    }
    .background(Color.gray.opacity(0.1))
    .prettyTheme(.sky)
}
