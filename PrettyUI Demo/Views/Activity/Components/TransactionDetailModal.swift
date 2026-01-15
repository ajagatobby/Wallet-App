//
//  TransactionDetailModal.swift
//  PrettyUI Demo
//
//  Transaction detail modal content showcasing PModal content structure.
//

import SwiftUI
import PrettyUI

struct TransactionDetailModal: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    
    let transaction: Transaction
    let onDismiss: () -> Void
    let onCopyHash: () -> Void
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        PModalContent("Transaction Details")
            .icon(transaction.type.icon)
            .actions {
                VStack(spacing: theme.spacing.lg) {
                    // Amount Section
                    amountSection(colors: colors)
                    
                    Divider()
                        .background(colors.border)
                    
                    // Details Section
                    detailsSection(colors: colors)
                    
                    Divider()
                        .background(colors.border)
                    
                    // Transaction Hash
                    hashSection(colors: colors)
                    
                    // Action Buttons
                    actionButtons(colors: colors)
                }
            }
    }
    
    // MARK: - Amount Section
    
    private func amountSection(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.sm) {
            // Status Badge
            statusBadge
            
            // Amount
            Text(transaction.formattedAmount)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(amountColor(colors: colors))
            
            // Date
            Text(transaction.formattedDate)
                .font(.subheadline)
                .foregroundStyle(colors.mutedForeground)
        }
    }
    
    // MARK: - Status Badge
    
    private var statusBadge: some View {
        HStack(spacing: theme.spacing.xs) {
            Circle()
                .fill(transaction.status.color)
                .frame(width: 8, height: 8)
            
            Text(transaction.status.rawValue)
                .font(.caption.bold())
                .foregroundStyle(transaction.status.color)
        }
        .padding(.horizontal, theme.spacing.sm)
        .padding(.vertical, theme.spacing.xs)
        .background(transaction.status.color.opacity(0.15))
        .clipShape(Capsule())
    }
    
    // MARK: - Details Section
    
    private func detailsSection(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.md) {
            detailRow(label: "Type", value: transaction.type.rawValue, colors: colors)
            detailRow(label: "Counterparty", value: transaction.counterparty, colors: colors)
            detailRow(label: "Address", value: transaction.counterpartyAddress, colors: colors)
            detailRow(label: "Fee", value: "$\(String(format: "%.2f", transaction.fee))", colors: colors)
        }
    }
    
    private func detailRow(label: String, value: String, colors: ColorTokens) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(colors.mutedForeground)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundStyle(colors.foreground)
                .lineLimit(1)
        }
    }
    
    // MARK: - Hash Section
    
    private func hashSection(colors: ColorTokens) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            Text("Transaction Hash")
                .font(.caption)
                .foregroundStyle(colors.mutedForeground)
            
            HStack {
                Text(transaction.txHash)
                    .font(.caption.monospaced())
                    .foregroundStyle(colors.foreground)
                    .lineLimit(1)
                
                Spacer()
                
                PIconButton("doc.on.doc") {
                    onCopyHash()
                }
                .variant(.ghost)
                .size(.sm)
            }
            .padding(theme.spacing.sm)
            .background(colors.muted)
            .clipShape(RoundedRectangle(cornerRadius: theme.radius.md, style: .continuous))
        }
    }
    
    // MARK: - Action Buttons
    
    private func actionButtons(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.sm) {
            if transaction.status == .failed {
                PButton("Retry Transaction") {}
                    .icon("arrow.clockwise")
                    .variant(.primary)
                    .fullWidth()
            }
            
            PButton("View on Explorer") {}
                .icon("safari")
                .variant(.secondary)
                .fullWidth()
            
            PButton("Close") {
                onDismiss()
            }
            .variant(.ghost)
            .fullWidth()
        }
    }
    
    // MARK: - Computed Properties
    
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
    ZStack {
        Color.black.opacity(0.5)
            .ignoresSafeArea()
        
        TransactionDetailModal(
            transaction: MockData.transactions[0],
            onDismiss: {},
            onCopyHash: {}
        )
        .padding()
    }
    .prettyTheme(.sky)
}
