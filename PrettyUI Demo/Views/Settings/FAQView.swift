//
//  FAQView.swift
//  PrettyUI Demo
//
//  FAQ view showcasing PAccordion with collapsible sections.
//

import SwiftUI
import PrettyUI

struct FAQView: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchQuery = ""
    
    private var filteredFAQs: [FAQItem] {
        if searchQuery.isEmpty {
            return MockData.faqItems
        }
        return MockData.faqItems.filter {
            $0.question.localizedCaseInsensitiveContains(searchQuery) ||
            $0.answer.localizedCaseInsensitiveContains(searchQuery)
        }
    }
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        NavigationStack {
            ZStack {
                colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: theme.spacing.lg) {
                        // Search Field
                        searchField
                        
                        // Info Card
                        infoCard
                        
                        // FAQ Accordion
                        if filteredFAQs.isEmpty {
                            emptyState(colors: colors)
                        } else {
                            faqAccordion(colors: colors)
                        }
                        
                        // Contact Support Card
                        contactCard(colors: colors)
                    }
                    .padding(.horizontal, theme.spacing.md)
                    .padding(.vertical, theme.spacing.md)
                }
            }
            .navigationTitle("FAQ")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(theme.colors(for: colorScheme).primary)
                }
            }
        }
    }
    
    // MARK: - Search Field
    
    private var searchField: some View {
        PTextField("Search questions...", text: $searchQuery)
            .leadingIcon("magnifyingglass")
    }
    
    // MARK: - Info Card
    
    private var infoCard: some View {
        PAlert("Find answers to common questions", variant: .info)
            .description("Browse our FAQ or search for specific topics")
            .icon("lightbulb.fill")
            .style(.standard)
    }
    
    // MARK: - FAQ Accordion
    
    private func faqAccordion(colors: ColorTokens) -> some View {
        PAccordion {
            ForEach(filteredFAQs) { item in
                PAccordionItem(item.question) {
                    VStack(alignment: .leading, spacing: theme.spacing.md) {
                        Text(item.answer)
                            .font(.body)
                            .foregroundStyle(colors.foreground)
                            .lineSpacing(4)
                        
                        // Helpful feedback
                        helpfulFeedback(colors: colors)
                    }
                    .padding(.top, theme.spacing.sm)
                }
            }
        }
        .expansionMode(.single)
        .variant(.separated)
    }
    
    // MARK: - Helpful Feedback
    
    private func helpfulFeedback(colors: ColorTokens) -> some View {
        HStack(spacing: theme.spacing.md) {
            Text("Was this helpful?")
                .font(.caption)
                .foregroundStyle(colors.mutedForeground)
            
            Spacer()
            
            HStack(spacing: theme.spacing.sm) {
                Button {
                    // Handle feedback
                } label: {
                    HStack(spacing: theme.spacing.xxs) {
                        Image(systemName: "hand.thumbsup")
                        Text("Yes")
                    }
                    .font(.caption)
                    .foregroundStyle(colors.success)
                    .padding(.horizontal, theme.spacing.sm)
                    .padding(.vertical, theme.spacing.xs)
                    .background(colors.success.opacity(0.1))
                    .clipShape(Capsule())
                }
                
                Button {
                    // Handle feedback
                } label: {
                    HStack(spacing: theme.spacing.xxs) {
                        Image(systemName: "hand.thumbsdown")
                        Text("No")
                    }
                    .font(.caption)
                    .foregroundStyle(colors.destructive)
                    .padding(.horizontal, theme.spacing.sm)
                    .padding(.vertical, theme.spacing.xs)
                    .background(colors.destructive.opacity(0.1))
                    .clipShape(Capsule())
                }
            }
        }
        .padding(.top, theme.spacing.sm)
    }
    
    // MARK: - Empty State
    
    private func emptyState(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.md) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(colors.mutedForeground)
            
            PText("No results found")
                .style(.title)
            
            PText("Try searching with different keywords")
                .style(.body)
                .foregroundStyle(colors.mutedForeground)
        }
        .padding(.vertical, theme.spacing.xxl)
    }
    
    // MARK: - Contact Card
    
    private func contactCard(colors: ColorTokens) -> some View {
        PCard(radius: .xl) {
            VStack(spacing: theme.spacing.md) {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(colors.primary)
                
                PText("Still need help?")
                    .style(.bodyLarge)
                
                PText("Our support team is here to assist you")
                    .style(.caption)
                    .foregroundStyle(colors.mutedForeground)
                    .multilineTextAlignment(.center)
                
                PButton("Contact Support") {
                    // Open contact form
                }
                .icon("envelope.fill")
                .variant(.primary)
                .fullWidth()
            }
            .padding(theme.spacing.lg)
        }
    }
}

#Preview {
    FAQView()
        .prettyTheme(.sky)
}
