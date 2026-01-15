//
//  ProfileEditView.swift
//  PrettyUI Demo
//
//  Profile editing view showcasing PTextField with validation.
//

import SwiftUI
import PrettyUI

struct ProfileEditView: View {
    @Environment(\.prettyTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject var toastManager: PToastManager
    
    let onDismiss: () -> Void
    
    @State private var name: String = MockData.userProfile.name
    @State private var email: String = MockData.userProfile.email
    @State private var phone: String = ""
    @State private var bio: String = ""
    
    @State private var nameError: String?
    @State private var emailError: String?
    @State private var isSaving = false
    
    var body: some View {
        let colors = theme.colors(for: colorScheme)
        
        PModalContent("Edit Profile")
            .icon("person.crop.circle")
            .description("Update your personal information")
            .actions {
                VStack(spacing: theme.spacing.lg) {
                    // Avatar Section
                    avatarSection(colors: colors)
                    
                    // Form Fields
                    formFields
                    
                    // Action Buttons
                    actionButtons
                }
            }
            .prettyTheme(.emerald)
    }
    
    // MARK: - Avatar Section
    
    private func avatarSection(colors: ColorTokens) -> some View {
        VStack(spacing: theme.spacing.sm) {
            PAvatar(name: "User")
                .size(.xl)
                .iconBadge("camera.fill", position: .bottomTrailing, backgroundColor: .black, size: 28)
            
            PButton("Change Photo") {
                toastManager.show("Photo picker coming soon", variant: .info)
            }
            .variant(.ghost)
            .size(.sm)
        }
    }
    
    // MARK: - Form Fields
    
    private var formFields: some View {
        VStack(spacing: theme.spacing.md) {
            PTextField("Full Name", text: $name)
                .leadingIcon("person")
                .error(nameError)
                .onChange(of: name) { _ in
                    nameError = nil
                }
            
            PTextField("Email Address", text: $email)
                .leadingIcon("envelope")
                .keyboard(.emailAddress)
                .error(emailError)
                .onChange(of: email) { _ in
                    emailError = nil
                }
        }
    }
    
    // MARK: - Action Buttons
    
    private var actionButtons: some View {
        VStack(spacing: theme.spacing.sm) {
            PButton("Save Changes") {
                saveProfile()
            }
            .variant(.primary)
            .size(.md)
            .loading(isSaving)
            .spinnerSize(.sm)
            .spinnerStyle(.track)
            .fullWidth()

        }
    }
    
    // MARK: - Validation & Save
    
    private func saveProfile() {
        // Reset errors
        nameError = nil
        emailError = nil
        
        // Validate name
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            nameError = "Name is required"
            return
        }
        
        // Validate email
        guard isValidEmail(email) else {
            emailError = "Please enter a valid email address"
            return
        }
        
        // Simulate save
        isSaving = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isSaving = false
            toastManager.show("Profile updated successfully!", variant: .success)
            onDismiss()
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.5)
            .ignoresSafeArea()
        
        ProfileEditView(onDismiss: {})
            .padding()
    }
    .environmentObject(PToastManager())
    .prettyTheme(.sky)
}
