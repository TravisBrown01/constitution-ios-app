//
//  ConstitutionExplorerView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

// Helper struct to make the article-section combination identifiable for sheet presentation
struct ArticleSectionData: Identifiable {
    let id = UUID()
    let article: ConstitutionArticle
    let section: ConstitutionSection
}

struct ConstitutionExplorerView: View {
    @State private var contextModalData: ArticleSectionData?
    @State private var amendmentModalData: Amendment?
    @State private var showingPreambleModal = false
    @State private var searchText = ""
    @State private var isSearching = false
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    private var filteredArticles: [ConstitutionArticle] {
        if searchText.isEmpty {
            return ConstitutionData.articles
        } else {
            return ConstitutionData.articles.compactMap { article in
                let matchingSections = article.sections.filter { section in
                    section.title.localizedCaseInsensitiveContains(searchText) ||
                    section.content.localizedCaseInsensitiveContains(searchText)
                }
                
                if article.title.localizedCaseInsensitiveContains(searchText) ||
                   article.subtitle.localizedCaseInsensitiveContains(searchText) ||
                   !matchingSections.isEmpty {
                    return ConstitutionArticle(
                        number: article.number,
                        title: article.title,
                        subtitle: article.subtitle,
                        sections: matchingSections.isEmpty ? article.sections : matchingSections
                    )
                }
                return nil
            }
        }
    }
    
    private var filteredAmendments: [Amendment] {
        if searchText.isEmpty {
            return ConstitutionData.amendments
        } else {
            return ConstitutionData.amendments.filter { amendment in
                amendment.title.localizedCaseInsensitiveContains(searchText) ||
                amendment.text.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(alignment: .leading, spacing: Spacing.lg) {
                    // Preamble
                    ConstitutionPreambleView(onTap: {
                        showingPreambleModal = true
                    })
                    
                    // Search Results or Full Content
                    if !searchText.isEmpty {
                        // Search Results
                        if !filteredArticles.isEmpty {
                            Text("Articles")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.constitutionBlue)
                                .padding(.horizontal, Spacing.lg)
                            
                            ForEach(filteredArticles) { article in
                                ConstitutionArticleView(
                                    article: article,
                                    onSectionTap: { section in
                                        // Set modal data directly - no separate state variables
                                        contextModalData = ArticleSectionData(article: article, section: section)
                                    }
                                )
                            }
                        }
                        
                        if !filteredAmendments.isEmpty {
                            Text("Amendments")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.constitutionBlue)
                                .padding(.horizontal, Spacing.lg)
                                .padding(.top, filteredArticles.isEmpty ? 0 : Spacing.lg)
                            
                            ForEach(filteredAmendments) { amendment in
                                AmendmentRowView(amendment: amendment, onTap: {
                                    // Set modal data directly - no separate state variables
                                    amendmentModalData = amendment
                                })
                                .padding(.horizontal, Spacing.lg)
                            }
                        }
                        
                        if filteredArticles.isEmpty && filteredAmendments.isEmpty {
                            VStack(spacing: Spacing.md) {
                                Image(systemName: "magnifyingglass")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondaryText)
                                
                                Text("No Results Found")
                                    .font(.headline)
                                    .foregroundColor(.primaryText)
                                
                                Text("Try different search terms")
                                    .font(.bodyMedium)
                                    .foregroundColor(.secondaryText)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.xl)
                        }
                    } else {
                        // Full Constitution Content
                        // Articles
                        ForEach(ConstitutionData.articles) { article in
                            ConstitutionArticleView(
                                article: article,
                                onSectionTap: { section in
                                    // Set modal data directly - no separate state variables
                                    contextModalData = ArticleSectionData(article: article, section: section)
                                }
                            )
                        }
                        
                        // Amendments Section
                        AmendmentsView(
                            onAmendmentTap: { amendment in
                                // Set modal data directly - no separate state variables
                                amendmentModalData = amendment
                            }
                        )
                    }
                }
                .padding(Spacing.lg)
            }
            .background(Color.screenBackground)
            .navigationTitle("Constitution Explorer")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search the Constitution...")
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
}

