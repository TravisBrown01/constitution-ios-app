//
//  SettingsView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI
import UserNotifications

struct SettingsView: View {
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    @AppStorage("darkMode") private var darkMode = false
    @AppStorage("notifications") private var notificationsEnabled = false // Default to false
    @AppStorage("notificationTime") private var notificationHour: Int = 8 // 8 AM default
    @Environment(\.presentationMode) var presentationMode
    @State private var showingPermissionAlert = false
    @State private var versionTapCount = 0
    @State private var showDebugConsole = false
    
    var body: some View {
        NavigationView {
            List {
                // Reading Preferences
                Section("Reading Preferences") {
                    SettingsRow(
                        icon: "textformat.size",
                        title: "Text Size",
                        subtitle: "\(Int(fontSize))pt"
                    ) {
                        Slider(value: $fontSize, in: 12...24, step: 1)
                            .frame(width: 100)
                            .accentColor(.constitutionBlue)
                    }
                    
                    SettingsToggleRow(
                        icon: "moon.circle",
                        title: "Dark Mode",
                        isOn: $darkMode
                    )
                    
                    // TODO: Re-enable notifications when delivery issues are resolved
                    // HStack {
                    //     Image(systemName: "bell")
                    //         .foregroundColor(.constitutionBlue)
                    //         .frame(width: 24)
                    //     
                    //     Text("Daily Reading Reminders")
                    //         .font(.bodyMedium)
                    //     
                    //     Spacer()
                    //     
                    //     Toggle("", isOn: Binding(
                    //         get: { notificationsEnabled },
                    //         set: { newValue in
                    //             if newValue {
                    //                 requestNotificationPermissionAndEnable()
                    //             } else {
                    //                 notificationsEnabled = false
                    //                 cancelDailyNotifications()
                    //             }
                    //         }
                    //     ))
                    //     .labelsHidden()
                    //     .toggleStyle(SwitchToggleStyle(tint: .constitutionBlue))
                    // }
                    // .padding(.vertical, 4)
                }
                
                // My Content
                Section("My Content") {
                    NavigationLink(destination: MyNotesView()) {
                        SettingsNavigationRow(
                            icon: "note.text",
                            title: "My Notes",
                            subtitle: "Personal notes on articles and amendments"
                        )
                    }
                    
                    NavigationLink(destination: BookmarksView()) {
                        SettingsNavigationRow(
                            icon: "bookmark",
                            title: "Bookmarks",
                            subtitle: "Saved articles and amendments"
                        )
                    }
                }
                
                // About & Info
                Section("About") {
                    NavigationLink(destination: AboutView()) {
                        SettingsNavigationRow(
                            icon: "info.circle",
                            title: "About Constitution App",
                            subtitle: "Learn about our mission and features"
                        )
                    }
                    
                    NavigationLink(destination: CreditsView()) {
                        SettingsNavigationRow(
                            icon: "person.3",
                            title: "Credits & Team",
                            subtitle: "Meet the people behind the app"
                        )
                    }
                }
                
                // Beta & Feedback
                Section("Community") {
                    NavigationLink(destination: BetaSignupView()) {
                        SettingsNavigationRow(
                            icon: "testtube.2",
                            title: "Join Beta Testing",
                            subtitle: "Help us improve with early access"
                        )
                    }
                    
                    Button(action: sendFeedback) {
                        SettingsNavigationRow(
                            icon: "envelope",
                            title: "Send Feedback",
                            subtitle: "Share your thoughts and suggestions"
                        )
                    }
                    .foregroundColor(.primaryText)
                }
                
                // App Info
                Section("App Information") {
                    // Tappable version row for debug console
                    Button(action: {
                        versionTapCount += 1
                        if versionTapCount >= 5 {
                            showDebugConsole = true
                            versionTapCount = 0 // Reset counter
                        }
                        
                        // Reset counter after 3 seconds if not reached 5 taps
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            if versionTapCount < 5 {
                                versionTapCount = 0
                            }
                        }
                    }) {
                        SettingsInfoRow(
                            icon: "app.badge",
                            title: "Version",
                            value: "1.0.0 (Launch Edition)"
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    SettingsInfoRow(
                        icon: "calendar",
                        title: "Release Date",
                        value: "September 2025"
                    )
                }
                
                // Hidden Debug Console (tap version 5 times to reveal)
                if showDebugConsole {
                    Section("Developer") {
                        NavigationLink(destination: DebugView()) {
                            SettingsNavigationRow(
                                icon: "hammer",
                                title: "Debug Console",
                                subtitle: "Developer tools and debugging"
                            )
                        }
                        
                        Button(action: {
                            showDebugConsole = false
                        }) {
                            SettingsNavigationRow(
                                icon: "eye.slash",
                                title: "Hide Debug Console",
                                subtitle: "Hide developer tools"
                            )
                        }
                        .foregroundColor(.primaryText)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Notification Permission Required", isPresented: $showingPermissionAlert) {
                Button("Settings") {
                    if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsUrl)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("To receive daily reading reminders, please enable notifications for Constitution App in Settings.")
            }
        }
    }
    
    private func sendFeedback() {
        // TODO: Implement feedback functionality
        if let url = URL(string: "mailto:feedback@constitutionapp.com?subject=Constitution%20App%20Feedback") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
    }
    
    // MARK: - Notification Methods
    private func requestNotificationPermissionAndEnable() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Notification permission granted")
                    notificationsEnabled = true
                    scheduleDailyNotifications()
                } else if let error = error {
                    print("❌ Notification permission error: \(error.localizedDescription)")
                    notificationsEnabled = false
                    showingPermissionAlert = true
                } else {
                    print("❌ Notification permission denied")
                    notificationsEnabled = false
                    showingPermissionAlert = true
                }
            }
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Notification permission granted")
                } else if let error = error {
                    print("❌ Notification permission error: \(error.localizedDescription)")
                } else {
                    print("❌ Notification permission denied")
                }
            }
        }
    }
    
    private func scheduleDailyNotifications() {
        let center = UNUserNotificationCenter.current()
        
        // Cancel existing notifications first
        center.removePendingNotificationRequests(withIdentifiers: ["daily-constitution-reminder"])
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Constitution Daily"
        content.body = getRandomNotificationMessage()
        content.sound = .default
        content.badge = 1
        
        // Set up daily trigger
        var dateComponents = DateComponents()
        dateComponents.hour = notificationHour
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        // Create request
        let request = UNNotificationRequest(
            identifier: "daily-constitution-reminder",
            content: content,
            trigger: trigger
        )
        
        // Schedule notification
        center.add(request) { error in
            if let error = error {
                print("❌ Failed to schedule notification: \(error.localizedDescription)")
            } else {
                print("✅ Daily notification scheduled for \(notificationHour):00")
            }
        }
    }
    
    private func cancelDailyNotifications() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily-constitution-reminder"])
        print("🔕 Daily notifications cancelled")
    }
    
    private func getRandomNotificationMessage() -> String {
        let messages = [
            "Discover the wisdom of the Founding Fathers today 📜",
            "Did you know? Explore a constitutional amendment today",
            "Take 5 minutes to read about your rights and freedoms",
            "The Constitution protects your liberty - learn more today",
            "Explore the Bill of Rights and understand your freedoms",
            "Constitutional knowledge is power - read an article today",
            "\"The Constitution is not a living document\" - Discover why",
            "Learn about the separation of powers in government",
            "Understand the checks and balances in our system",
            "Explore the historical context behind the Constitution"
        ]
        return messages.randomElement() ?? "Read the Constitution today 📜"
    }
}

