//
//  TimelineView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct TimelineView: View {
    @State private var selectedEvent: HistoricalEvent?
    @State private var scrollOffset: CGFloat = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: Spacing.lg) {
                    // Header
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Timeline")
                            .font(.largeTitle)
                            .foregroundColor(.primaryText)
                        
                        Text("Journey through America's constitutional history")
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.lg)
                    
                    // Timeline Events
                    ForEach(Array(TimelineData.events.enumerated()), id: \.element.id) { index, event in
                        TimelineEventView(
                            event: event,
                            isLeft: index % 2 == 0,
                            onTap: {
                                selectedEvent = event
                            }
                        )
                        .padding(.horizontal, Spacing.lg)
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.screenBackground)
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(item: $selectedEvent) { event in
            EventDetailView(event: event)
        }
    }
}

struct TimelineEventView: View {
    let event: HistoricalEvent
    let isLeft: Bool
    let onTap: () -> Void
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            if !isLeft {
                Spacer()
            }
            
            // Event Card
            Button(action: onTap) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    // Date Badge
                    HStack {
                        Text(event.year)
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, 4)
                            .background(event.category.color)
                            .cornerRadius(12)
                        
                        Spacer()
                        
                        Image(systemName: event.category.icon)
                            .foregroundColor(event.category.color)
                    }
                    
                    // Event Title
                    Text(event.title)
                        .font(.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(.primaryText)
                        .lineLimit(2)
                    
                    // Event Description
                    Text(event.shortDescription)
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                        .lineLimit(3)
                    
                    // Impact Badge
                    if !event.impact.isEmpty {
                        Text(event.impact)
                            .font(.caption)
                            .foregroundColor(event.category.color)
                            .padding(.top, 2)
                    }
                }
                .padding(Spacing.lg)
                .cardStyle()
                .frame(maxWidth: 280)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Timeline Line and Dot
            VStack {
                Circle()
                    .fill(event.category.color)
                    .frame(width: 12, height: 12)
                
                Rectangle()
                    .fill(Color.constitutionBlue.opacity(0.3))
                    .frame(width: 2, height: 40)
            }
            
            if isLeft {
                Spacer()
            }
        }
    }
}

struct EventDetailView: View {
    let event: HistoricalEvent
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var notesManager = NotesManager()
    @State private var showingAddNote = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Event Header
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                Text(event.year)
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(event.category.color)
                                
                                Text(event.title)
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primaryText)
                            }
                            
                            Spacer()
                            
                            Image(systemName: event.category.icon)
                                .font(.largeTitle)
                                .foregroundColor(event.category.color)
                        }
                        
                        Text(event.category.rawValue)
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.sm)
                            .background(event.category.color.opacity(0.1))
                            .cornerRadius(CornerRadius.small)
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Event Description
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("What Happened")
                            .sectionHeaderStyle()
                        
                        Text(event.fullDescription)
                            .constitutionTextStyle()
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Key Figures (if any)
                    if !event.keyFigures.isEmpty {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            Text("Key Figures")
                                .sectionHeaderStyle()
                            
                            ForEach(event.keyFigures, id: \.self) { figure in
                                HStack {
                                    Image(systemName: "person.circle.fill")
                                        .foregroundColor(event.category.color)
                                    
                                    Text(figure)
                                        .font(.bodyMedium)
                                        .foregroundColor(.primaryText)
                                    
                                    Spacer()
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Historical Impact
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Historical Impact")
                            .sectionHeaderStyle()
                        
                        Text(event.impact)
                            .constitutionTextStyle()
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Primary Sources (if any)
                    if !event.primarySources.isEmpty {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            Text("Primary Sources")
                                .sectionHeaderStyle()
                            
                            ForEach(event.primarySources, id: \.self) { source in
                                HStack {
                                    Image(systemName: "doc.text")
                                        .foregroundColor(event.category.color)
                                    
                                    Text(source)
                                        .font(.bodyMedium)
                                        .foregroundColor(.constitutionBlue)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.up.right")
                                        .font(.caption)
                                        .foregroundColor(.secondaryText)
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Related Constitutional Provisions
                    if !event.relatedProvisions.isEmpty {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            Text("Related Constitutional Provisions")
                                .sectionHeaderStyle()
                            
                            ForEach(event.relatedProvisions, id: \.self) { provision in
                                HStack {
                                    Image(systemName: "link")
                                        .foregroundColor(event.category.color)
                                    
                                    Text(provision)
                                        .font(.bodyMedium)
                                        .foregroundColor(.constitutionBlue)
                                    
                                    Spacer()
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.screenBackground)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Button(action: {
                            showingAddNote = true
                        }) {
                            Image(systemName: "note.text.badge.plus")
                                .foregroundColor(.constitutionBlue)
                        }
                        
                        Button(action: {
                            toggleBookmark()
                        }) {
                            Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                                .foregroundColor(.constitutionBlue)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddNote) {
            AddTimelineNoteView(event: event, notesManager: notesManager)
        }
    }
    
    private var isBookmarked: Bool {
        notesManager.isBookmarked(timelineEventId: event.id.uuidString)
    }
    
    private func toggleBookmark() {
        if isBookmarked {
            if let bookmark = notesManager.bookmarks.first(where: { 
                $0.timelineEventId == event.id.uuidString 
            }) {
                notesManager.deleteBookmark(bookmark)
            }
        } else {
            let bookmark = Bookmark(
                timelineEventId: event.id.uuidString,
                title: event.title,
                snippet: String(event.shortDescription.prefix(100))
            )
            notesManager.addBookmark(bookmark)
        }
    }
}

#Preview {
    TimelineView()
}
