//
//  MockData.swift
//  PrettyUI Demo
//
//  Sample data models for the wallet demo app.
//

import SwiftUI

// MARK: - Wallet Model

struct Wallet: Identifiable, Equatable {
    let id: UUID
    let name: String
    let address: String
    let balance: Double
    let currency: String
    let icon: String
    let color: Color
    
    var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: balance)) ?? "\(balance)"
    }
    
    var shortAddress: String {
        guard address.count > 12 else { return address }
        let prefix = String(address.prefix(6))
        let suffix = String(address.suffix(4))
        return "\(prefix)...\(suffix)"
    }
}

// MARK: - Transaction Model

enum TransactionType: String, CaseIterable {
    case sent = "Sent"
    case received = "Received"
    case swap = "Swap"
    case buy = "Buy"
    
    var icon: String {
        switch self {
        case .sent: return "arrow.up.right"
        case .received: return "arrow.down.left"
        case .swap: return "arrow.triangle.2.circlepath"
        case .buy: return "creditcard"
        }
    }
    
    var color: Color {
        switch self {
        case .sent: return .red
        case .received: return .green
        case .swap: return .blue
        case .buy: return .purple
        }
    }
}

enum TransactionStatus: String, CaseIterable {
    case completed = "Completed"
    case pending = "Pending"
    case failed = "Failed"
    
    var color: Color {
        switch self {
        case .completed: return .green
        case .pending: return .orange
        case .failed: return .red
        }
    }
}

struct Transaction: Identifiable, Equatable {
    let id: UUID
    let type: TransactionType
    let amount: Double
    let currency: String
    let counterparty: String
    let counterpartyAddress: String
    let date: Date
    let status: TransactionStatus
    let fee: Double
    let txHash: String
    