struct ConstitutionPreambleView: View {
    let onTap: () -> Void
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("The Constitution of the United States")
                .font(.constitutionTitle)
                .foregroundColor(.constitutionBlue)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            
            Button(action: onTap) {
                Text(ConstitutionData.preamble)
                    .constitutionTextStyleDynamic(fontSize: fontSize)
                    .padding(Spacing.lg)
                    .cardStyle()
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

struct ConstitutionArticleView: View {
    let article: ConstitutionArticle
    let onSectionTap: (ConstitutionSection) -> Void
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            // Article Header
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(article.title)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.constitutionBlue)
                        
                        Text(article.subtitle)
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .foregroundColor(.constitutionBlue)
                        .rotationEffect(.degrees(isExpanded ? 0 : -90))
                }
                .padding(Spacing.lg)
                .cardStyle()
            }
            .buttonStyle(PlainButtonStyle())
            
            // Article Content (Collapsible)
            if isExpanded {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    ForEach(article.sections) { section in
                        ConstitutionSectionView(
                            section: section,
                            onTap: {
                                onSectionTap(section)
                            }
                        )
                    }
                }
                .transition(.opacity.combined(with: .slide))
            }
        }
    }
}

struct ConstitutionSectionView: View {
    let section: ConstitutionSection
    let onTap: () -> Void
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if !section.title.isEmpty {
                    HStack {
                        Text(section.title)
                            .font(.headline)
                            .foregroundColor(.constitutionBlue)
                        
                        Spacer()
                        
                        Image(systemName: "info.circle")
                            .foregroundColor(.constitutionBlue.opacity(0.6))
                            .font(.caption)
                    }
                }
                
                Text(section.content)
                    .constitutionTextStyleDynamic(fontSize: fontSize)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                
                if section.content.count > 200 {
                    HStack {
                        Spacer()
                        Text("Tap to read more...")
                            .font(.caption)
                            .foregroundColor(.constitutionBlue)
                            .italic()
                    }
                }
                
                if let clause = section.clause {
                    HStack {
                        Spacer()
                        Text(clause)
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                            .italic()
                    }
                }
            }
            .padding(Spacing.lg)
            .cardStyle()
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .stroke(Color.constitutionBlue.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ConstitutionContextView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var notesManager = NotesManager()
    @State private var selectedTab = 0
    @State private var showingAddNote = false
    @State private var showingFullTextReader = false
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    private let tabs = ["Original Intent", "Historical Context", "Key Debates", "Modern Relevance", "My Notes"]
    
    var body: some View {
        NavigationView {
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(alignment: .leading, spacing: Spacing.xl) {
                    // Section Header
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(article.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.constitutionBlue)
                                
                                if !section.title.isEmpty {
                                    Text(section.title)
                                        .font(.headline)
                                        .foregroundColor(.primaryText)
                                }
                                
                                if let clause = section.clause {
                                    Text(clause)
                                        .font(.bodyMedium)
                                        .foregroundColor(.secondaryText)
                                        .italic()
                                }
                            }
                            
                            Spacer()
                        }
                        
                        // Section Content Preview
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text(section.content)
                                .constitutionTextStyleDynamic(fontSize: fontSize)
                                .multilineTextAlignment(.leading)
                                .lineLimit(4)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(Spacing.lg)
                                .background(Color.cardBackground)
                                .cornerRadius(CornerRadius.medium)
                            
                            // Read Full Text Button
                            Button(action: {
                                showingFullTextReader = true
                            }) {
                                HStack {
                                    Image(systemName: "doc.text.magnifyingglass")
                                        .font(.system(size: 16, weight: .medium))
                                    Text("Read Full Text")
                                        .font(.bodyMedium)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(.constitutionBlue)
                                .padding(.horizontal, Spacing.lg)
                                .padding(.vertical, Spacing.md)
                                .background(Color.constitutionBlue.opacity(0.1))
                                .cornerRadius(CornerRadius.medium)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Tab Selection
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(0..<tabs.count, id: \.self) { index in
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedTab = index
                                    }
                                }) {
                                    Text(tabs[index])
                                        .font(.bodyMedium)
                                        .fontWeight(selectedTab == index ? .semibold : .regular)
                                        .padding(.horizontal, Spacing.lg)
                                        .padding(.vertical, Spacing.md)
                                        .background(
                                            selectedTab == index ? Color.constitutionBlue : Color.clear
                                        )
                                        .foregroundColor(
                                            selectedTab == index ? .white : .constitutionBlue
                                        )
                                        .cornerRadius(CornerRadius.medium)
                                }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Content - Now part of the unified scroll
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        switch selectedTab {
                        case 0:
                            OriginalIntentView(article: article, section: section)
                        case 1:
                            HistoricalContextView(article: article, section: section)
                        case 2:
                            KeyDebatesView(article: article, section: section)
                        case 3:
                            ModernRelevanceView(article: article, section: section)
                        case 4:
                            MyNotesTabView(
                                article: article, 
                                section: section, 
                                notesManager: notesManager,
                                showingAddNote: $showingAddNote
                            )
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.bottom, Spacing.xl) // Extra bottom padding for comfortable scrolling
                }
            }
            .background(Color.screenBackground)
            .navigationTitle("Constitutional Context")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .font(.bodyLarge)
                    .foregroundColor(.constitutionBlue)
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
            AddNoteView(
                article: article,
                section: section,
                notesManager: notesManager
            )
        }
        .sheet(isPresented: $showingFullTextReader) {
            FullTextReaderView(
                title: "\(article.title) - \(section.title)",
                content: section.content
            )
        }
    }
    
    private var isBookmarked: Bool {
        notesManager.isBookmarked(
            articleNumber: article.number,
            sectionNumber: section.number
        )
    }
    
    private func toggleBookmark() {
        if isBookmarked {
            if let bookmark = notesManager.bookmarks.first(where: { 
                $0.articleNumber == article.number && $0.sectionNumber == section.number 
            }) {
                notesManager.deleteBookmark(bookmark)
            }
        } else {
            let bookmark = Bookmark(
                articleNumber: article.number,
                sectionNumber: section.number,
                title: section.title.isEmpty ? article.title : section.title,
                snippet: String(section.content.prefix(100))
            )
            notesManager.addBookmark(bookmark)
        }
    }
}

