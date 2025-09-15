//
//  ConstitutionDeepLinkView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct ConstitutionDeepLinkView: View {
    let articleNumber: Int?
    let amendmentNumber: Int?
    let sectionNumber: Int?
    let isPreambleNote: Bool
    
    @State private var contextModalData: ArticleSectionData?
    @State private var amendmentModalData: Amendment?
    @State private var showingPreambleModal = false
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ConstitutionExplorerView()
            .onAppear {
                navigateToContent()
            }
            .sheet(item: $contextModalData) { data in
                ConstitutionContextView(article: data.article, section: data.section)
            }
            .sheet(item: $amendmentModalData) { amendment in
                AmendmentContextView(amendment: amendment)
            }
            .sheet(isPresented: $showingPreambleModal) {
                PreambleConstitutionContextView()
            }
    }
    
    private func navigateToContent() {
        if isPreambleNote {
            // Navigate to preamble
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showingPreambleModal = true
            }
        } else if let amendmentNumber = amendmentNumber {
            // Navigate to amendment
            if let amendment = ConstitutionData.amendments.first(where: { $0.number == amendmentNumber }) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    amendmentModalData = amendment
                }
            }
        } else if let articleNumber = articleNumber {
            // Navigate to article section
            if let article = ConstitutionData.articles.first(where: { $0.number == articleNumber }) {
                if let sectionNumber = sectionNumber,
                   let section = article.sections.first(where: { $0.number == sectionNumber }) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        contextModalData = ArticleSectionData(article: article, section: section)
                    }
                } else if let firstSection = article.sections.first {
                    // If no specific section, show the first section of the article
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        contextModalData = ArticleSectionData(article: article, section: firstSection)
                    }
                }
            }
        }
    }
}

// Create initializers for UserNote and Bookmark
extension ConstitutionDeepLinkView {
    init(note: UserNote) {
        self.articleNumber = note.articleNumber
        self.amendmentNumber = note.amendmentNumber
        self.sectionNumber = note.sectionNumber
        self.isPreambleNote = note.preambleNote
    }
    
    init(bookmark: Bookmark) {
        self.articleNumber = bookmark.articleNumber
        self.amendmentNumber = bookmark.amendmentNumber
        self.sectionNumber = bookmark.sectionNumber
        self.isPreambleNote = false // Bookmarks don't support preamble yet
    }
}
