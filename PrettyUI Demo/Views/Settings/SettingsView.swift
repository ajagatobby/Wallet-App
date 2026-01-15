//
//  SettingsView.swift
//  PrettyUI Demo
//
//  Settings view showcasing PSidebar, PList, PTooltip, and PPopover.
//

import SwiftUI
import PrettyUI

struct SettingsView: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject var toastManager: PToastManager
    
    @State private var showSidebar = false
    @State private var showThemePicker = false
    @State private var showProfileEdit = false
    @State private var showFAQ = false
    @State private var showLogoutConfirm = false
    @State private var notificationsEnabled = true
    @State private var biometricsEnabled = false
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        ZStack {
            colors.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 10) {
                    // Header
                    headerView(colors: colors)
                    
                    // Profile Card
                    profileCard(colors: colors)
                    
                    // Account Section
                    accountSection(colors: colors)
                    
                    // Preferences Section
                    preferencesSection(colors: colors)
                    
                    // Support Section
                    supportSection(colors: colors)
                    
                    // Logout Button
                    logoutButton
                    
                    // Version Info
                    versionInfo(colors: colors)
                }
                .padding(.horizontal, theme.spacing.md)
                .padding(.vertical, theme.spacing.md)
            }
        }
        .pSidebar(isPresented: $showSidebar, position: .leading, style: .fullHeight) {
            sidebarContent(colors: colors)
        }
        .pModal(isPresented: $showThemePicker, position: .bottom, bottomPadding: 120) {
            ThemePicker(onDismiss: { showThemePicker = false })
                .frame(height: 500)
        }
        .pModal(isPresented: $showProfileEdit, position: .top, topPadding: 100) {
            ProfileEditView(onDismiss: { showProfileEdit = false })
        }
        .sheet(isPresented: $showFAQ) {
            FAQView()
        }
        .pModalAlert(
            isPresented: $showLogoutConfirm,
            position: .center,
            title: "Log Out",
            message: "Are you sure you want to log out of your account?",
            icon: "rectangle.portrait.and.arrow.right",
            variant: .destructive,
            primaryButton: .destructive("Log Out") {
                showLogoutConfirm = false
                toastManager.show("Logged out successfully", variant: .info)
            },
            secondaryButton: .cancel("Cancel") {
                showLogoutConfirm = false
            }
        )
        .ignoresSafeArea(.all)
    }
    
    // MARK: - Header View
    
    private func headerView(colors: ColorTokens) -> some View {
        HStack {
            PText("Settings")
                .style(.headline)
                .fontDesign(.rounded)
            
            Spacer()
            
            PIconButton("line.3.horizontal") {
                showSidebar = true
            }
            .variant(.ghost)
        }
        .padding(.top, theme.spacing.xxl)
    }
    
    // MARK: - Profile Card
    
    private func profileCard(colors: ColorTokens) -> some View {
        PCard(radius: .xl) {
            HStack(spacing: theme.spacing.md) {
                PAvatar(name: MockData.userProfile.avatarInitials)
                    .size(.lg)
                
                VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                    PText(MockData.userProfile.name)
                        .style(.bodyLarge)
                    
                    PText(MockData.userProfile.email)
                        .style(.caption)
                        .foregroundStyle(colors.mutedForeground)
                    
                    HStack(spacing: theme.spacing.xs) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption)
                            .foregroundStyle(colors.success)
                        
                        Text("Verified")
                            .font(.caption)
                            .foregroundStyle(colors.success)
                    }
                }
                
                Spacer()
                
                PIconButton("pencil") {
                    showProfileEdit = true
                }
                .variant(.secondary)
                .size(.sm)
            }
            .padding(theme.spacing.sm)
        }
        .pressable {
            showProfileEdit = true
        }
    }
    
    // MARK: - Account Section
    
    private func accountSection(colors: ColorTokens) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            sectionHeader("Account", colors: colors)
            
            PList(style: .insetGrouped) {
                PListItem("Profile", subtitle: "Manage your personal information", icon: "person.fill", iconColor: colors.primary)
                    .accessory(.chevron)
                    .onTap { showProfileEdit = true }
                
                PListItem("Security", subtitle: "Password and authentication", icon: "lock.fill", iconColor: colors.warning)
                    .accessory(.chevron)
                    .onTap { toastManager.show("Security settings", variant: .info) }
                
                PListToggleItem("Notifications", icon: "bell.fill", iconColor: colors.destructive, isOn: $notificationsEnabled)
            }
        }
    }
    
    // MARK: - Preferences Section
    
    private func preferencesSection(colors: ColorTokens) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            sectionHeader("Preferences", colors: colors)
            
            PList(style: .insetGrouped) {
                PListItem("Theme", subtitle: "Customize app appearance", icon: "paintpalette.fill", iconColor: colors.accent)
                    .accessory(.chevron)
                    .onTap { showThemePicker = true }
                
                PListItem("Language", subtitle: "English", icon: "globe", iconColor: colors.primary)
                    .accessory(.chevron)
                    .onTap { toastManager.show("Language picker coming soon", variant: .info) }
                
                PListItem("Currency", subtitle: "USD ($)", icon: "dollarsign.circle.fill", iconColor: colors.success)
                    .accessory(.chevron)
                    .onTap { toastManager.show("Currency picker coming soon", variant: .info) }
                
                PListToggleItem("Biometrics", icon: "faceid", iconColor: colors.primary, isOn: $biometricsEnabled)
            }
        }
    }
    
    // MARK: - Support Section
    
    private func supportSection(colors: ColorTokens) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            sectionHeader("Support", colors: colors)
            
            PList(style: .insetGrouped) {
                PListItem("FAQ", subtitle: "Frequently asked questions", icon: "questionmark.circle.fill", iconColor: colors.warning)
                    .accessory(.chevron)
                    .onTap { showFAQ = true }
                
                PListItem("Contact Us", subtitle: "Get help from our team", icon: "envelope.fill", iconColor: colors.primary)
                    .accessory(.chevron)
                    .onTap { toastManager.show("Contact form coming soon", variant: .info) }
                
                PListItem("About PrettyUI", subtitle: "Version 1.0.0", icon: "info.circle.fill", iconColor: colors.mutedForeground)
                    .accessory(.chevron)
                    .onTap { toastManager.show("PrettyUI Demo v1.0.0", variant: .info) }
            }
        }
    }
    
    // MARK: - Logout Button
    
    private var logoutButton: some View {
        PButton("Log Out") {
            showLogoutConfirm = true
        }
        .variant(.destructive)
        .icon("rectangle.portrait.and.arrow.right")
        .fullWidth()
    }
    
    // MARK: - Version Info
    
    private func versionInfo(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.xs) {
            PText("PrettyUI Demo")
                .style(.caption)
                .foregroundStyle(colors.mutedForeground)
            
            PText("Version 1.0.0 (Build 1)")
                .style(.small)
                .foregroundStyle(colors.mutedForeground.opacity(0.7))
        }
        .padding(.top, theme.spacing.md)
    }
    
    // MARK: - Sidebar Content
    
    private func sidebarContent(colors: ColorTokens) -> some View {
        PSidebarContent {
            PSidebarHeader(MockData.userProfile.name, subtitle: MockData.userProfile.email)
            
            PSidebarSection("Navigation") {
                PSidebarItem("Home", icon: "house.fill") {
                    showSidebar = false
                }
                
                PSidebarItem("Activity", icon: "clock.arrow.circlepath") {
                    showSidebar = false
                }
                
                PSidebarItem("Settings", icon: "gearshape.fill") {
                    showSidebar = false
                }
                .variant(.selected)
            }
            
            PSidebarSection("Quick Actions") {
                PSidebarItem("Send Money", icon: "arrow.up.right") {
                    showSidebar = false
                    toastManager.show("Send money action", variant: .info)
                }
                
                PSidebarItem("Receive", icon: "arrow.down.left") {
                    showSidebar = false
                    toastManager.show("Receive action", variant: .info)
                }
                
                PSidebarItem("Swap", icon: "arrow.triangle.2.circlepath") {
                    showSidebar = false
                    toastManager.show("Swap action", variant: .info)
                }
            }
            
            Spacer()
            
            PSidebarSection {
                PSidebarItem("Log Out", icon: "rectangle.portrait.and.arrow.right") {
                    showSidebar = false
                    showLogoutConfirm = true
                }
                .variant(.destructive)
            }
        }
    }
    
    // MARK: - Helper Views
    
    private func sectionHeader(_ title: String, colors: ColorTokens) -> some View {
        PText(title)
            .style(.caption)
            .foregroundStyle(colors.mutedForeground)
            .padding(.horizontal, theme.spacing.sm)
    }
}

#Preview {
    SettingsView()
        .environmentObject(PToastManager())
        .prettyTheme(.sky)
        .pPopoverRoot()
}
