//
//  HomeView.swift
//  PrettyUI Demo
//
//  Dashboard view showcasing PCard, PButton, PAvatar, PSpinner, PSkeleton, and PMorphingFAB.
//

import SwiftUI
import PrettyUI

struct HomeView: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject var toastManager: PToastManager
    
    @State private var selectedWallet: Wallet?
    @State private var isLoading = false
    @State private var showSendModal = false
    @State private var showReceiveModal = false
    @State private var showNotificationPopover = false
    @State private var fabExpanded = false
    @State private var animateContent = false
    
    private var totalBalance: Double {
        MockData.wallets.reduce(0) { $0 + $1.balance }
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        ZStack {
            // Gradient Background
            backgroundGradient(colors: colors)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header with Avatar
                    headerView(colors: colors)
                        .padding(.horizontal, 24)
                        .padding(.top, theme.spacing.xl)
                        .opacity(animateContent ? 1 : 0)
                        .offset(y: animateContent ? 0 : 20)
                    
                    // Hero Balance Section
                    heroBalanceSection(colors: colors)
                        .padding(.top, 36)
                        .opacity(animateContent ? 1 : 0)
                        .offset(y: animateContent ? 0 : 30)
                    
                    // Quick Actions
                    quickActionsGrid(colors: colors)
                        .padding(.horizontal, 24)
                        .padding(.top, 40)
                        .opacity(animateContent ? 1 : 0)
                        .offset(y: animateContent ? 0 : 40)
                    
                    // Wallets Section
                    walletsSection(colors: colors)
                        .padding(.top, 44)
                        .opacity(animateContent ? 1 : 0)
                        .offset(y: animateContent ? 0 : 50)
                    
                    // Recent Activity Preview
                    recentActivitySection(colors: colors)
                        .padding(.horizontal, 18)
                        .padding(.top, 44)
                        .opacity(animateContent ? 1 : 0)
                        .offset(y: animateContent ? 0 : 60)
                    
                    // Bottom spacing for tab bar
                    Spacer()
                        .frame(height: 50)
                }
            }
            .refreshable {
                await refreshData()
            }
            
          
        }
        
        .onAppear {
            if selectedWallet == nil {
                selectedWallet = MockData.wallets.first
            }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                animateContent = true
            }
        }
        .pModal(isPresented: $showSendModal) {
            sendMoneyModal(colors: colors)
        }
        .pModal(isPresented: $showReceiveModal) {
            receiveMoneyModal(colors: colors)
        }
    }
    
    // MARK: - Background Gradient
    
    private func backgroundGradient(colors: ColorTokens) -> some View {
        ZStack {
            colors.background
            
            // Subtle gradient overlay
            LinearGradient(
                colors: [
                    colors.primary.opacity(0.05),
                    colors.background,
                    colors.background
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Decorative blur circle
            Circle()
                .fill(colors.primary.opacity(0.08))
                .frame(width: 300, height: 300)
                .blur(radius: 100)
                .offset(x: -100, y: -200)
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Header View
    
    private func headerView(colors: ColorTokens) -> some View {
        HStack(alignment: .center) {
            HStack(spacing: 14) {
                PAvatar(MockData.userProfile.url)
                    .size(.md)
                    .pTooltipOnHover(
                        position: .bottom,
                        style: .dark,
                        delay: 0.3,
                        displayDuration: 3.0
                    ) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(MockData.userProfile.name)
                                .font(.system(size: 14, weight: .semibold))
                            Text("Tap to view profile")
                                .font(.system(size: 12))
                                .opacity(0.8)
                        }
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    PText(greeting)
                        .font(.subheadline)
                        .foregroundColor(colors.mutedForeground)
                    
                    PText(MockData.userProfile.name)
                        .font(.title3.bold())
                        .foregroundColor(colors.foreground)
                }
            }
            
            Spacer()
            
            // Notification Button with badge
            PIconButton("bell") {
                showNotificationPopover.toggle()
            }
            .variant(.outline)
            .pPopover(isPresented: $showNotificationPopover, position: .bottom, backdropOpacity: 0.15) {
                PPopoverMenu {
                    PPopoverMenuItem("Mark all as read", icon: "checkmark.circle") {
                        toastManager.show("All notifications marked as read", variant: .success)
                    }
                    PPopoverMenuItem("Notification settings", icon: "bell.badge") {
                        toastManager.show("Opening notification settings", variant: .info)
                    }
                    PPopoverMenuDivider()
                    PPopoverMenuItem("Mute notifications", icon: "bell.slash") {
                        toastManager.show("Notifications muted for 1 hour", variant: .info)
                    }
                    PPopoverMenuDivider()
                    PPopoverMenuItem("Clear all", icon: "trash", destructive: true) {
                        toastManager.show("All notifications cleared", variant: .success)
                    }
                }
            
                .frame(width: 220)
            }

        }
    }
    
    // MARK: - Hero Balance Section
    
    private func heroBalanceSection(colors: ColorTokens) -> some View {
        VStack(spacing: 12) {
            PText("Total Balance")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(colors.mutedForeground)
            
            if isLoading {
                PSkeleton(shape: .rectangle(.md))
                    .frame(width: 200, height: 48)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    PText("$")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .foregroundStyle(colors.mutedForeground)
                    
                    PText(formattedBalance)
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(colors.foreground)
                }
                .contentTransition(.numericText())
            }
            
            // Trend Badge
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.right")
                    .font(.caption.bold())
                    .foregroundColor(colors.success)
                    .fontDesign(.rounded)
                
                PText("+12.5% this month")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(colors.success)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(colors.success.opacity(0.12))
            .clipShape(Capsule())
            .padding(.top, 8)
        }
    }
    
    private var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: totalBalance)) ?? "0.00"
    }
    
    // MARK: - Quick Actions Grid
    
    private func quickActionsGrid(colors: ColorTokens) -> some View {
        HStack(spacing: 12) {
            quickActionButton(
                icon: "arrow.up.right",
                title: "Send",
                color: colors.primary,
                colors: colors
            ) {
                showSendModal = true
            }
            
            quickActionButton(
                icon: "arrow.down.left",
                title: "Receive",
                color: colors.success,
                colors: colors
            ) {
                showReceiveModal = true
            }
            
            quickActionButton(
                icon: "arrow.triangle.2.circlepath",
                title: "Swap",
                color: colors.accent,
                colors: colors
            ) {
                toastManager.show("Swap coming soon!", variant: .info)
            }
            
            quickActionButton(
                icon: "plus",
                title: "Buy",
                color: colors.warning,
                colors: colors
            ) {
                toastManager.show("Buy coming soon!", variant: .info)
            }
        }
    }
    
    private func quickActionButton(
        icon: String,
        title: String,
        color: Color,
        colors: ColorTokens,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 12) {
            PIconButton(icon) {
                action()
            }
            .frame(width: 60, height: 60)
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(color)
            .background(color.opacity(0.12))
            .clipShape(Circle())
            
            PText(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(colors.foreground)
                .fontDesign(.rounded)
        }
        .frame(maxWidth: .infinity)
        .pTapGesture {
            action()
        }
    }
    
    // MARK: - Wallets Section
    
    private func walletsSection(colors: ColorTokens) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                PText("My Wallets")
                    .font(.title3.bold())
                    .foregroundColor(colors.foreground)
                    .fontDesign(.rounded)
                
                Spacer()
                
                Button {
                    toastManager.show("All wallets view", variant: .info)
                } label: {
                    HStack(spacing: 4) {
                        PText("See All")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(colors.primary)
                        
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundColor(colors.primary)
                    }
                }
            }
            .padding(.horizontal, 24)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(MockData.wallets) { wallet in
                        WalletCard(
                            wallet: wallet,
                            isSelected: selectedWallet?.id == wallet.id,
                            onTap: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    selectedWallet = wallet
                                }
                            },
                            onCopyAddress: {
                                UIPasteboard.general.string = wallet.address
                                toastManager.show("Address copied!", variant: .success)
                            }
                        )
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
    
    // MARK: - Recent Activity Section
    
    private func recentActivitySection(colors: ColorTokens) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                PText("Recent Activity")
                    .font(.title3.bold())
                    .fontDesign(.rounded)
                    .foregroundStyle(colors.foreground)
                
                Spacer()
                
                Button {
                    toastManager.show("View all activity", variant: .info)
                } label: {
                    HStack(spacing: 4) {
                        Text("View All")
                            .font(.subheadline.weight(.medium))
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                    }
                    .foregroundStyle(colors.primary)
                }
            }
            
            VStack(spacing: 2) {
                ForEach(MockData.transactions.prefix(3)) { transaction in
                    recentActivityRow(transaction: transaction, colors: colors)
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 16)
            .background(colors.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.04), radius: 12, y: 4)
        }
    }
    
    private func recentActivityRow(transaction: Transaction, colors: ColorTokens) -> some View {
        PCard {
            HStack(spacing: 14) {
                PIconButton(transaction.type.icon)
                    .size(.md)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(transaction.type.color)
                    .background(transaction.type.color.opacity(0.12))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    PText(transaction.counterparty)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(colors.foreground)
                    
                    PText(transaction.relativeDate)
                        .font(.caption)
                        .foregroundStyle(colors.mutedForeground)
                }
                
                Spacer()
                
                PText(transaction.formattedAmount)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(transaction.type == .sent ? colors.destructive : colors.success)
            }
        }
        .variant(.standard)
        .padding(.vertical, 12)
    }
    
    // MARK: - Send Money Modal
    
    private func sendMoneyModal(colors: ColorTokens) -> some View {
        PModalContent("Send Money")
            .icon("arrow.up.right.circle")
            .description("Send funds to another wallet address")
            .actions {
                SendMoneyForm(
                    selectedWallet: selectedWallet,
                    onSend: { amount, address in
                        showSendModal = false
                        toastManager.show(
                            "Sent \(amount) to \(address.prefix(10))...",
                            variant: .success
                        )
                    },
                    onCancel: {
                        showSendModal = false
                    }
                )
            }
    }
    
    // MARK: - Receive Money Modal
    
    private func receiveMoneyModal(colors: ColorTokens) -> some View {
        PModalContent("Receive Money")
            .icon("arrow.down.left.circle")
            .description("Share your wallet address to receive funds")
            .actions {
                VStack(spacing: theme.spacing.md) {
                    if let wallet = selectedWallet {
                        PCard {
                            VStack(spacing: theme.spacing.sm) {
                                PText(wallet.name)
                                    .style(.bodyLarge)
                                
                                PText(wallet.address)
                                    .style(.caption)
                                    .foregroundStyle(colors.mutedForeground)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(theme.spacing.md)
                        }
                        .variant(.flat)
                        
                        VStack(spacing: theme.spacing.md) {
                            PButton("Copy Address") {
                                UIPasteboard.general.string = wallet.address
                                toastManager.show("Address copied!", variant: .success)
                            }
                            .icon("doc.on.doc")
                            .variant(.primary)
                            .fullWidth()
                            
                            PButton("Close") {
                                showReceiveModal = false
                            }
                            .variant(.secondary)
                            .fullWidth()
                        }
                    }
                    
                   
                }
            }
    }
    
    // MARK: - Helper Methods
    
    private func refreshData() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        isLoading = false
        toastManager.show("Data refreshed", variant: .success)
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Send Money Form

struct SendMoneyForm: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    
    let selectedWallet: Wallet?
    let onSend: (String, String) -> Void
    let onCancel: () -> Void
    
    @State private var amount = ""
    @State private var recipientAddress = ""
    @State private var amountError: String?
    @State private var addressError: String?
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        VStack(spacing: theme.spacing.md) {
            if let wallet = selectedWallet {
                PText("From: \(wallet.name)")
                    .style(.caption)
                    .foregroundStyle(colors.mutedForeground)
            }
            
            PTextField("Amount", text: $amount)
                .leadingIcon("dollarsign.circle")
                .keyboard(.decimalPad)
                .error(amountError)
            
            PTextField("Recipient Address", text: $recipientAddress)
                .leadingIcon("person.circle")
                .error(addressError)
            
            HStack(spacing: theme.spacing.sm) {
                PButton("Cancel") {
                    onCancel()
                }
                .variant(.secondary)
                .fullWidth()
                .size(.md)
                
                PButton("Send") {
                    validateAndSend()
                }
                .variant(.primary)
                .fullWidth()
                .size(.md)
            }
            .padding(.top, theme.spacing.xl)
        }
    }
    
    private func validateAndSend() {
        amountError = nil
        addressError = nil
        
        guard let amountValue = Double(amount), amountValue > 0 else {
            amountError = "Please enter a valid amount"
            return
        }
        
        guard recipientAddress.count >= 10 else {
            addressError = "Please enter a valid address"
            return
        }
        
        onSend(amount, recipientAddress)
    }
}

#Preview {
    HomeView()
        .environmentObject(PToastManager())
        .prettyTheme(.sky)
        .pPopoverRoot()
}