// MARK: - My Notes View
struct MyNotesView: View {
    @StateObject private var notesManager = NotesManager()
    @Environment(\.presentationMode) var presentationMode
    let showDoneButton: Bool
    
    init(showDoneButton: Bool = false) {
        self.showDoneButton = showDoneButton
    }
    
    var body: some View {
        List {
                if notesManager.notes.isEmpty {
                    VStack(spacing: Spacing.md) {
                        Image(systemName: "note.text")
                            .font(.largeTitle)
                            .foregroundColor(.secondaryText)
                        
                        Text("No Notes Yet")
                            .font(.headline)
                            .foregroundColor(.primaryText)
                        
                        Text("Start taking notes on the Constitution to see them here.")
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xl)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(notesManager.notes) { note in
                        NavigationLink(destination: destinationView(for: note)) {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                HStack {
                                    Text(note.title)
                                        .font(.headline)
                                        .foregroundColor(.constitutionBlue)
                                    
                                    Spacer()
                                    
                                    Text(note.displayLocation)
                                        .font(.caption)
                                        .foregroundColor(.secondaryText)
                                }
                                
                                Text(note.content)
                                    .font(.bodyMedium)
                                    .foregroundColor(.primaryText)
                                    .lineLimit(3)
                                
                                Text(note.lastModified.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundColor(.secondaryText)
                            }
                            .padding(.vertical, Spacing.sm)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .onDelete(perform: deleteNotes)
                }
        }
        .navigationTitle("My Notes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if showDoneButton {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            
            if !notesManager.notes.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
        }
    }
    
    private func deleteNotes(offsets: IndexSet) {
        for index in offsets {
            notesManager.deleteNote(notesManager.notes[index])
        }
    }
    
    @ViewBuilder
    private func destinationView(for note: UserNote) -> some View {
        if note.timelineEventId != nil {
            TimelineDeepLinkView(note: note)
        } else {
            ConstitutionDeepLinkView(note: note)
        }
    }
}

// MARK: - Bookmarks View
struct BookmarksView: View {
    @StateObject private var notesManager = NotesManager()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        List {
                if notesManager.bookmarks.isEmpty {
                    VStack(spacing: Spacing.md) {
                        Image(systemName: "bookmark")
                            .font(.largeTitle)
                            .foregroundColor(.secondaryText)
                        
                        Text("No Bookmarks Yet")
                            .font(.headline)
                            .foregroundColor(.primaryText)
                        
                        Text("Bookmark constitutional provisions to see them here.")
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xl)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(notesManager.bookmarks) { bookmark in
                        NavigationLink(destination: destinationView(for: bookmark)) {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                HStack {
                                    Text(bookmark.title)
                                        .font(.headline)
                                        .foregroundColor(.constitutionBlue)
                                    
                                    Spacer()
                                    
                                    Text(bookmark.displayLocation)
                                        .font(.caption)
                                        .foregroundColor(.secondaryText)
                                }
                                
                                Text(bookmark.snippet)
                                    .font(.bodyMedium)
                                    .foregroundColor(.primaryText)
                                    .lineLimit(3)
                                
                                Text(bookmark.createdDate.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundColor(.secondaryText)
                            }
                            .padding(.vertical, Spacing.sm)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .onDelete(perform: deleteBookmarks)
                }
        }
        .navigationTitle("Bookmarks")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !notesManager.bookmarks.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
        }
    }
    
    private func deleteBookmarks(offsets: IndexSet) {
        for index in offsets {
            notesManager.deleteBookmark(notesManager.bookmarks[index])
        }
    }
    
    @ViewBuilder
    private func destinationView(for bookmark: Bookmark) -> some View {
        if bookmark.timelineEventId != nil {
            TimelineDeepLinkView(bookmark: bookmark)
        } else {
            ConstitutionDeepLinkView(bookmark: bookmark)
        }
    }
}

// MARK: - Settings Row Components
struct SettingsRow<Content: View>: View {
    let icon: String
    let title: String
    let subtitle: String?
    let content: () -> Content
    
    init(icon: String, title: String, subtitle: String? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.content = content
    }
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.constitutionBlue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.bodyMedium)
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
            }
            
