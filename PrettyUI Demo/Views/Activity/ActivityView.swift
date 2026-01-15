//
//  ActivityView.swift
//  PrettyUI Demo
//
//  Transaction history view showcasing PTopTab, PList, PAlert, PModal, and PSpinner.
//

import SwiftUI
import PrettyUI

struct ActivityView: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject var toastManager: PToastManager
    
    @State private var selectedTab = "All"
    @State private var selectedTransaction: Transaction?
    @State private var isLoading = false
    @State private var useSkeletonLoader = true
    
    private var filteredTransactions: [Transaction] {
        switch selectedTab {
        case "Sent":
            return MockData.transactions.filter { $0.type == .sent }
        case "Received":
            return MockData.transactions.filter { $0.type == .received }
        case "Pending":
            return MockData.transactions.filter { $0.status == .pending }
        default:
            return MockData.transactions
        }
    }
    
    private var pendingCount: Int {
        MockData.transactions.filter { $0.status == .pending }.count
    }
    
    private var failedCount: Int {
        MockData.transactions.filter { $0.status == .failed }.count
    }
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        ZStack {
            colors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView(colors: colors)
                    .padding(.horizontal, theme.spacing.md)
                    .padding(.bottom, theme.spacing.md)
                
                // Tab Filter
                PTopTab(selection: $selectedTab) {
                    PTopTabList {
                        PTopTabTrigger("All")
                        PTopTabTrigger("Sent")
                        PTopTabTrigger("Received")
                    }
                }
                .style(.pills)
                .padding(.horizontal, theme.spacing.md)
                
                // Transaction List
                if isLoading {
                    loadingView
                } else if filteredTransactions.isEmpty {
                    emptyStateView(colors: colors)
                } else {
                    transactionList
                }
            }
        }
        .pModal(isPresented: Binding(
            get: { selectedTransaction != nil },
            set: { if !$0 { selectedTransaction = nil } }
        )) {
            if let transaction = selectedTransaction {
                TransactionDetailModal(
                    transaction: transaction,
                    onDismiss: { selectedTransaction = nil },
                    onCopyHash: {
                        UIPasteboard.general.string = transaction.txHash
                        toastManager.show("Transaction hash copied!", variant: .success)
                    }
                )
            }
        }
        .onAppear {
            simulateInitialLoad()
        }
    }
    
    // MARK: - Header View
    
    private func headerView(colors: ColorTokens) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                HStack(spacing: theme.spacing.sm) {
                    PText("Activity")
                        .style(.headline)
                        .fontDesign(.rounded)
                    
                    Spacer()
                    // Loader type toggle button
                    
                    PIconButton(useSkeletonLoader ? "list.bullet.rectangle.fill" : "arrow.triangle.2.circlepath")
                    {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            useSkeletonLoader.toggle()
                        }
                    }
                    
                }
                
                PText("\(MockData.transactions.count) transactions")
                    .style(.caption)
                    .foregroundColor(colors.mutedForeground)
                    .fontDesign(.rounded)
            }
        }
    }
    
    // MARK: - Alerts Section
    
    private func alertsSection(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.sm) {
            if pendingCount > 0 && (selectedTab == "All" || selectedTab == "Pending") {
                PAlert("\(pendingCount) pending transaction\(pendingCount > 1 ? "s" : "")", variant: .warning)
                    .description("Waiting for network confirmation")
                    .icon("clock.fill")
                    .style(.compact)
            }
            
            if failedCount > 0 && selectedTab == "All" {
                PAlert("\(failedCount) failed transaction\(failedCount > 1 ? "s" : "")", variant: .error)
                    .description("Tap to view details and retry")
                    .icon("exclamationmark.triangle.fill")
                    .style(.compact)
                    .dismissible()
            }
        }
    }
    
    // MARK: - Transaction List
    
    private var transactionList: some View {
        ScrollView {
            LazyVStack(spacing: theme.spacing.sm) {
                ForEach(filteredTransactions) { transaction in
                    TransactionRow(
                        transaction: transaction,
                        onTap: {
                            selectedTransaction = transaction
                        }
                    )
                }
            }
            .padding(.horizontal, theme.spacing.md)
            .padding(.top, theme.spacing.md)
        }
        .refreshable {
            await refreshTransactions()
        }
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        Group {
            if useSkeletonLoader {
                skeletonLoadingView
            } else {
                spinnerLoadingView
            }
        }
    }
    
    // MARK: - Spinner Loading View
    
    private var spinnerLoadingView: some View {
        VStack(spacing: theme.spacing.lg) {
            Spacer()
            
            PSpinner()
                .size(.lg)
                .style(.orbit)
                .label("Loading transactions...")
            
            Spacer()
        }
    }
    
    // MARK: - Skeleton Loading View
    
    private var skeletonLoadingView: some View {
        let colors = theme.colors(for: colorScheme)
        
        return ScrollView {
            LazyVStack(spacing: theme.spacing.sm) {
                ForEach(0..<6, id: \.self) { _ in
                    transactionSkeletonRow(colors: colors)
                }
            }
            .padding(.horizontal, theme.spacing.md)
            .padding(.top, theme.spacing.md)
        }
    }
    
    // MARK: - Transaction Skeleton Row
    
    private func transactionSkeletonRow(colors: ColorTokens) -> some View {
        PCard(radius: .md, shadow: .none) {
            HStack(spacing: theme.spacing.sm) {
                // Transaction Icon Skeleton
                PSkeletonView(shape: .circle)
                    .frame(width: 36, height: 36)
                
                // Transaction Info Skeleton
                VStack(alignment: .leading, spacing: 4) {
                    PSkeletonView(shape: .rectangle(.sm))
                        .frame(width: 100, height: 14)
                    
                    PSkeletonView(shape: .rectangle(.sm))
                        .frame(width: 70, height: 10)
                }
                
                Spacer()
                
                // Amount Skeleton
                VStack(alignment: .trailing, spacing: 4) {
                    PSkeletonView(shape: .rectangle(.sm))
                        .frame(width: 60, height: 14)
                    
                    PSkeletonView(shape: .rectangle(.sm))
                        .frame(width: 40, height: 10)
                }
            }
            .padding(.horizontal, theme.spacing.sm)
            .padding(.vertical, theme.spacing.xs)
        }
        .padding(.bottom, theme.spacing.xs)
    }
    
    // MARK: - Empty State
    
    private func emptyStateView(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.md) {
            Spacer()
            
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(colors.mutedForeground)
            
            PText("No transactions found")
                .style(.title)
            
            PText("Transactions matching your filter will appear here")
                .style(.body)
                .foregroundStyle(colors.mutedForeground)
                .multilineTextAlignment(.center)
            
            Spacer()
        }
        .padding(theme.spacing.xl)
    }
    
    // MARK: - Helper Methods
    
    private func simulateInitialLoad() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isLoading = false
        }
    }
    
    private func refreshTransactions() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        isLoading = false
        toastManager.show("Transactions updated", variant: .success)
    }
}

#Preview {
    ActivityView()
        .environmentObject(PToastManager())
        .prettyTheme(.sky)
}
