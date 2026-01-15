//
//  TransactionRow.swift
//  PrettyUI Demo
//
//  Transaction row component showcasing PCard with pressable states.
//

import SwiftUI
import PrettyUI

struct TransactionRow: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    
    let transaction: Transaction
    let onTap: () -> Void
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        PCard(radius: .md, shadow: .none) {
            HStack(spacing: theme.spacing.sm) {
                // Transaction Icon
                transactionIcon
                
                // Transaction Info
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: theme.spacing.xs) {
                        PText(transaction.counterparty)
                            .font(.subheadline.weight(.medium))
                        
                        if transaction.status == .pending {
                            statusBadge(colors: colors)
                        }
                    }
                    
                    HStack(spacing: theme.spacing.xxs) {
                        PText(transaction.type.rawValue)
                            .font(.caption2)
                            .foregroundStyle(colors.mutedForeground)
                        
                        PText("•")
                            .font(.caption2)
                            .foregroundStyle(colors.mutedForeground)
                        
                        PText(transaction.relativeDate)
                            .font(.caption2)
                            .foregroundStyle(colors.mutedForeground)
                    }
                }
                
                Spacer()
                
                // Amount
                VStack(alignment: .trailing, spacing: 2) {
                    PText(transaction.formattedAmount)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(amountColor(colors: colors))
                    
                    if transaction.status == .failed {
                        PText("Failed")
                            .font(.caption2)
                            .foregroundStyle(colors.destructive)
                    }
                }
            }
            .padding(.horizontal, theme.spacing.sm)
            .padding(.vertical, theme.spacing.xs)
        }
        .pressable {
            onTap()
        }
        .padding(.bottom, theme.spacing.xs)
    }
    
    // MARK: - Transaction Icon
    
    private var transactionIcon: some View {
        ZStack {
            Circle()
                .fill(transaction.type.color.opacity(0.12))
                .frame(width: 36, height: 36)
            
            Image(systemName: transaction.type.icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(transaction.type.color)
        }
    }
    
    // MARK: - Status Badge
    
    private func statusBadge(colors: ColorTokens) -> some View {
        PText("Pending")
            .font(.system(size: 9, weight: .semibold))
            .foregroundStyle(colors.warning)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(colors.warning.opacity(0.12))
            .clipShape(Capsule())
    }
    
    // MARK: - Amount Color
    
    private func amountColor(colors: ColorTokens) -> Color {
        switch transaction.status {
        case .failed:
            return colors.mutedForeground
        case .pending:
            return colors.foreground.opacity(0.7)
        case .completed:
            return transaction.type == .sent ? colors.destructive : colors.success
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        TransactionRow(
            transaction: MockData.transactions[0],
            onTap: {}
        )
        TransactionRow(
            transaction: MockData.transactions[3], // Pending
            onTap: {}
        )
        TransactionRow(
            transaction: MockData.transactions[4], // Failed
            onTap: {}
        )
    }
    .padding()
    .prettyTheme(.sky)
}