            Spacer()
            
            content()
        }
        .padding(.vertical, 4)
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        SettingsRow(icon: icon, title: title) {
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: .constitutionBlue))
        }
    }
}

struct SettingsNavigationRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.constitutionBlue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.bodyMedium)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
        }
    }
}

struct SettingsInfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.constitutionBlue)
                .frame(width: 24)
            
            Text(title)
                .font(.bodyMedium)
            
            Spacer()
            
            Text(value)
                .font(.bodyMedium)
                .foregroundColor(.secondaryText)
        }
    }
}

// MARK: - About View
struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                // App Header
                VStack(spacing: Spacing.lg) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 60))
                        .foregroundColor(.constitutionBlue)
                    
                    VStack(spacing: Spacing.sm) {
                        Text("Constitution App")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.constitutionBlue)
                        
                        Text("Discover the Foundation of American Liberty")
                            .font(.headline)
                            .foregroundColor(.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xl)
                
                // Mission Statement
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Our Mission")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    Text("The Constitution App is designed to make America's founding document accessible, understandable, and engaging for every citizen. We believe that understanding the Constitution is essential for preserving liberty and maintaining our republic.")
                        .font(.bodyMedium)
                        .foregroundColor(.primaryText)
                        .lineSpacing(4)
                    
                    Text("Inspired by the vision of constitutional educators like Charlie Kirk, we've created an interactive experience that brings the wisdom of the Founding Fathers to your fingertips.")
                        .font(.bodyMedium)
                        .foregroundColor(.primaryText)
                        .lineSpacing(4)
                }
                
                // Key Features
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Key Features")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    FeatureRow(
                        icon: "doc.text",
                        title: "Complete Constitution",
                        description: "Read the full text with all 27 amendments"
                    )
                    
                    FeatureRow(
                        icon: "magnifyingglass",
                        title: "Searchable Content",
                        description: "Find any provision quickly and easily"
                    )
                    
                    FeatureRow(
                        icon: "note.text",
                        title: "Personal Notes",
                        description: "Take notes and bookmark important sections"
                    )
                    
                    FeatureRow(
                        icon: "clock.arrow.circlepath",
                        title: "Historical Timeline",
                        description: "Explore key moments in constitutional history"
                    )
                    
                    FeatureRow(
                        icon: "lightbulb",
                        title: "Context & Analysis",
                        description: "Understand original intent and modern applications"
                    )
                    
                    FeatureRow(
                        icon: "textformat.size",
                        title: "Accessibility",
                        description: "Adjustable text size and dark mode support"
                    )
                }
                
                // Links & Resources
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Learn More")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    LinkRow(
                        icon: "globe",
                        title: "Visit Our Website",
                        url: "https://constitutionapp.com"
                    )
                    
                    LinkRow(
                        icon: "envelope",
                        title: "Contact Support",
                        url: "mailto:support@constitutionapp.com"
                    )
                    
                    LinkRow(
                        icon: "doc.text",
                        title: "Privacy Policy",
                        url: "https://constitutionapp.com/privacy"
                    )
                    
                    LinkRow(
                        icon: "doc.text",
                        title: "Terms of Service",
                        url: "https://constitutionapp.com/terms"
                    )
                }
                
                // Footer
                VStack(spacing: Spacing.sm) {
                    Text("Made with 🇺🇸 in America")
                        .font(.bodyMedium)
                        .foregroundColor(.secondaryText)
                    
                    Text("© 2025 Constitution App. All rights reserved.")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xl)
            }
            .padding(Spacing.lg)
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.constitutionBlue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)
                
                Text(description)
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .lineSpacing(2)
            }
        }
        .padding(.vertical, Spacing.xs)
    }
}

