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
    
    @State private var contextModalData: ArticleSectionData?
    @State private var amendmentModalData: Amendment?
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
    }
    
    private func navigateToContent() {
        if let amendmentNumber = amendmentNumber {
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
    }
    
    init(bookmark: Bookmark) {
        self.articleNumber = bookmark.articleNumber
        self.amendmentNumber = bookmark.amendmentNumber
        self.sectionNumber = bookmark.sectionNumber
    }
}