// MARK: - Amendments Section
struct AmendmentsView: View {
    let onAmendmentTap: (Amendment) -> Void
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            // Amendments Header
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Amendments")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.constitutionBlue)
                        
                        Text("The Bill of Rights and Additional Amendments")
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .foregroundColor(.constitutionBlue)
                        .rotationEffect(.degrees(isExpanded ? 0 : -90))
                }
                .padding(Spacing.lg)
                .cardStyle()
            }
            .buttonStyle(PlainButtonStyle())
            
            // Amendments Content (Collapsible)
            if isExpanded {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    // Bill of Rights Section
                    Text("Bill of Rights (1791)")
                        .font(.headline)
                        .foregroundColor(.constitutionBlue)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.md)
                    
                    ForEach(ConstitutionData.amendments.filter { $0.category == .billOfRights }) { amendment in
                        AmendmentRowView(amendment: amendment, onTap: {
                            onAmendmentTap(amendment)
                        })
                    }
                    
                    // Civil War Amendments
                    if !ConstitutionData.amendments.filter({ $0.category == .civilWar }).isEmpty {
                        Text("Civil War Amendments")
                            .font(.headline)
                            .foregroundColor(.constitutionBlue)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.lg)
                        
                        ForEach(ConstitutionData.amendments.filter { $0.category == .civilWar }) { amendment in
                            AmendmentRowView(amendment: amendment, onTap: {
                                onAmendmentTap(amendment)
                            })
                        }
                    }
                    
                    // Progressive Era Amendments
                    if !ConstitutionData.amendments.filter({ $0.category == .progressive }).isEmpty {
                        Text("Progressive Era Amendments")
                            .font(.headline)
                            .foregroundColor(.constitutionBlue)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.lg)
                        
                        ForEach(ConstitutionData.amendments.filter { $0.category == .progressive }) { amendment in
                            AmendmentRowView(amendment: amendment, onTap: {
                                onAmendmentTap(amendment)
                            })
                        }
                    }
                    
                    // Modern Era Amendments
                    if !ConstitutionData.amendments.filter({ $0.category == .modern }).isEmpty {
                        Text("Modern Era Amendments")
                            .font(.headline)
                            .foregroundColor(.constitutionBlue)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.lg)
                        
                        ForEach(ConstitutionData.amendments.filter { $0.category == .modern }) { amendment in
                            AmendmentRowView(amendment: amendment, onTap: {
                                onAmendmentTap(amendment)
                            })
                        }
                    }
                }
                .transition(.opacity.combined(with: .slide))
            }
        }
    }
}

