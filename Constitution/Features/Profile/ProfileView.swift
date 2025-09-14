//
//  ProfileView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct ProfileView: View {
    @State private var showingSettings = false
    @State private var showingAchievements = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Profile Header
                    VStack(spacing: Spacing.lg) {
                        // Avatar and Basic Info
                        VStack(spacing: Spacing.md) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.constitutionBlue)
                            
                            VStack(spacing: 4) {
                                Text("Constitutional Scholar")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primaryText)
                                
                                Text("Member since September 2025")
                                    .font(.bodyMedium)
                                    .foregroundColor(.secondaryText)
                            }
                        }
                        
                        // Stats Row
                        HStack {
                            ProfileStatView(title: "XP", value: "2,450", color: .constitutionBlue)
                            ProfileStatView(title: "Streak", value: "7 days", color: .foundersGold)
                            ProfileStatView(title: "Courses", value: "3/6", color: .successGreen)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(Spacing.lg)
                    .cardStyle()
                    .padding(.horizontal, Spacing.lg)
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Quick Actions")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        VStack(spacing: Spacing.sm) {
                            ProfileActionRow(
                                icon: "trophy.fill",
                                title: "Achievements",
                                subtitle: "View badges and milestones",
                                color: .foundersGold
                            ) {
                                showingAchievements = true
                            }
                            
                            ProfileActionRow(
                                icon: "bookmark.fill",
                                title: "Saved Content",
                                subtitle: "Your bookmarked articles and lessons",
                                color: .constitutionBlue
                            ) {
                                // TODO: Navigate to saved content
                            }
                            
                            ProfileActionRow(
                                icon: "arrow.down.circle.fill",
                                title: "Downloaded Lessons",
                                subtitle: "Access offline content",
                                color: .successGreen
                            ) {
                                // TODO: Navigate to downloads
                            }
                            
                            ProfileActionRow(
                                icon: "note.text",
                                title: "My Notes",
                                subtitle: "Personal reflections and insights",
                                color: .constitutionBlue
                            ) {
                                // TODO: Navigate to notes
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Learning Progress
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Learning Progress")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        ProgressSummaryCard()
                            .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Recent Activity
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Recent Activity")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        VStack(spacing: Spacing.sm) {
                            ForEach(ProfileData.recentActivities) { activity in
                                ActivityRowView(activity: activity)
                                    .padding(.horizontal, Spacing.lg)
                            }
                        }
                    }
                    
                    // Settings
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Settings")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        VStack(spacing: Spacing.sm) {
                            ProfileActionRow(
                                icon: "gearshape.fill",
                                title: "App Settings",
                                subtitle: "Notifications, appearance, and more",
                                color: .secondaryText
                            ) {
                                showingSettings = true
                            }
                            
                            ProfileActionRow(
                                icon: "questionmark.circle.fill",
                                title: "Help & Support",
                                subtitle: "Get help and contact support",
                                color: .secondaryText
                            ) {
                                // TODO: Navigate to help
                            }
                            
                            ProfileActionRow(
                                icon: "info.circle.fill",
                                title: "About",
                                subtitle: "App version and legal information",
                                color: .secondaryText
                            ) {
                                // TODO: Navigate to about
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.screenBackground)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showingAchievements) {
            AchievementsView()
        }
    }
}

struct ProfileStatView: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ProfileActionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.bodyLarge)
                        .fontWeight(.medium)
                        .foregroundColor(.primaryText)
                    
                    Text(subtitle)
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            .padding(Spacing.md)
            .cardStyle()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ProgressSummaryCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            // Overall Progress
            HStack {
                Text("Overall Progress")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Spacer()
                
                Text("50%")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
            }
            
            ProgressView(value: 0.5)
                .progressViewStyle(LinearProgressViewStyle(tint: .constitutionBlue))
            
            // Course Progress
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ForEach(ProfileData.courseProgress) { progress in
                    HStack {
                        Text(progress.courseName)
                            .font(.bodyMedium)
                            .foregroundColor(.primaryText)
                        
                        Spacer()
                        
                        Text("\(Int(progress.progress * 100))%")
                            .font(.bodySmall)
                            .foregroundColor(.secondaryText)
                    }
                    
                    ProgressView(value: progress.progress)
                        .progressViewStyle(LinearProgressViewStyle(tint: progress.color))
                }
            }
        }
        .padding(Spacing.lg)
        .cardStyle()
    }
}

struct ActivityRowView: View {
    let activity: RecentActivity
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: activity.icon)
                .font(.title3)
                .foregroundColor(activity.color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.bodyMedium)
                    .foregroundColor(.primaryText)
                
                Text(activity.timeAgo)
                    .font(.bodySmall)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
        }
        .padding(.vertical, Spacing.sm)
    }
}


// MARK: - Achievements View
struct AchievementsView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: Spacing.md) {
                    ForEach(ProfileData.achievements) { achievement in
                        AchievementCard(achievement: achievement)
                    }
                }
                .padding(Spacing.lg)
            }
            .background(Color.screenBackground)
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: achievement.icon)
                .font(.largeTitle)
                .foregroundColor(achievement.isEarned ? achievement.color : .secondaryText)
            
            VStack(spacing: 4) {
                Text(achievement.title)
                    .font(.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(achievement.isEarned ? .primaryText : .secondaryText)
                    .multilineTextAlignment(.center)
                
                Text(achievement.description)
                    .font(.bodySmall)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            
            if achievement.isEarned, let earnedDate = achievement.earnedDate {
                Text("Earned \(earnedDate)")
                    .font(.caption)
                    .foregroundColor(.successGreen)
            }
        }
        .padding(Spacing.lg)
        .cardStyle()
        .opacity(achievement.isEarned ? 1.0 : 0.6)
    }
}

#Preview {
    ProfileView()
}