struct LinkRow: View {
    let icon: String
    let title: String
    let url: String
    
    var body: some View {
        Button(action: {
            if let url = URL(string: url) {
                UIApplication.shared.open(url)
            }
        }) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.constitutionBlue)
                    .frame(width: 24)
                
                Text(title)
                    .font(.bodyMedium)
                    .foregroundColor(.primaryText)
                
                Spacer()
                
                Image(systemName: "arrow.up.right")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            .padding(.vertical, Spacing.sm)
            .padding(.horizontal, Spacing.md)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.medium)
        }
    }
}

// MARK: - Credits View
struct CreditsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.lg) {
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.constitutionBlue)
                    
                    VStack(spacing: Spacing.sm) {
                        Text("Credits & Team")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.constitutionBlue)
                        
                        Text("Meet the passionate team behind Constitution App")
                            .font(.headline)
                            .foregroundColor(.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xl)
                
                // Team Members
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("Development Team")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    TeamMemberCard(
                        name: "Travis Brown",
                        role: "Lead Developer",
                        description: "iOS development, architecture, and user experience design",
                        imageName: "travis-brown"
                    )
                    
                    TeamMemberCard(
                        name: "Trevor Brown",
                        role: "UI/UX Designer",
                        description: "Interface design, user experience, and visual identity",
                        imageName: "trevor-brown"
                    )
                    
                    TeamMemberCard(
                        name: "Bryant Vann Orden",
                        role: "Backend Developer",
                        description: "Server infrastructure, API development, and data management",
                        imageName: "bryant-vann-orden"
                    )
                }
                
                // Inspiration
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("Inspiration")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    InspirationCard(
                        name: "Charlie Kirk",
                        role: "Constitutional Educator",
                        description: "Founder of Turning Point USA and passionate advocate for constitutional literacy among young Americans",
                        imageName: "charlie-kirk"
                    )
                }
                
                // Acknowledgments
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Special Thanks")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    Text("We extend our gratitude to the Founding Fathers whose wisdom and foresight created the Constitution, and to all the educators, historians, and patriots who work tirelessly to preserve and teach constitutional principles.")
                        .font(.bodyMedium)
                        .foregroundColor(.primaryText)
                        .lineSpacing(4)
                    
                    Text("This app is dedicated to every American who believes in the enduring power of the Constitution to secure liberty for ourselves and our posterity.")
                        .font(.bodyMedium)
                        .foregroundColor(.primaryText)
                        .lineSpacing(4)
                        .italic()
                }
            }
            .padding(Spacing.lg)
        }
        .navigationTitle("Credits")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TeamMemberCard: View {
    let name: String
    let role: String
    let description: String
    let imageName: String
    
    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            // Team member photo with fallback
            Group {
                if imageName.contains("person.circle") {
                    // SF Symbol fallback
                    Image(systemName: imageName)
                        .font(.system(size: 50))
                        .foregroundColor(.constitutionBlue)
                        .frame(width: 60, height: 60)
                } else {
                    // Actual photo from Assets
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.constitutionBlue.opacity(0.3), lineWidth: 2)
                        )
                }
            }
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(name)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Text(role)
                    .font(.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(.foundersGold)
                
                Text(description)
                    .font(.bodyMedium)
                    .foregroundColor(.primaryText)
                    .lineSpacing(2)
            }
        }
        .padding(Spacing.lg)
        .background(Color.cardBackground)
        .cornerRadius(CornerRadius.large)
    }
}

