//
//  MainTabView.swift
//  PrettyUI Demo
//
//  Main navigation view using PBottomTab for tab-based navigation.
//

import SwiftUI
import PrettyUI

struct MainTabView: View {
    @State private var selectedTab = "Home"
    @Environment(\.prettyTheme) private var theme
    
    var body: some View {
        PBottomTab(selection: $selectedTab) {
            VStack(spacing: 0) {
                PBottomTabPane {
                    PBottomTabContent("Home") {
                        HomeView()
                            .padding(.top, theme.spacing.xxl)
                    }
                    PBottomTabContent("Activity") {
                        ActivityView()
                            .padding(.top, theme.spacing.xxl)
                    }
                    PBottomTabContent("Settings") {
                        SettingsView()
                            .padding(.top, theme.spacing.xxl)
                    }
                }
                
                PBottomTabList {
                    PBottomTabTrigger("Home", icon: "house")
                    PBottomTabTrigger("Activity", icon: "clock.arrow.circlepath", activeIcon: "clock.badge.checkmark.fill")
                    PBottomTabTrigger("Settings", icon: "gearshape")
                }
            }
        }
        .style(.standard)
        .size(.md)
        .transition(.fade)
        .padding(.bottom)
        .ignoresSafeArea(.all)
    }
}

#Preview {
    MainTabView()
        .environmentObject(PToastManager())
        .prettyTheme(.sky)
}