struct AmendmentRowView: View {
    let amendment: Amendment
    let onTap: () -> Void
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack {
                    Text(amendment.title)
                        .font(.headline)
                        .foregroundColor(.constitutionBlue)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Image(systemName: "info.circle")
                            .foregroundColor(.constitutionBlue.opacity(0.6))
                            .font(.caption)
                        
                        Text(amendment.ratifiedDate)
                            .font(.caption2)
                            .foregroundColor(.secondaryText)
                    }
                }
                
                Text(amendment.text)
                    .constitutionTextStyleDynamic(fontSize: fontSize)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                
                if amendment.text.count > 200 {
                    HStack {
                        Spacer()
                        Text("Tap to read more...")
                            .font(.caption)
                            .foregroundColor(.constitutionBlue)
                            .italic()
                    }
                }
            }
            .padding(Spacing.lg)
            .cardStyle()
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .stroke(Color.foundersGold.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AmendmentContextView: View {
    let amendment: Amendment
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var notesManager = NotesManager()
    @State private var selectedTab = 0
    @State private var showingAddNote = false
    @State private var showingFullTextReader = false
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    private let tabs = ["Amendment Text", "Historical Context", "Key Cases", "Modern Impact", "My Notes"]
    
    var body: some View {
        NavigationView {
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(alignment: .leading, spacing: Spacing.xl) {
                    // Amendment Header
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(amendment.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.constitutionBlue)
                                
                                Text("Ratified: \(amendment.ratifiedDate)")
                                    .font(.bodyMedium)
                                    .foregroundColor(.secondaryText)
                                
                                Text(amendment.category.displayName)
                                    .font(.bodySmall)
                                    .foregroundColor(.foundersGold)
                                    .fontWeight(.semibold)
                            }
                            
                            Spacer()
                        }
                        
                        // Amendment Text Preview
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text(amendment.text)
                                .constitutionTextStyleDynamic(fontSize: fontSize)
                                .multilineTextAlignment(.leading)
                                .lineLimit(4)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(Spacing.lg)
                                .background(Color.cardBackground)
                                .cornerRadius(CornerRadius.medium)
                            
                            // Read Full Text Button
                            Button(action: {
                                showingFullTextReader = true
                            }) {
                                HStack {
                                    Image(systemName: "doc.text.magnifyingglass")
                                        .font(.system(size: 16, weight: .medium))
                                    Text("Read Full Text")
                                        .font(.bodyMedium)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(.constitutionBlue)
                                .padding(.horizontal, Spacing.lg)
                                .padding(.vertical, Spacing.md)
                                .background(Color.constitutionBlue.opacity(0.1))
                                .cornerRadius(CornerRadius.medium)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Tab Selection
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(0..<tabs.count, id: \.self) { index in
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedTab = index
                                    }
                                }) {
                                    Text(tabs[index])
                                        .font(.bodyMedium)
                                        .fontWeight(selectedTab == index ? .semibold : .regular)
                                        .padding(.horizontal, Spacing.lg)
                                        .padding(.vertical, Spacing.md)
                                        .background(
                                            selectedTab == index ? Color.constitutionBlue : Color.clear
                                        )
                                        .foregroundColor(
                                            selectedTab == index ? .white : .constitutionBlue
                                        )
                                        .cornerRadius(CornerRadius.medium)
                                }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Content - Now part of the unified scroll
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        switch selectedTab {
                        case 0:
                            AmendmentTextView(amendment: amendment)
                        case 1:
                            AmendmentHistoricalContextView(amendment: amendment)
                        case 2:
                            AmendmentKeyCasesView(amendment: amendment)
                        case 3:
                            AmendmentModernImpactView(amendment: amendment)
                        case 4:
                            MyAmendmentNotesTabView(
                                amendment: amendment,
                                notesManager: notesManager,
                                showingAddNote: $showingAddNote
                            )
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.bottom, Spacing.xl) // Extra bottom padding for comfortable scrolling
                }
            }
            .background(Color.screenBackground)
            .navigationTitle("Amendment Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .font(.bodyLarge)
                    .foregroundColor(.constitutionBlue)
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
                            toggleAmendmentBookmark()
                        }) {
                            Image(systemName: isAmendmentBookmarked ? "bookmark.fill" : "bookmark")
                                .foregroundColor(.constitutionBlue)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddNote) {
            AddAmendmentNoteView(
                amendment: amendment,
                notesManager: notesManager
            )
        }
        .sheet(isPresented: $showingFullTextReader) {
            FullTextReaderView(
                title: amendment.title,
                content: amendment.text
            )
        }
    }
    
    private var isAmendmentBookmarked: Bool {
        notesManager.isBookmarked(amendmentNumber: amendment.number)
    }
    
    private func toggleAmendmentBookmark() {
        if isAmendmentBookmarked {
            if let bookmark = notesManager.bookmarks.first(where: { 
                $0.amendmentNumber == amendment.number 
            }) {
                notesManager.deleteBookmark(bookmark)
            }
        } else {
            let bookmark = Bookmark(
                amendmentNumber: amendment.number,
                title: amendment.title,
                snippet: String(amendment.text.prefix(100))
            )
            notesManager.addBookmark(bookmark)
        }
    }
}