    var formattedAmount: String {
        let prefix = type == .sent ? "-" : "+"
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 4
        let formatted = formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
        return "\(prefix)\(formatted) \(currency)"
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    var relativeDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - FAQ Item Model

struct FAQItem: Identifiable, Equatable {
    let id: UUID
    let question: String
    let answer: String
}

// MARK: - Sample Data

struct MockData {
    
    // MARK: - Sample Wallets
    
    static let wallets: [Wallet] = [
        Wallet(
            id: UUID(),
            name: "Main Wallet",
            address: "0x1234567890abcdef1234567890abcdef12345678",
            balance: 12453.67,
            currency: "USD",
            icon: "wallet.pass",
            color: .blue
        ),
        Wallet(
            id: UUID(),
            name: "Savings",
            address: "0xabcdef1234567890abcdef1234567890abcdef12",
            balance: 45231.89,
            currency: "USD",
            icon: "banknote",
            color: .green
        ),
        Wallet(
            id: UUID(),
            name: "Trading",
            address: "0x7890abcdef1234567890abcdef1234567890abcd",
            balance: 8754.32,
            currency: "USD",
            icon: "chart.line.uptrend.xyaxis",
            color: .purple
        ),
        Wallet(
            id: UUID(),
            name: "ETH Wallet",
            address: "0xdef1234567890abcdef1234567890abcdef123456",
            balance: 3.2547,
            currency: "ETH",
            icon: "bitcoinsign.circle",
            color: .indigo
        )
    ]
    
    // MARK: - Sample Transactions
    
    static let transactions: [Transaction] = {
        let now = Date()
        let calendar = Calendar.current
        
        return [
            Transaction(
                id: UUID(),
                type: .received,
                amount: 500.00,
                currency: "USD",
                counterparty: "Alice Smith",
                counterpartyAddress: "0xabc123...def456",
                date: calendar.date(byAdding: .minute, value: -15, to: now)!,
                status: .completed,
                fee: 0.50,
                txHash: "0x1a2b3c4d5e6f7890..."
            ),
            Transaction(
                id: UUID(),
                type: .sent,
                amount: 125.50,
                currency: "USD",
                counterparty: "Bob Johnson",
                counterpartyAddress: "0xdef789...abc123",
                date: calendar.date(byAdding: .hour, value: -2, to: now)!,
                status: .completed,
                fee: 0.25,
                txHash: "0x2b3c4d5e6f7890ab..."
            ),
            Transaction(
                id: UUID(),
                type: .swap,
                amount: 0.5,
                currency: "ETH",
                counterparty: "Uniswap",
                counterpartyAddress: "0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D",
                date: calendar.date(byAdding: .hour, value: -5, to: now)!,
                status: .completed,
                fee: 12.50,
                txHash: "0x3c4d5e6f7890abcd..."
            ),
            Transaction(
                id: UUID(),
                type: .buy,
                amount: 1000.00,
                currency: "USD",
                counterparty: "Bank Transfer",
                counterpartyAddress: "Chase Bank ****4521",
                date: calendar.date(byAdding: .day, value: -1, to: now)!,
                status: .pending,
                fee: 2.99,
                txHash: "0x4d5e6f7890abcdef..."
            ),
            Transaction(
                id: UUID(),
                type: .sent,
                amount: 75.00,
                currency: "USD",
                counterparty: "Charlie Davis",
                counterpartyAddress: "0x456789...012345",
                date: calendar.date(byAdding: .day, value: -1, to: now)!,
                status: .failed,
                fee: 0.15,
                txHash: "0x5e6f7890abcdef12..."
            ),
            Transaction(
                id: UUID(),
                type: .received,
                amount: 2500.00,
                currency: "USD",
                counterparty: "Payroll Inc.",
                counterpartyAddress: "0x789abc...def012",
                date: calendar.date(byAdding: .day, value: -2, to: now)!,
                status: .completed,
                fee: 1.00,
                txHash: "0x6f7890abcdef1234..."
            ),
            Transaction(
                id: UUID(),
                type: .swap,
                amount: 200.00,
                currency: "USD",
                counterparty: "1inch",
                counterpartyAddress: "0x1111111254fb6c44bAC0beD2854e76F90643097d",
                date: calendar.date(byAdding: .day, value: -3, to: now)!,
                status: .completed,
                fee: 8.75,
                txHash: "0x7890abcdef123456..."
            ),
            Transaction(
                id: UUID(),
                type: .received,
                amount: 50.00,
                currency: "USD",
                counterparty: "Diana Wilson",
                counterpartyAddress: "0xabc012...345def",
                date: calendar.date(byAdding: .day, value: -4, to: now)!,
                status: .completed,
                fee: 0.10,
                txHash: "0x890abcdef1234567..."
            ),
            Transaction(
                id: UUID(),
                type: .sent,
                amount: 320.00,
                currency: "USD",
                counterparty: "Electric Company",
                counterpartyAddress: "0xdef345...678abc",
                date: calendar.date(byAdding: .day, value: -5, to: now)!,
                status: .completed,
                fee: 0.50,
                txHash: "0x90abcdef12345678..."
            ),
            Transaction(
                id: UUID(),
                type: .buy,
                amount: 500.00,
                currency: "USD",
                counterparty: "Apple Pay",
                counterpartyAddress: "Apple Card ****7890",
                date: calendar.date(byAdding: .day, value: -6, to: now)!,
                status: .completed,
                fee: 1.49,
                txHash: "0x0abcdef123456789..."
            ),
            Transaction(
                id: UUID(),
                type: .received,
                amount: 1.25,
                currency: "ETH",
                counterparty: "Mining Rewards",
                counterpartyAddress: "0x012def...456abc",
                date: calendar.date(byAdding: .day, value: -7, to: now)!,
                status: .completed,
                fee: 0.002,
                txHash: "0xabcdef0123456789..."
            ),
            Transaction(
                id: UUID(),
                type: .sent,
                amount: 89.99,
                currency: "USD",
                counterparty: "Netflix",
                counterpartyAddress: "0x345abc...789def",
                date: calendar.date(byAdding: .day, value: -8, to: now)!,
                status: .completed,
                fee: 0.20,
                txHash: "0xbcdef01234567890..."
            )
        ]
    }()
    
    // MARK: - FAQ Items
    
    static let faqItems: [FAQItem] = [
        FAQItem(
            id: UUID(),
            question: "What is PrettyUI?",
            answer: "PrettyUI is a beautiful, customizable SwiftUI component library with a modern design system. It provides 20+ ready-to-use components including buttons, cards, text fields, modals, and more, all designed with accessibility and theming in mind."
        ),
        FAQItem(
            id: UUID(),
            question: "How do I apply a theme?",
            answer: "Apply a theme at the root of your app using the .prettyTheme() modifier. Built-in themes include .sky, .indigo, .emerald, and .amber. You can also create custom themes by extending PrettyTheme with your own colors, typography, and spacing tokens."
        ),
        FAQItem(
            id: UUID(),
            question: "Is PrettyUI compatible with iOS, macOS, and other platforms?",
            answer: "Yes! PrettyUI supports iOS 16+, macOS 13+, tvOS 16+, and watchOS 9+. Some components like PMorphingFAB require iOS 17+ due to advanced animation APIs. The library automatically adapts to each platform's conventions."
        ),
        FAQItem(
            id: UUID(),
            question: "How do I customize component styles?",
            answer: "All components use a fluent modifier API for customization. For example, PButton supports .variant(), .size(), .icon(), .loading(), and .fullWidth() modifiers. You can also provide custom colors and styling through the theme system."
        ),
        FAQItem(
            id: UUID(),
            question: "Does PrettyUI support dark mode?",
            answer: "Absolutely! All components automatically adapt to the system color scheme. Each theme includes both light and dark color palettes that are carefully designed for proper contrast and accessibility in both modes."
        ),
        FAQItem(
            id: UUID(),
            question: "How do I show toast notifications?",
            answer: "Use PToastManager to show toasts. Create a @StateObject in your root view, apply .pToastRoot(), then call toastManager.show(\"Message\", variant: .success) from anywhere in your app. Toasts support info, success, warning, and error variants."
        ),
        FAQItem(
            id: UUID(),
            question: "Can I use custom fonts?",
            answer: "Yes! The TypographyTokens in your theme configuration support custom font families. Set fontFamily: .custom(\"Your Font Name\") in your theme, and all PText components will automatically use your custom typography."
        ),
        FAQItem(
            id: UUID(),
            question: "Is PrettyUI open source?",
            answer: "Yes, PrettyUI is released under the MIT License. You can use it freely in personal and commercial projects. Contributions are welcome on GitHub!"
        )
    ]
    
    // MARK: - User Profile
    
    static let userProfile = UserProfile(
        name: "Ajaga Tobi",
        email: "john.doe@example.com",
        avatarInitials: "AJ",
        memberSince: "January 2024",
        url: "https://pbs.twimg.com/profile_images/1966568729887522816/Q2D6vARj_400x400.jpg"
    )
}

// MARK: - User Profile Model

struct UserProfile: Equatable {
    var name: String
    var email: String
    let avatarInitials: String
    let memberSince: String
    let url: String
}

