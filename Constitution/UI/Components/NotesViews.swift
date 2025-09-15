//
//  NotesViews.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

// MARK: - My Notes Tab View
struct MyNotesTabView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    @ObservedObject var notesManager: NotesManager
    @Binding var showingAddNote: Bool
    
    private var sectionNotes: [UserNote] {
        notesManager.getNotesFor(articleNumber: article.number)
            .filter { $0.sectionNumber == section.number }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack {
                Text("My Notes")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Spacer()
                
                Button(action: {
                    showingAddNote = true
                }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add Note")
                    }
                    .font(.bodyMedium)
                    .foregroundColor(.constitutionBlue)
                }
            }
            
            if sectionNotes.isEmpty {
                VStack(spacing: Spacing.md) {
                    Image(systemName: "note.text")
                        .font(.largeTitle)
                        .foregroundColor(.secondaryText)
                    
                    Text("No Notes Yet")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    Text("Add your personal notes and insights about this section of the Constitution.")
                        .font(.bodyMedium)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                    
                    Button(action: {
                        showingAddNote = true
                    }) {
                        Text("Add Your First Note")
                            .font(.bodyMedium)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.vertical, Spacing.md)
                            .background(Color.constitutionBlue)
                            .cornerRadius(CornerRadius.medium)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(Spacing.xl)
                .background(Color.cardBackground)
                .cornerRadius(CornerRadius.large)
            } else {
                ForEach(sectionNotes) { note in
                    NoteRowView(note: note, notesManager: notesManager)
                }
            }
        }
    }
}

// MARK: - Note Row View
struct NoteRowView: View {
    let note: UserNote
    @ObservedObject var notesManager: NotesManager
    @State private var showingEditNote = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text(note.title)
                    .font(.headline)
                    .foregroundColor(.constitutionBlue)
                
                Spacer()
                
                Menu {
                    Button(action: {
                        showingEditNote = true
                    }) {
                        Label("Edit", systemImage: "pencil")
                    }
                    
                    Button(role: .destructive, action: {
                        notesManager.deleteNote(note)
                    }) {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.secondaryText)
                }
            }
            
            Text(note.content)
                .font(.bodyMedium)
                .foregroundColor(.primaryText)
                .lineLimit(nil)
            
            HStack {
                Text(note.displayLocation)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                
                Spacer()
                
                Text(note.lastModified.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
        }
        .padding(Spacing.lg)
        .cardStyle()
        .sheet(isPresented: $showingEditNote) {
            EditNoteView(note: note, notesManager: notesManager)
        }
    }
}