// Amendment Context Views
struct AmendmentTextView: View {
    let amendment: Amendment
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Complete Amendment Text")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.constitutionBlue)
            
            Text(amendment.text)
                .constitutionTextStyleDynamic(fontSize: fontSize)
                .padding(Spacing.lg)
                .background(Color.cardBackground)
                .cornerRadius(CornerRadius.large)
            
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Amendment Details")
                    .font(.headline)
                    .foregroundColor(.constitutionBlue)
                
                HStack {
                    Text("Category:")
                        .fontWeight(.semibold)
                    Text(amendment.category.displayName)
                        .foregroundColor(.foundersGold)
                }
                
                HStack {
                    Text("Ratified:")
                        .fontWeight(.semibold)
                    Text(amendment.ratifiedDate)
                }
                
                HStack(alignment: .top) {
                    Text("Number:")
                        .fontWeight(.semibold)
                    Text("\(amendment.number)")
                }
            }
            .padding(Spacing.lg)
            .cardStyle()
        }
    }
}

struct AmendmentHistoricalContextView: View {
    let amendment: Amendment
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Historical Context")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.constitutionBlue)
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "book.closed")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Historical Analysis Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("We're developing comprehensive historical context for each amendment, including biblical foundations and natural law principles.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

struct AmendmentKeyCasesView: View {
    let amendment: Amendment
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Key Supreme Court Cases")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.constitutionBlue)
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "building.columns")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Case Law Analysis Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("Important Supreme Court cases and their impact on constitutional interpretation are being compiled.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

struct AmendmentModernImpactView: View {
    let amendment: Amendment
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Modern Impact & Applications")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.constitutionBlue)
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "newspaper")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Modern Applications Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("Contemporary applications and current debates surrounding this amendment are being developed.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

struct AmendmentCommentaryView: View {
    let amendment: Amendment
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Expert Commentary")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.constitutionBlue)
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "video.and.waveform")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Video Commentary Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("Expert video commentary and scholarly analysis are being curated for each amendment.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

// Context Panel Content Views
struct OriginalIntentView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Original Intent")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Text("The Framers intended this provision to establish clear boundaries between federal and state authority, ensuring that power remained distributed and accountable to the people.")
                    .constitutionTextStyle()
                
                QuoteView(
                    quote: "The powers delegated by the proposed Constitution to the federal government are few and defined.",
                    author: "James Madison",
                    source: "Federalist 45"
                )
            }
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "book.closed")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Detailed Analysis Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("We're working on comprehensive biblical and historical context for each constitutional provision.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

struct HistoricalContextView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Historical Influences")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Text("This principle draws from biblical concepts of limited government and natural law, particularly influenced by:")
                    .constitutionTextStyle()
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    HStack(alignment: .top) {
                        Text("•")
                        Text("Deuteronomy 17:18-20 - Kings bound by God's law")
                    }
                    HStack(alignment: .top) {
                        Text("•")
                        Text("John Locke's Second Treatise on Government")
                    }
                    HStack(alignment: .top) {
                        Text("•")
                        Text("Montesquieu's Spirit of the Laws")
                    }
                }
                .font(.bodyMedium)
                .foregroundColor(.primaryText)
            }
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "scroll")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Biblical Foundations Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("Detailed connections to Scripture and natural law principles are being developed.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

struct KeyDebatesView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Key Constitutional Debates")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Text("During the Constitutional Convention, this provision sparked intense debate between Federalists and Anti-Federalists:")
                    .constitutionTextStyle()
                
                VStack(alignment: .leading, spacing: Spacing.md) {
                    DebatePointView(
                        position: "Federalist View",
                        argument: "Necessary for effective national governance",
                        color: .constitutionBlue
                    )
                    
                    DebatePointView(
                        position: "Anti-Federalist Concern",
                        argument: "Risk of federal overreach and tyranny",
                        color: .libertyRed
                    )
                }
            }
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "person.2.badge.gearshape")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Debate Analysis Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("Comprehensive debate analysis with primary source quotes is in development.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

struct ModernRelevanceView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("What This Means Today")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                Text("This constitutional principle remains relevant in contemporary debates about:")
                    .constitutionTextStyle()
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    ModernIssueView(
                        issue: "Federal vs. State Authority",
                        example: "Healthcare mandates, education policy"
                    )
                    
                    ModernIssueView(
                        issue: "Individual Rights",
                        example: "Privacy, religious liberty, free speech"
                    )
                    
                    ModernIssueView(
                        issue: "Economic Regulation",
                        example: "Commerce clause interpretation"
                    )
                }
            }
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "newspaper")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Current Applications Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("Modern case studies and current event analysis are being prepared.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

struct CommentaryView: View {
    let article: ConstitutionArticle
    let section: ConstitutionSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Expert Commentary")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.constitutionBlue)
                
                // Video placeholder
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .fill(Color.constitutionBlue.opacity(0.1))
                    .frame(height: 120)
                    .overlay(
                        VStack {
                            Image(systemName: "play.circle.fill")
                                .font(.largeTitle)
                                .foregroundColor(.constitutionBlue)
                            Text("Constitutional Scholar Commentary")
                                .font(.bodySmall)
                                .foregroundColor(.secondaryText)
                        }
                    )
                
                Text("Additional Resources")
                    .font(.headline)
                    .foregroundColor(.constitutionBlue)
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    ResourceLinkView(title: "Federalist Papers Analysis", type: "PDF")
                    ResourceLinkView(title: "Supreme Court Cases", type: "Database")
                    ResourceLinkView(title: "Historical Documents", type: "Archive")
                }
            }
            
            // Coming Soon Notice
            VStack(spacing: Spacing.sm) {
                Image(systemName: "video.and.waveform")
                    .font(.largeTitle)
                    .foregroundColor(.secondaryText)
                
                Text("Video Commentary Coming Soon")
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text("Expert video commentary and additional resources are being curated.")
                    .font(.bodyMedium)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.xl)
            .background(Color.cardBackground)
            .cornerRadius(CornerRadius.large)
        }
    }
}

