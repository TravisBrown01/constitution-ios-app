//
//  TimelineDeepLinkView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct TimelineDeepLinkView: View {
    let timelineEventId: String
    
    @State private var selectedEvent: HistoricalEvent?
    
    var body: some View {
        TimelineView()
            .onAppear {
                navigateToEvent()
            }
            .sheet(item: $selectedEvent) { event in
                EventDetailView(event: event)
            }
    }
    
    private func navigateToEvent() {
        if let event = TimelineData.events.first(where: { $0.id.uuidString == timelineEventId }) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                selectedEvent = event
            }
        }
    }
}

// Create initializers for UserNote and Bookmark with timeline events
extension TimelineDeepLinkView {
    init(note: UserNote) {
        self.timelineEventId = note.timelineEventId ?? ""
    }
    
    init(bookmark: Bookmark) {
        self.timelineEventId = bookmark.timelineEventId ?? ""
    }
}
