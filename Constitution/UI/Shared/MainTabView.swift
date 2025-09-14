//
//  MainTabView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // TEMPORARILY HIDDEN - Home Tab
            // HomeView()
            //     .tabItem {
            //         Image(systemName: selectedTab == 0 ? "house.fill" : "house")
            //         Text("Home")
            //     }
            //     .tag(0)
            
            // Explore Tab (Constitution) - Now primary tab
            ConstitutionExplorerView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "doc.text.fill" : "doc.text")
                    Text("Explore")
                }
                .tag(0)
            
            // Timeline Tab
            TimelineView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "clock.fill" : "clock")
                    Text("Timeline")
                }
                .tag(1)
            
            // Settings Tab (replaces Profile for launch)
            SettingsView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "gearshape.fill" : "gearshape")
                    Text("Settings")
                }
                .tag(2)
            
            // HIDDEN FOR LAUNCH - Will be enabled later
            // Learn Tab - Coming Soon
            // LearnView()
            //     .tabItem {
            //         Image(systemName: selectedTab == 1 ? "book.fill" : "book")
            //         Text("Learn")
            //     }
            //     .tag(1)
        }
        .modifier(TabViewStyleModifier())
        .accentColor(.constitutionBlue)
        .onAppear {
            configureTabBarAppearance()
        }
    }
    
    
    private func configureTabBarAppearance() {
        // Force tab bar to appear on all devices
        UITabBar.appearance().isHidden = false
        
        // Customize tab bar appearance
        let appearance = UITabBarAppearance()
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            // Enhanced iPad tab bar - more elegant but still bottom-positioned
            appearance.configureWithTransparentBackground()
            appearance.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.95)
            
            // Add subtle border for iPad
            appearance.shadowColor = UIColor.separator.withAlphaComponent(0.3)
            
            // Larger text for iPad
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color.constitutionBlue),
                .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
            ]
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.secondaryLabel,
                .font: UIFont.systemFont(ofSize: 12, weight: .regular)
            ]
        } else {
            // Standard iPhone appearance
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.systemBackground
            
            // Standard iPhone text size
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color.constitutionBlue),
                .font: UIFont.systemFont(ofSize: 10, weight: .semibold)
            ]
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.secondaryLabel,
                .font: UIFont.systemFont(ofSize: 10, weight: .regular)
            ]
        }
        
        // Icon colors (same for both devices)
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.constitutionBlue)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    MainTabView()
}

struct TabViewStyleModifier: ViewModifier {
    func body(content: Content) -> some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            // Custom iPad layout that preserves direct content access
            iPadTabLayout(content: content)
        } else {
            // Traditional tab bar for iPhone
            content.tabViewStyle(DefaultTabViewStyle())
        }
    }
    
    @ViewBuilder
    private func iPadTabLayout(content: Content) -> some View {
        // Force traditional tab bar on iPad - no sidebar
        content
            .tabViewStyle(DefaultTabViewStyle())
            .environment(\.horizontalSizeClass, .compact) // Force compact to prevent sidebar
    }
}