// Helper Views
struct DebatePointView: View {
    let position: String
    let argument: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(position)
                .font(.bodyLarge)
                .fontWeight(.semibold)
                .foregroundColor(color)
            
            Text(argument)
                .font(.bodyMedium)
                .foregroundColor(.primaryText)
        }
        .padding(Spacing.md)
        .background(color.opacity(0.1))
        .cornerRadius(CornerRadius.small)
    }
}

struct ModernIssueView: View {
    let issue: String
    let example: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(issue)
                .font(.bodyMedium)
                .fontWeight(.semibold)
                .foregroundColor(.constitutionBlue)
            
            Text(example)
                .font(.bodySmall)
                .foregroundColor(.secondaryText)
        }
        .padding(.vertical, Spacing.xs)
    }
}

struct ResourceLinkView: View {
    let title: String
    let type: String
    
    var body: some View {
        HStack {
            Image(systemName: "doc.text")
                .foregroundColor(.constitutionBlue)
            
            Text(title)
                .font(.bodyMedium)
                .foregroundColor(.constitutionBlue)
            
            Spacer()
            
            Text(type)
                .font(.caption)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, 2)
                .background(Color.constitutionBlue.opacity(0.1))
                .cornerRadius(4)
                .foregroundColor(.constitutionBlue)
        }
        .padding(.vertical, Spacing.xs)
    }
}

// MARK: - Full Text Reader View
struct FullTextReaderView: View {
    let title: String
    let content: String
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    var body: some View {
        NavigationView {
            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Title Header
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text(title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.constitutionBlue)
                            .multilineTextAlignment(.leading)
                        
                        Divider()
                            .background(Color.constitutionBlue.opacity(0.3))
                    }
                    
                    // Full Text Content
                    Text(content)
                        .constitutionTextStyleDynamic(fontSize: fontSize)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .lineSpacing(6) // Extra line spacing for comfortable reading
                        .padding(.bottom, Spacing.xl) // Extra bottom padding
                }
                .padding(Spacing.xl) // Generous padding for comfortable reading
            }
            .background(Color.screenBackground)
            .navigationTitle("Full Text")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .font(.bodyLarge)
                    .foregroundColor(.constitutionBlue)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            // Share functionality could be added here
                        }) {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                        
                        Button(action: {
                            // Print functionality could be added here
                        }) {
                            Label("Print", systemImage: "printer")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.constitutionBlue)
                    }
                }
            }
        }
    }
}

