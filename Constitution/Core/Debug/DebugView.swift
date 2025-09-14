//
//  DebugView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI
import UserNotifications

struct DebugView: View {
    @StateObject private var notesManager = NotesManager()
    @State private var showingDebugInfo = false
    
    var body: some View {
        NavigationView {
            List {
                Section("App Info") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0 (Debug)")
                            .foregroundColor(.secondaryText)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown")
                            .foregroundColor(.secondaryText)
                    }
                    
                    HStack {
                        Text("Bundle ID")
                        Spacer()
                        Text(Bundle.main.bundleIdentifier ?? "Unknown")
                            .foregroundColor(.secondaryText)
                            .font(.caption)
                    }
                }
                
                Section("Data Status") {
                    HStack {
                        Text("Notes Count")
                        Spacer()
                        Text("\(notesManager.notes.count)")
                            .foregroundColor(.constitutionBlue)
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Bookmarks Count")
                        Spacer()
                        Text("\(notesManager.bookmarks.count)")
                            .foregroundColor(.constitutionBlue)
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Articles Count")
                        Spacer()
                        Text("\(ConstitutionData.articles.count)")
                            .foregroundColor(.constitutionBlue)
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Amendments Count")
                        Spacer()
                        Text("\(ConstitutionData.amendments.count)")
                            .foregroundColor(.constitutionBlue)
                            .fontWeight(.semibold)
                    }
                }
                
                Section("Debug Actions") {
                    Button(action: {
                        addSampleNote()
                    }) {
                        HStack {
                            Image(systemName: "note.text.badge.plus")
                                .foregroundColor(.constitutionBlue)
                            Text("Add Sample Note")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    Button(action: {
                        addSampleBookmark()
                    }) {
                        HStack {
                            Image(systemName: "bookmark.badge.plus")
                                .foregroundColor(.constitutionBlue)
                            Text("Add Sample Bookmark")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    Button(action: {
                        clearAllData()
                    }) {
                        HStack {
                            Image(systemName: "trash")
                                .foregroundColor(.errorRed)
                            Text("Clear All Data")
                                .foregroundColor(.errorRed)
                        }
                    }
                }
                
                Section("Notifications") {
                    Button(action: {
                        requestNotificationPermission()
                    }) {
                        HStack {
                            Image(systemName: "bell.circle")
                                .foregroundColor(.constitutionBlue)
                            Text("Request Notification Permission")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    Button(action: {
                        testNotificationNow()
                    }) {
                        HStack {
                            Image(systemName: "bell.badge")
                                .foregroundColor(.constitutionBlue)
                            Text("Test Notification Now")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    Button(action: {
                        testNotificationIn5Seconds()
                    }) {
                        HStack {
                            Image(systemName: "timer")
                                .foregroundColor(.constitutionBlue)
                            Text("Test Notification in 5 Seconds")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    Button(action: {
                        checkNotificationPermissions()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.shield")
                                .foregroundColor(.constitutionBlue)
                            Text("Check Notification Permissions")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    Button(action: {
                        listPendingNotifications()
                    }) {
                        HStack {
                            Image(systemName: "list.bullet")
                                .foregroundColor(.constitutionBlue)
                            Text("List Pending Notifications")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    Button(action: {
                        clearAllNotifications()
                    }) {
                        HStack {
                            Image(systemName: "trash")
                                .foregroundColor(.errorRed)
                            Text("Clear All Notifications")
                                .foregroundColor(.errorRed)
                        }
                    }
                }
                
                Section("UserDefaults") {
                    Button(action: {
                        showingDebugInfo.toggle()
                    }) {
                        HStack {
                            Image(systemName: showingDebugInfo ? "eye.slash" : "eye")
                                .foregroundColor(.constitutionBlue)
                            Text(showingDebugInfo ? "Hide Debug Info" : "Show Debug Info")
                                .foregroundColor(.primaryText)
                        }
                    }
                    
                    if showingDebugInfo {
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("Font Size: \(UserDefaults.standard.double(forKey: "fontSize"))")
                            Text("Notifications: \(UserDefaults.standard.bool(forKey: "notifications"))")
                            Text("Notification Hour: \(UserDefaults.standard.integer(forKey: "notificationTime"))")
                            Text("Notes Data Size: \(getUserDefaultsSize(key: "UserNotes")) bytes")
                            Text("Bookmarks Data Size: \(getUserDefaultsSize(key: "UserBookmarks")) bytes")
                        }
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                        .padding(.vertical, Spacing.sm)
                    }
                }
            }
            .navigationTitle("Debug Console")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func addSampleNote() {
        let sampleNote = UserNote(
            articleNumber: 1,
            sectionNumber: 1,
            title: "Debug Sample Note",
            content: "This is a sample note added for debugging purposes. Created at \(Date().formatted())."
        )
        notesManager.addNote(sampleNote)
    }
    
    private func addSampleBookmark() {
        let sampleBookmark = Bookmark(
            articleNumber: 1,
            sectionNumber: 1,
            title: "Debug Sample Bookmark",
            snippet: "This is a sample bookmark for debugging..."
        )
        notesManager.addBookmark(sampleBookmark)
    }
    
    private func clearAllData() {
        // Clear notes
        for note in notesManager.notes {
            notesManager.deleteNote(note)
        }
        
        // Clear bookmarks
        for bookmark in notesManager.bookmarks {
            notesManager.deleteBookmark(bookmark)
        }
        
        // Clear other UserDefaults
        UserDefaults.standard.removeObject(forKey: "fontSize")
        UserDefaults.standard.removeObject(forKey: "notifications")
    }
    
    private func getUserDefaultsSize(key: String) -> Int {
        if let data = UserDefaults.standard.data(forKey: key) {
            return data.count
        }
        return 0
    }
    
    // MARK: - Notification Testing Methods
    private func requestNotificationPermission() {
        print("🧪 DEBUG: requestNotificationPermission() called")
        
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
    
    private func testNotificationNow() {
        print("🧪 DEBUG: testNotificationNow() called")
        
        // First check permissions
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            print("🧪 DEBUG: Authorization status: \(settings.authorizationStatus.rawValue)")
            
            DispatchQueue.main.async {
                let content = UNMutableNotificationContent()
                content.title = "🧪 Debug Test"
                content.body = "This is a test notification triggered from Debug Console"
                content.sound = .default
                content.badge = 1
                
                let request = UNNotificationRequest(
                    identifier: "debug-test-now-\(Date().timeIntervalSince1970)",
                    content: content,
                    trigger: nil // Immediate delivery
                )
                
                UNUserNotificationCenter.current().add(request) { error in
                    DispatchQueue.main.async {
                        if let error = error {
                            print("❌ Failed to send test notification: \(error.localizedDescription)")
                        } else {
                            print("✅ Test notification sent immediately")
                        }
                    }
                }
            }
        }
    }
    
    private func testNotificationIn5Seconds() {
        print("🧪 DEBUG: testNotificationIn5Seconds() called")
        
        let content = UNMutableNotificationContent()
        content.title = "⏰ 5-Second Test"
        content.body = "This notification was scheduled 5 seconds ago from Debug Console"
        content.sound = .default
        content.badge = 1
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "debug-test-5sec-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Failed to schedule 5-second test: \(error.localizedDescription)")
                } else {
                    print("✅ Test notification scheduled for 5 seconds")
                }
            }
        }
    }
    
    private func checkNotificationPermissions() {
        print("🧪 DEBUG: checkNotificationPermissions() called")
        
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                print("📋 Notification Permission Status:")
                print("   Authorization Status: \(settings.authorizationStatus.description)")
                print("   Alert Setting: \(settings.alertSetting.description)")
                print("   Badge Setting: \(settings.badgeSetting.description)")
                print("   Sound Setting: \(settings.soundSetting.description)")
                print("   Critical Alert Setting: \(settings.criticalAlertSetting.description)")
                print("   Provides App Notification Settings: \(settings.providesAppNotificationSettings)")
            }
        }
    }
    
    private func listPendingNotifications() {
        print("🧪 DEBUG: listPendingNotifications() called")
        
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                print("📋 Pending Notifications (\(requests.count)):")
                for request in requests {
                    print("   ID: \(request.identifier)")
                    print("   Title: \(request.content.title)")
                    print("   Body: \(request.content.body)")
                    if let trigger = request.trigger as? UNCalendarNotificationTrigger {
                        print("   Trigger: Daily at \(trigger.dateComponents.hour ?? 0):00")
                    } else if let trigger = request.trigger as? UNTimeIntervalNotificationTrigger {
                        print("   Trigger: In \(trigger.timeInterval) seconds")
                    } else {
                        print("   Trigger: Immediate")
                    }
                    print("   ---")
                }
                if requests.isEmpty {
                    print("   No pending notifications")
                }
            }
        }
    }
    
    private func clearAllNotifications() {
        print("🧪 DEBUG: clearAllNotifications() called")
        
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        print("🗑️ All notifications cleared")
    }
}

// MARK: - Notification Extensions for Debug
extension UNAuthorizationStatus {
    var description: String {
        switch self {
        case .notDetermined: return "Not Determined"
        case .denied: return "Denied"
        case .authorized: return "Authorized"
        case .provisional: return "Provisional"
        case .ephemeral: return "Ephemeral"
        @unknown default: return "Unknown"
        }
    }
}

extension UNNotificationSetting {
    var description: String {
        switch self {
        case .notSupported: return "Not Supported"
        case .disabled: return "Disabled"
        case .enabled: return "Enabled"
        @unknown default: return "Unknown"
        }
    }
}

#Preview {
    DebugView()
}