struct InspirationCard: View {
    let name: String
    let role: String
    let description: String
    let imageName: String
    
    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            // Inspiration photo with fallback
            Group {
                if imageName.contains("person.circle") {
                    // SF Symbol fallback
                    Image(systemName: imageName)
                        .font(.system(size: 50))
                        .foregroundColor(.foundersGold)
                        .frame(width: 60, height: 60)
                } else {
                    // Actual photo from Assets
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.foundersGold.opacity(0.3), lineWidth: 2)
                        )
                }
            }
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(name)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Text(role)
                    .font(.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(.foundersGold)
                
                Text(description)
                    .font(.bodyMedium)
                    .foregroundColor(.primaryText)
                    .lineSpacing(2)
            }
        }
        .padding(Spacing.lg)
        .background(Color.cardBackground)
        .cornerRadius(CornerRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .stroke(Color.foundersGold.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Beta Signup View
struct BetaSignupView: View {
    @State private var email = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var interests: Set<BetaInterest> = []
    @State private var showingSuccessAlert = false
    @State private var isSubmitting = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.lg) {
                    Image(systemName: "testtube.2")
                        .font(.system(size: 50))
                        .foregroundColor(.constitutionBlue)
                    
                    VStack(spacing: Spacing.sm) {
                        Text("Join Beta Testing")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.constitutionBlue)
                        
                        Text("Help us improve Constitution App")
                            .font(.headline)
                            .foregroundColor(.secondaryText)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xl)
                
                // Benefits
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Beta Tester Benefits")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    BenefitRow(
                        icon: "star.fill",
                        title: "Early Access",
                        description: "Get new features before anyone else"
                    )
                    
                    BenefitRow(
                        icon: "person.2.fill",
                        title: "Direct Feedback",
                        description: "Your input shapes the app's development"
                    )
                    
                    BenefitRow(
                        icon: "gift.fill",
                        title: "Exclusive Content",
                        description: "Access to beta-only features and content"
                    )
                    
                    BenefitRow(
                        icon: "crown.fill",
                        title: "Recognition",
                        description: "Special beta tester badge in the app"
                    )
                }
                
                // Sign Up Form
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("Sign Up")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                    
                    VStack(spacing: Spacing.md) {
                        HStack(spacing: Spacing.md) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("First Name")
                                    .font(.bodyMedium)
                                    .fontWeight(.medium)
                                TextField("First Name", text: $firstName)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Last Name")
                                    .font(.bodyMedium)
                                    .fontWeight(.medium)
                                TextField("Last Name", text: $lastName)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Email Address")
                                .font(.bodyMedium)
                                .fontWeight(.medium)
                            TextField("your.email@example.com", text: $email)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                        
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("Areas of Interest (Optional)")
                                .font(.bodyMedium)
                                .fontWeight(.medium)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: Spacing.sm) {
                                ForEach(BetaInterest.allCases, id: \.self) { interest in
                                    InterestChip(
                                        interest: interest,
                                        isSelected: interests.contains(interest)
                                    ) {
                                        if interests.contains(interest) {
                                            interests.remove(interest)
                                        } else {
                                            interests.insert(interest)
                                        }
                                    }
                                }
                            }
                        }
                        
                        Button(action: submitBetaSignup) {
                            HStack {
                                if isSubmitting {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .foregroundColor(.white)
                                }
                                Text(isSubmitting ? "Submitting..." : "Join Beta Program")
                                    .font(.bodyLarge)
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.md)
                            .background(isFormValid ? Color.constitutionBlue : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(CornerRadius.medium)
                        }
                        .disabled(!isFormValid || isSubmitting)
                    }
                }
            }
            .padding(Spacing.lg)
        }
        .navigationTitle("Beta Testing")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Welcome to Beta!", isPresented: $showingSuccessAlert) {
            Button("OK") { }
        } message: {
            Text("Thank you for joining our beta program! You'll receive an email with next steps soon.")
        }
    }
    
    private var isFormValid: Bool {
        !email.isEmpty && !firstName.isEmpty && !lastName.isEmpty && email.contains("@")
    }
    
    private func submitBetaSignup() {
        isSubmitting = true
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isSubmitting = false
            showingSuccessAlert = true
            
            // Clear form
            email = ""
            firstName = ""
            lastName = ""
            interests.removeAll()
        }
    }
}

enum BetaInterest: String, CaseIterable {
    case education = "Education"
    case history = "History"
    case politics = "Politics"
    case law = "Law"
    case teaching = "Teaching"
    case research = "Research"
    
    var icon: String {
        switch self {
        case .education: return "graduationcap"
        case .history: return "clock"
        case .politics: return "building.columns"
        case .law: return "scale.3d"
        case .teaching: return "person.2"
        case .research: return "magnifyingglass"
        }
    }
}

struct BenefitRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.foundersGold)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)
                
                Text(description)
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .lineSpacing(2)
            }
        }
        .padding(.vertical, Spacing.xs)
    }
}

struct InterestChip: View {
    let interest: BetaInterest
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: interest.icon)
                    .font(.caption)
                Text(interest.rawValue)
                    .font(.bodySmall)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(isSelected ? Color.constitutionBlue : Color.cardBackground)
            .foregroundColor(isSelected ? .white : .primaryText)
            .cornerRadius(CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .stroke(Color.constitutionBlue.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

#Preview {
    SettingsView()
}