// MARK: - Preamble Constitutional Context View
struct PreambleConstitutionContextView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var notesManager = NotesManager()
    @State private var selectedTab = 0
    @State private var showingAddNote = false
    @State private var showingFullTextReader = false
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    let tabs = ["Original Intent", "Historical Context", "Key Debates", "What This Means Today", "My Notes"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Header with Preamble info
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                Text("Preamble")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.constitutionBlue)
                                
                                Text("The Constitution of the United States")
                                    .font(.bodyMedium)
                                    .foregroundColor(.secondaryText)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "doc.text.fill")
                                .font(.largeTitle)
                                .foregroundColor(.constitutionBlue)
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Preamble Text Preview with Read Full Text button
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Full Text")
                            .sectionHeaderStyle()
                        
                        Text(ConstitutionData.preamble)
                            .constitutionTextStyleDynamic(fontSize: fontSize)
                            .lineLimit(4)
                        
                        Button(action: {
                            showingFullTextReader = true
                        }) {
                            HStack {
                                Image(systemName: "doc.text")
                                    .font(.bodyMedium)
                                    .fontWeight(.medium)
                                Text("Read Full Text")
                                    .font(.bodyMedium)
                                    .fontWeight(.medium)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(.constitutionBlue)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.vertical, Spacing.md)
                            .background(Color.cardBackground)
                            .cornerRadius(CornerRadius.medium)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Tab Selection
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.md) {
                            ForEach(0..<tabs.count, id: \.self) { index in
                                Button(action: {
                                    selectedTab = index
                                }) {
                                    Text(tabs[index])
                                        .font(.bodyMedium)
                                        .fontWeight(selectedTab == index ? .semibold : .regular)
                                        .foregroundColor(selectedTab == index ? .white : .constitutionBlue)
                                        .padding(.horizontal, Spacing.lg)
                                        .padding(.vertical, Spacing.sm)
                                        .background(selectedTab == index ? Color.constitutionBlue : Color.clear)
                                        .cornerRadius(CornerRadius.large)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: CornerRadius.large)
                                                .stroke(Color.constitutionBlue, lineWidth: selectedTab == index ? 0 : 1)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Tab Content
                    Group {
                        switch selectedTab {
                        case 0: // Original Intent
                            PreambleOriginalIntentView()
                        case 1: // Historical Context
                            PreambleHistoricalContextView()
                        case 2: // Key Debates
                            PreambleKeyDebatesView()
                        case 3: // What This Means Today
                            PreambleWhatThisMeansTodayView()
                        case 4: // My Notes
                            PreambleNotesView(notesManager: notesManager)
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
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
                    Button(action: {
                        showingAddNote = true
                    }) {
                        Image(systemName: "note.text.badge.plus")
                            .foregroundColor(.constitutionBlue)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddNote) {
            AddPreambleNoteView(notesManager: notesManager)
        }
        .sheet(isPresented: $showingFullTextReader) {
            PreambleFullTextReaderView()
        }
    }
}

// MARK: - Preamble Context Tab Views
struct PreambleOriginalIntentView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Original Intent")
                .sectionHeaderStyle()
            
            Text("The Preamble establishes the foundational principles and purposes of the Constitution. The Framers intended it to serve as an introduction that explains the source of governmental authority ('We the People') and outlines the fundamental objectives of the new government.")
                .constitutionTextStyle()
            
            Text("Key Purposes")
                .font(.bodyLarge)
                .fontWeight(.semibold)
                .foregroundColor(.constitutionBlue)
                .padding(.top, Spacing.md)
            
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("• **Form a more perfect Union** - Improve upon the Articles of Confederation")
                Text("• **Establish Justice** - Create a fair and impartial legal system")
                Text("• **Insure domestic Tranquility** - Maintain peace within the nation")
                Text("• **Provide for the common Defence** - Protect against external threats")
                Text("• **Promote the general Welfare** - Support the common good")
                Text("• **Secure the Blessings of Liberty** - Protect freedom for future generations")
            }
            .font(.bodyMedium)
            .foregroundColor(.primaryText)
        }
    }
}

struct PreambleHistoricalContextView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Historical Context")
                .sectionHeaderStyle()
            
            Text("The Preamble was crafted during the Constitutional Convention of 1787, as the Framers sought to replace the failed Articles of Confederation. The language reflects the influence of Enlightenment philosophy, particularly the concept of popular sovereignty and social contract theory.")
                .constitutionTextStyle()
            
            Text("Influences")
                .font(.bodyLarge)
                .fontWeight(.semibold)
                .foregroundColor(.constitutionBlue)
                .padding(.top, Spacing.md)
            
            Text("The phrase 'We the People' was revolutionary, establishing that government derives its authority from the consent of the governed rather than from divine right or hereditary rule. This concept drew from John Locke's Second Treatise of Government and reflected the American experience with self-governance.")
                .constitutionTextStyle()
        }
    }
}

