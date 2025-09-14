//
//  HomeView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct HomeView: View {
    @State private var todaysQuote = QuotesData.getDailyQuote()
    @State private var showingNotes = false
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Spacing.lg) {
                    // Header
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Welcome Back")
                            .font(.largeTitle)
                            .foregroundColor(.primaryText)
                        
                        Text("Continue your journey to become fluent in liberty")
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.lg)
                    
                    // Today's Inspirational Quote
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack {
                            Text("Today's Wisdom")
                                .sectionHeaderStyle()
                            
                            Spacer()
                            
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    todaysQuote = QuotesData.getRandomDailyQuote()
                                }
                            }) {
                                Image(systemName: "arrow.clockwise")
                                    .foregroundColor(.constitutionBlue)
                                    .font(.title3)
                            }
                            
                            Image(systemName: "quote.bubble")
                                .foregroundColor(.constitutionBlue)
                        }
                        .padding(.horizontal, Spacing.lg)
                        
                        QuoteView(
                            quote: todaysQuote.text,
                            author: todaysQuote.author,
                            source: todaysQuote.source,
                            isInspirational: true
                        )
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Quick Start")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: Spacing.md) {
                            Button(action: {
                                showingNotes = true
                            }) {
                                QuickActionCard(
                                    icon: "note.text",
                                    title: "My Notes",
                                    subtitle: "Personal Study",
                                    color: .constitutionBlue
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: ConstitutionExplorerView()) {
                                QuickActionCard(
                                    icon: "doc.text.magnifyingglass",
                                    title: "Explore Constitution",
                                    subtitle: "Interactive Browser",
                                    color: .foundersGold
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: TimelineView()) {
                                QuickActionCard(
                                    icon: "clock.fill",
                                    title: "Timeline",
                                    subtitle: "1776 - Present",
                                    color: .libertyRed
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button(action: {
                                showingSettings = true
                            }) {
                                QuickActionCard(
                                    icon: "gearshape.fill",
                                    title: "Settings",
                                    subtitle: "Preferences",
                                    color: .constitutionBlue
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Progress Overview - Hidden for launch
                    // VStack(alignment: .leading, spacing: Spacing.md) {
                    //     Text("Your Progress")
                    //         .sectionHeaderStyle()
                    //         .padding(.horizontal, Spacing.lg)
                    //     
                    //     ProgressOverviewCard()
                    //         .padding(.horizontal, Spacing.lg)
                    // }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.screenBackground)
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingNotes) {
            NavigationView {
                MyNotesView(showDoneButton: true)
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let progress: Double?
    let color: Color
    
    init(icon: String, title: String, subtitle: String, progress: Double? = nil, color: Color) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.progress = progress
        self.color = color
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Spacer()
                
                if let progress = progress {
                    Text("\(Int(progress * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(color)
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)
                
                Text(subtitle)
                    .font(.bodySmall)
                    .foregroundColor(.secondaryText)
            }
            
            if let progress = progress {
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: color))
            }
        }
        .padding(Spacing.lg)
        .frame(height: 120) // Fixed height for consistent card sizes
        .cardStyle()
    }
}

struct ProgressOverviewCard: View {
    var body: some View {
        VStack(spacing: Spacing.md) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Constitution XP")
                        .font(.bodyMedium)
                        .foregroundColor(.secondaryText)
                    Text("0")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Current Streak")
                        .font(.bodyMedium)
                        .foregroundColor(.secondaryText)
                    Text("0 days")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.secondaryText)
                }
            }
            
            Divider()
            
            HStack {
                Label("Start exploring the Constitution", systemImage: "doc.text.magnifyingglass")
                    .font(.bodySmall)
                    .foregroundColor(.constitutionBlue)
                
                Spacer()
                
                Label("Add personal notes", systemImage: "note.text.badge.plus")
                    .font(.bodySmall)
                    .foregroundColor(.constitutionBlue)
            }
        }
        .padding(Spacing.lg)
        .cardStyle()
    }
}

#Preview {
    HomeView()
}
