//
//  QuoteView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct QuoteView: View {
    let quote: String
    let author: String
    let source: String?
    let isInspirational: Bool
    
    init(quote: String, author: String, source: String? = nil, isInspirational: Bool = false) {
        self.quote = quote
        self.author = author
        self.source = source
        self.isInspirational = isInspirational
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            // Quote mark and text
            HStack(alignment: .top, spacing: Spacing.sm) {
                Text("\"")
                    .font(.largeTitle)
                    .foregroundColor(.constitutionBlue.opacity(0.6))
                    .padding(.top, -8)
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(quote)
                        .font(isInspirational ? .title3 : .constitutionBody)
                        .foregroundColor(.primaryText)
                        .lineSpacing(2)
                        .multilineTextAlignment(.leading)
                    
                    // Attribution
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("— \(author)")
                            .font(.bodyMedium)
                            .fontWeight(.semibold)
                            .foregroundColor(.constitutionBlue)
                        
                        if let source = source {
                            Text(source)
                                .font(.bodySmall)
                                .foregroundColor(.secondaryText)
                                .italic()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
        .padding(Spacing.lg)
        .cardStyle()
        .overlay(
            // Left border accent
            Rectangle()
                .fill(Color.foundersGold)
                .frame(width: 4)
                .cornerRadius(2),
            alignment: .leading
        )
    }
}

// MARK: - Quote Model
struct Quote: Identifiable, Codable {
    let id = UUID()
    let text: String
    let author: String
    let source: String?
    let category: QuoteCategory
    let isDaily: Bool
    
    enum QuoteCategory: String, CaseIterable, Codable {
        case founding = "Founding Fathers"
        case biblical = "Biblical Wisdom"
        case constitutional = "Constitutional Principles"
        case liberty = "Liberty & Freedom"
        case virtue = "Virtue & Character"
        case government = "Government & Law"
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: Spacing.lg) {
        QuoteView(
            quote: "The Constitution is not a living document. It is a dead document. We are the ones who are alive.",
            author: "Antonin Scalia",
            source: "Supreme Court Justice",
            isInspirational: true
        )
        
        QuoteView(
            quote: "If a nation expects to be ignorant and free, in a state of civilization, it expects what never was and never will be.",
            author: "Thomas Jefferson",
            source: "Letter to Colonel Charles Yancey, 1816"
        )
    }
    .padding()
    .background(Color.screenBackground)
}