struct PreambleKeyDebatesView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Key Debates")
                .sectionHeaderStyle()
            
            Text("The Preamble sparked several important debates during ratification:")
                .constitutionTextStyle()
            
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("'We the People' vs. 'We the States'")
                        .font(.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                    
                    Text("Anti-Federalists argued that the Constitution should begin with 'We the States' to emphasize state sovereignty. The Framers' choice of 'We the People' signaled a shift toward national unity and popular sovereignty.")
                        .constitutionTextStyle()
                }
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("General Welfare Clause")
                        .font(.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                    
                    Text("The phrase 'promote the general Welfare' became a source of debate about the scope of federal power. Some argued it granted broad authority, while others insisted it was limited to the enumerated powers that follow.")
                        .constitutionTextStyle()
                }
            }
        }
    }
}

struct PreambleWhatThisMeansTodayView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("What This Means Today")
                .sectionHeaderStyle()
            
            Text("The Preamble remains highly relevant to modern constitutional interpretation and American civic life:")
                .constitutionTextStyle()
            
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Popular Sovereignty")
                        .font(.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                    
                    Text("'We the People' continues to affirm that all governmental authority comes from the citizens. This principle underlies democratic participation, voting rights, and civilian control of government.")
                        .constitutionTextStyle()
                }
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Constitutional Purpose")
                        .font(.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(.constitutionBlue)
                    
                    Text("Courts often reference the Preamble when interpreting the Constitution's overall purpose and spirit, though it doesn't grant specific powers. It provides context for understanding the document's goals and values.")
                        .constitutionTextStyle()
                }
            }
        }
    }
}

struct PreambleNotesView: View {
    let notesManager: NotesManager
    
    var preambleNotes: [UserNote] {
        notesManager.notes.filter { $0.preambleNote }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("My Notes")
                .sectionHeaderStyle()
            
            if preambleNotes.isEmpty {
                VStack(spacing: Spacing.md) {
                    Image(systemName: "note.text")
                        .font(.largeTitle)
                        .foregroundColor(.secondaryText)
                    
                    Text("No notes yet")
                        .font(.bodyMedium)
                        .foregroundColor(.secondaryText)
                    
                    Text("Tap the + button to add your first note about the Preamble")
                        .font(.bodySmall)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.xl)
            } else {
                ForEach(preambleNotes) { note in
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        HStack {
                            Text(note.title)
                                .font(.bodyMedium)
                                .fontWeight(.semibold)
                                .foregroundColor(.constitutionBlue)
                            
                            Spacer()
                            
                            Text(note.createdDate, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                        }
                        
                        Text(note.content)
                            .font(.bodyMedium)
                            .foregroundColor(.primaryText)
                    }
                    .padding(Spacing.md)
                    .background(Color.cardBackground)
                    .cornerRadius(CornerRadius.medium)
                }
            }
        }
    }
}

struct PreambleFullTextReaderView: View {
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("fontSize") private var fontSize: Double = 16.0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("Preamble")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.constitutionBlue)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(ConstitutionData.preamble)
                        .constitutionTextStyleDynamic(fontSize: fontSize)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, Spacing.xl)
                }
                .padding(Spacing.xl)
            }
            .background(Color.screenBackground)
            .navigationTitle("Full Text")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Add Preamble Note View
struct AddPreambleNoteView: View {
    let notesManager: NotesManager
    @Environment(\.presentationMode) var presentationMode
    @State private var noteText = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Add Note")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primaryText)
                    
                    Text("Preamble")
                        .font(.bodyMedium)
                        .foregroundColor(.secondaryText)
                }
                .padding(.horizontal, Spacing.lg)
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Your Note")
                        .font(.bodyMedium)
                        .fontWeight(.medium)
                        .foregroundColor(.primaryText)
                    
                    TextEditor(text: $noteText)
                        .padding(Spacing.md)
                        .background(Color.cardBackground)
                        .cornerRadius(CornerRadius.medium)
                        .frame(minHeight: 120)
                }
                .padding(.horizontal, Spacing.lg)
                
                Spacer()
                
                Button(action: {
                    let note = UserNote(
                        articleNumber: nil,
                        sectionId: nil,
                        amendmentNumber: nil,
                        timelineEventId: nil,
                        preambleNote: true,
                        title: "Preamble",
                        content: noteText,
                        snippet: String(ConstitutionData.preamble.prefix(100))
                    )
                    notesManager.addNote(note)
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Save Note")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.constitutionBlue)
                    .foregroundColor(.white)
                    .cornerRadius(CornerRadius.medium)
                }
                .padding(.horizontal, Spacing.lg)
                .disabled(noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.vertical, Spacing.lg)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ConstitutionExplorerView()
}
