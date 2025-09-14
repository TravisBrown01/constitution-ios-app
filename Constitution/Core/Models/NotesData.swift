//
//  NotesData.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI
import Foundation
import Combine

// MARK: - User Notes Models
struct UserNote: Identifiable, Codable {
    let id = UUID()
    let articleNumber: Int?
    let amendmentNumber: Int?
    let sectionNumber: Int?
    let timelineEventId: String? // Added for timeline events
    let preambleNote: Bool // Added for preamble notes
    let title: String
    let content: String
    let createdDate: Date
    let lastModified: Date
    let highlights: [TextHighlight]
    let sectionId: String? // For more specific section identification
    let snippet: String? // Brief excerpt for display
    
    init(articleNumber: Int? = nil, sectionId: String? = nil, amendmentNumber: Int? = nil, sectionNumber: Int? = nil, timelineEventId: String? = nil, preambleNote: Bool = false, title: String, content: String, snippet: String? = nil) {
        self.articleNumber = articleNumber
        self.sectionId = sectionId
        self.amendmentNumber = amendmentNumber
        self.sectionNumber = sectionNumber
        self.timelineEventId = timelineEventId
        self.preambleNote = preambleNote
        self.title = title
        self.content = content
        self.snippet = snippet
        self.createdDate = Date()
        self.lastModified = Date()
        self.highlights = []
    }
    
    var displayLocation: String {
        if preambleNote {
            return "Preamble"
        } else if let articleNumber = articleNumber {
            if let sectionNumber = sectionNumber {
                return "Article \(articleNumber), Section \(sectionNumber)"
            } else {
                return "Article \(articleNumber)"
            }
        } else if let amendmentNumber = amendmentNumber {
            return "Amendment \(amendmentNumber)"
        } else if let timelineEventId = timelineEventId {
            return "Timeline Event"
        } else {
            return "General Note"
        }
    }
}

struct TextHighlight: Identifiable, Codable {
    let id = UUID()
    let text: String
    let color: HighlightColor
    let range: NSRange
    let createdDate: Date
    
    init(text: String, color: HighlightColor, range: NSRange) {
        self.text = text
        self.color = color
        self.range = range
        self.createdDate = Date()
    }
}

enum HighlightColor: String, CaseIterable, Codable {
    case yellow = "Yellow"
    case blue = "Blue"
    case green = "Green"
    case pink = "Pink"
    case orange = "Orange"
    
    var color: Color {
        switch self {
        case .yellow: return .yellow
        case .blue: return .blue
        case .green: return .green
        case .pink: return .pink
        case .orange: return .orange
        }
    }
    
    var displayColor: Color {
        switch self {
        case .yellow: return .yellow.opacity(0.3)
        case .blue: return .blue.opacity(0.3)
        case .green: return .green.opacity(0.3)
        case .pink: return .pink.opacity(0.3)
        case .orange: return .orange.opacity(0.3)
        }
    }
}

// MARK: - Bookmarks Model
struct Bookmark: Identifiable, Codable {
    let id = UUID()
    let articleNumber: Int?
    let amendmentNumber: Int?
    let sectionNumber: Int?
    let timelineEventId: String? // Added for timeline events
    let title: String
    let snippet: String
    let createdDate: Date
    
    init(articleNumber: Int? = nil, amendmentNumber: Int? = nil, sectionNumber: Int? = nil, timelineEventId: String? = nil, title: String, snippet: String) {
        self.articleNumber = articleNumber
        self.amendmentNumber = amendmentNumber
        self.sectionNumber = sectionNumber
        self.timelineEventId = timelineEventId
        self.title = title
        self.snippet = snippet
        self.createdDate = Date()
    }
    
    var displayLocation: String {
        if let articleNumber = articleNumber {
            if let sectionNumber = sectionNumber {
                return "Article \(articleNumber), Section \(sectionNumber)"
            } else {
                return "Article \(articleNumber)"
            }
        } else if let amendmentNumber = amendmentNumber {
            return "Amendment \(amendmentNumber)"
        } else if let timelineEventId = timelineEventId {
            return "Timeline Event"
        } else {
            return "Constitution"
        }
    }
}

// MARK: - Notes Manager
class NotesManager: ObservableObject {
    @Published var notes: [UserNote] = []
    @Published var bookmarks: [Bookmark] = []
    
    private let notesKey = "UserNotes"
    private let bookmarksKey = "UserBookmarks"
    
    init() {
        loadNotes()
        loadBookmarks()
    }
    
    // MARK: - Notes Management
    func addNote(_ note: UserNote) {
        notes.append(note)
        saveNotes()
    }
    
    func updateNote(_ note: UserNote) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
            saveNotes()
        }
    }
    
    func deleteNote(_ note: UserNote) {
        notes.removeAll { $0.id == note.id }
        saveNotes()
    }
    
    func getNotesFor(articleNumber: Int? = nil, amendmentNumber: Int? = nil) -> [UserNote] {
        return notes.filter { note in
            if let articleNumber = articleNumber {
                return note.articleNumber == articleNumber
            } else if let amendmentNumber = amendmentNumber {
                return note.amendmentNumber == amendmentNumber
            }
            return false
        }
    }
    
    // MARK: - Bookmarks Management
    func addBookmark(_ bookmark: Bookmark) {
        bookmarks.append(bookmark)
        saveBookmarks()
    }
    
    func deleteBookmark(_ bookmark: Bookmark) {
        bookmarks.removeAll { $0.id == bookmark.id }
        saveBookmarks()
    }
    
    func isBookmarked(articleNumber: Int? = nil, amendmentNumber: Int? = nil, sectionNumber: Int? = nil) -> Bool {
        return bookmarks.contains { bookmark in
            bookmark.articleNumber == articleNumber &&
            bookmark.amendmentNumber == amendmentNumber &&
            bookmark.sectionNumber == sectionNumber
        }
    }
    
    func isBookmarked(timelineEventId: String) -> Bool {
        return bookmarks.contains { bookmark in
            bookmark.timelineEventId == timelineEventId
        }
    }
    
    func getNotesFor(timelineEventId: String) -> [UserNote] {
        return notes.filter { $0.timelineEventId == timelineEventId }
    }
    
    // MARK: - Persistence
    private func saveNotes() {
        if let encoded = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(encoded, forKey: notesKey)
        }
    }
    
    private func loadNotes() {
        if let data = UserDefaults.standard.data(forKey: notesKey),
           let decoded = try? JSONDecoder().decode([UserNote].self, from: data) {
            notes = decoded
        }
    }
    
    private func saveBookmarks() {
        if let encoded = try? JSONEncoder().encode(bookmarks) {
            UserDefaults.standard.set(encoded, forKey: bookmarksKey)
        }
    }
    
    private func loadBookmarks() {
        if let data = UserDefaults.standard.data(forKey: bookmarksKey),
           let decoded = try? JSONDecoder().decode([Bookmark].self, from: data) {
            bookmarks = decoded
        }
    }
}