// MARK: - Add Note View
struct AddNoteView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    @ObservedObject var notesManager: NotesManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var content = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Context Header
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Adding note to:")
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                    
                    Text("\(article.title) - \(section.title)")
                        .font(.bodyMedium)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                }
                
                // Note Title
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Note Title")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextField("Enter a title for your note", text: $title)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                // Note Content
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Your Notes")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextEditor(text: $content)
                        .frame(minHeight: 150)
                        .padding(Spacing.sm)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                Spacer()
            }
            .padding(Spacing.lg)
            .navigationTitle("Add Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveNote()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveNote() {
        let note = UserNote(
            articleNumber: article.number,
            sectionNumber: section.number,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: content.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        notesManager.addNote(note)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Edit Note View
struct EditNoteView: View {
    let note: UserNote
    @ObservedObject var notesManager: NotesManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var content = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Context Header
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Editing note:")
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                    
                    Text(note.displayLocation)
                        .font(.bodyMedium)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                }
                
                // Note Title
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Note Title")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextField("Enter a title for your note", text: $title)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                // Note Content
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Your Notes")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextEditor(text: $content)
                        .frame(minHeight: 150)
                        .padding(Spacing.sm)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                Spacer()
            }
            .padding(Spacing.lg)
            .navigationTitle("Edit Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                title = note.title
                content = note.content
            }
        }
    }
    
    private func saveChanges() {
        var updatedNote = note
        // Note: Since UserNote properties are let constants, we'd need to modify the struct
        // For now, we'll delete the old note and create a new one
        notesManager.deleteNote(note)
        
        let newNote = UserNote(
            articleNumber: note.articleNumber,
            amendmentNumber: note.amendmentNumber,
            sectionNumber: note.sectionNumber,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: content.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        notesManager.addNote(newNote)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Amendment Notes Tab View
struct MyAmendmentNotesTabView: View {
    let amendment: Amendment
    @ObservedObject var notesManager: NotesManager
    @Binding var showingAddNote: Bool
    
    private var amendmentNotes: [UserNote] {
        notesManager.getNotesFor(amendmentNumber: amendment.number)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack {
                Text("My Notes")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Spacer()
                
                Button(action: {
                    showingAddNote = true
                }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add Note")
                    }
                    .font(.bodyMedium)
                    .foregroundColor(.constitutionBlue)
                }
            }
            
            if amendmentNotes.isEmpty {
                VStack(spacing: Spacing.md) {
                    Image(systemName: "note.text")
                        .font(.largeTitle)
                        .foregroundColor(.secondaryText)
                    
                    Text("No Notes Yet")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    Text("Add your personal notes and insights about this amendment.")
                        .font(.bodyMedium)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                    
                    Button(action: {
                        showingAddNote = true
                    }) {
                        Text("Add Your First Note")
                            .font(.bodyMedium)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.vertical, Spacing.md)
                            .background(Color.constitutionBlue)
                            .cornerRadius(CornerRadius.medium)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(Spacing.xl)
                .background(Color.cardBackground)
                .cornerRadius(CornerRadius.large)
            } else {
                ForEach(amendmentNotes) { note in
                    NoteRowView(note: note, notesManager: notesManager)
                }
            }
        }
    }
}

// MARK: - Add Amendment Note View
struct AddAmendmentNoteView: View {
    let amendment: Amendment
    @ObservedObject var notesManager: NotesManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var content = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Context Header
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Adding note to:")
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                    
                    Text(amendment.title)
                        .font(.bodyMedium)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                }
                
                // Note Title
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Note Title")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextField("Enter a title for your note", text: $title)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                // Note Content
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Your Notes")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextEditor(text: $content)
                        .frame(minHeight: 150)
                        .padding(Spacing.sm)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                Spacer()
            }
            .padding(Spacing.lg)
            .navigationTitle("Add Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveNote()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveNote() {
        let note = UserNote(
            amendmentNumber: amendment.number,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: content.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        notesManager.addNote(note)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Timeline Note Views
struct AddTimelineNoteView: View {
    let event: HistoricalEvent
    @ObservedObject var notesManager: NotesManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var content = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Context Header
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Adding note to:")
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                    
                    Text(event.title)
                        .font(.bodyMedium)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                }
                
                // Note Title
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Note Title")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextField("Enter a title for your note", text: $title)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                // Note Content
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Your Notes")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextEditor(text: $content)
                        .frame(minHeight: 150)
                        .padding(Spacing.sm)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                Spacer()
            }
            .padding(Spacing.lg)
            .navigationTitle("Add Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveNote()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveNote() {
        let note = UserNote(
            timelineEventId: event.id.uuidString,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: content.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        notesManager.addNote(note)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Generic Add Note View
struct GenericAddNoteView: View {
    let title: String
    let context: String
    @ObservedObject var notesManager: NotesManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var noteTitle = ""
    @State private var content = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Context Header
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Adding note to:")
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                    
                    Text(context)
                        .font(.bodyMedium)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                }
                
                // Note Title
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Note Title")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextField("Enter a title for your note", text: $noteTitle)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                // Note Content
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Your Notes")
                        .font(.headline)
                        .foregroundColor(.primaryText)
                    
                    TextEditor(text: $content)
                        .frame(minHeight: 150)
                        .padding(Spacing.sm)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.medium)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                
                Spacer()
            }
            .padding(Spacing.lg)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveNote()
                    }
                    .disabled(noteTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveNote() {
        let note = UserNote(
            articleNumber: nil,
            sectionId: nil,
            amendmentNumber: nil,
            timelineEventId: nil,
            preambleNote: true,
            title: noteTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            content: content.trimmingCharacters(in: .whitespacesAndNewlines),
            snippet: String(ConstitutionData.preamble.prefix(100))
        )
        notesManager.addNote(note)
        presentationMode.wrappedValue.dismiss()
    }
}

#Preview {
    MyNotesTabView(
        article: ConstitutionData.articles[0],
        section: ConstitutionData.articles[0].sections[0],
        notesManager: NotesManager(),
        showingAddNote: .constant(false)
    )
}
