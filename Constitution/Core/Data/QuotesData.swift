//
//  QuotesData.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import Foundation

struct QuotesData {
    static let constitutionalQuotes: [Quote] = [
        // Charlie Kirk
        Quote(
            text: "The Second Amendment is not about hunting, it's about liberty. It is the safeguard that ensures every other God-given right is protected.",
            author: "Charlie Kirk",
            source: "Political Commentator",
            category: .liberty,
            isDaily: true
        ),
        Quote(
            text: "Freedom of speech isn't just for the ideas we like. It exists to protect the ones that make us uncomfortable — that's how liberty survives.",
            author: "Charlie Kirk",
            source: "Political Commentator",
            category: .liberty,
            isDaily: true
        ),
        Quote(
            text: "The Constitution was written to limit government, not to limit you. When we forget that, we risk losing the very freedoms that built America.",
            author: "Charlie Kirk",
            source: "Political Commentator",
            category: .constitutional,
            isDaily: true
        ),
        Quote(
            text: "Our Founders understood that rights come from God, not from government. That truth is what makes the Constitution eternal.",
            author: "Charlie Kirk",
            source: "Political Commentator",
            category: .founding,
            isDaily: true
        ),
        
        // Ronald Reagan
        Quote(
            text: "Freedom is never more than one generation away from extinction. We didn't pass it to our children in the bloodstream. It must be fought for, protected, and handed on.",
            author: "Ronald Reagan",
            source: "40th President of the United States",
            category: .liberty,
            isDaily: true
        ),
        Quote(
            text: "The Constitution was never meant to prevent people from praying; its declared purpose was to protect their freedom to pray.",
            author: "Ronald Reagan",
            source: "40th President of the United States",
            category: .constitutional,
            isDaily: true
        ),
        
        // Ted Cruz
        Quote(
            text: "The Bill of Rights protects the rights of all of us to live according to our conscience. Freedom means religious freedom, whether you are Christian or Jew, Muslim or atheist.",
            author: "Ted Cruz",
            source: "U.S. Senator",
            category: .constitutional,
            isDaily: true
        ),
        Quote(
            text: "The genius of the Constitution is that it chains down government to protect the liberty of the people.",
            author: "Ted Cruz",
            source: "U.S. Senator",
            category: .constitutional,
            isDaily: true
        ),
        
        // Rand Paul
        Quote(
            text: "The Constitution is not a document that gives rights to the people, but a document that protects the people from government.",
            author: "Rand Paul",
            source: "U.S. Senator",
            category: .constitutional,
            isDaily: true
        ),
        
        // Thomas Massie
        Quote(
            text: "The Bill of Rights isn't negotiable. It's not a menu. You don't get to pick and choose which parts apply.",
            author: "Thomas Massie",
            source: "U.S. Representative",
            category: .constitutional,
            isDaily: true
        )
    ]
    
    // Method to get a random daily quote
    static func getRandomDailyQuote() -> Quote {
        return constitutionalQuotes.randomElement() ?? Quote(
            text: "The Constitution is the supreme law of the land.",
            author: "U.S. Constitution",
            source: "Article VI",
            category: .constitutional,
            isDaily: true
        )
    }
    
    // Method to get a quote for a specific day (consistent for the same day)
    static func getDailyQuote() -> Quote {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % constitutionalQuotes.count
        return constitutionalQuotes[index]
    }
}
