//
//  TimelineData.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

// MARK: - Timeline Models
struct HistoricalEvent: Identifiable, Codable {
    let id = UUID()
    let title: String
    let year: String
    let shortDescription: String
    let fullDescription: String
    let impact: String
    let category: EventCategory
    let keyFigures: [String]
    let primarySources: [String]
    let relatedProvisions: [String]
    
    enum EventCategory: String, CaseIterable, Codable {
        case founding = "Founding Era"
        case earlyRepublic = "Early Republic Era"
        case civilWar = "Civil War Era"
        case progressive = "Progressive Era"
        case modern = "Modern Era"
        case amendment = "Constitutional Amendment"
        case supremeCourt = "Supreme Court Decision"
        
        var color: Color {
            switch self {
            case .founding: return .constitutionBlue
            case .earlyRepublic: return .foundersGold
            case .civilWar: return .libertyRed
            case .progressive: return .constitutionBlue
            case .modern: return .foundersGold
            case .amendment: return .successGreen
            case .supremeCourt: return .constitutionDarkGray
            }
        }
        
        var icon: String {
            switch self {
            case .founding: return "star.fill"
            case .earlyRepublic: return "building.columns.fill"
            case .civilWar: return "shield.fill"
            case .progressive: return "gearshape.fill"
            case .modern: return "globe.americas.fill"
            case .amendment: return "doc.text.fill"
            case .supremeCourt: return "scale.3d"
            }
        }
    }
}

// MARK: - Timeline Data
struct TimelineData {
    static let events: [HistoricalEvent] = [
        HistoricalEvent(
            title: "Declaration of Independence",
            year: "1776",
            shortDescription: "Thirteen colonies declare independence from British rule, establishing natural rights philosophy.",
            fullDescription: "The Continental Congress adopts the Declaration of Independence, written primarily by Thomas Jefferson. This foundational document establishes the principle that governments derive their just powers from the consent of the governed and that all men are created equal with unalienable rights to life, liberty, and the pursuit of happiness. The Declaration draws heavily from natural law theory and biblical principles, particularly the concept that rights come from God, not government.",
            impact: "Established philosophical foundation for American government based on natural rights and limited government.",
            category: .founding,
            keyFigures: ["Thomas Jefferson", "John Adams", "Benjamin Franklin", "John Hancock"],
            primarySources: ["Declaration of Independence", "Jefferson's Draft", "Committee of Five Notes"],
            relatedProvisions: ["Preamble", "Bill of Rights", "Ninth Amendment"]
        ),
        
        HistoricalEvent(
            title: "Articles of Confederation Ratified",
            year: "1781",
            shortDescription: "First constitution creates a weak federal government, leading to numerous problems.",
            fullDescription: "The Articles of Confederation, America's first constitution, is finally ratified after years of debate. The Articles create a confederation of sovereign states with a very weak central government that lacks the power to tax, regulate commerce, or enforce laws. While this system protects state sovereignty, it proves inadequate for governing a nation, leading to economic chaos, interstate disputes, and inability to defend the country effectively.",
            impact: "Demonstrated the need for a stronger federal government while preserving important lessons about federalism.",
            category: .founding,
            keyFigures: ["John Dickinson", "Samuel Adams", "Richard Henry Lee"],
            primarySources: ["Articles of Confederation", "State Ratification Documents"],
            relatedProvisions: ["Article I", "Article IV", "Tenth Amendment"]
        ),
        
        HistoricalEvent(
            title: "Constitutional Convention",
            year: "1787",
            shortDescription: "Fifty-five delegates meet in Philadelphia to create a new framework of government.",
            fullDescription: "Delegates from twelve states (Rhode Island abstains) gather in Philadelphia's Independence Hall to address the weaknesses of the Articles of Confederation. Instead of merely revising the Articles, they create an entirely new Constitution. The Convention features intense debates over representation, federalism, slavery, and the balance of power. Key compromises include the Great Compromise (bicameral legislature), Three-Fifths Compromise, and the creation of the Electoral College.",
            impact: "Created the framework for American government that has endured for over 230 years.",
            category: .founding,
            keyFigures: ["James Madison", "Alexander Hamilton", "George Washington", "Benjamin Franklin", "Roger Sherman"],
            primarySources: ["Madison's Notes", "Hamilton's Plan", "New Jersey Plan", "Virginia Plan"],
            relatedProvisions: ["All Articles", "Preamble", "Amendment Process"]
        ),
        
        HistoricalEvent(
            title: "Constitution Ratified",
            year: "1788",
            shortDescription: "Nine states ratify the Constitution, making it the supreme law of the land.",
            fullDescription: "After intense debate between Federalists and Anti-Federalists, nine states ratify the Constitution, meeting the requirement for it to take effect. The ratification debates, immortalized in the Federalist and Anti-Federalist papers, explore fundamental questions about the nature of government, individual rights, and federalism. The Anti-Federalists' concerns about individual rights lead to the promise of a Bill of Rights.",
            impact: "Established the Constitution as supreme law and set precedent for constitutional interpretation.",
            category: .founding,
            keyFigures: ["Alexander Hamilton", "James Madison", "John Jay", "Patrick Henry", "George Clinton"],
            primarySources: ["Federalist Papers", "Anti-Federalist Papers", "State Ratification Conventions"],
            relatedProvisions: ["Article VII", "Supremacy Clause", "Bill of Rights"]
        ),
        
        HistoricalEvent(
            title: "Bill of Rights Ratified",
            year: "1791",
            shortDescription: "First ten amendments guarantee individual rights and limit federal power.",
            fullDescription: "The first ten amendments to the Constitution are ratified, fulfilling the promise made during ratification debates. These amendments, largely drafted by James Madison, protect fundamental individual rights including freedom of religion, speech, press, assembly, and petition. They also establish important protections for the accused and reserve powers not granted to the federal government to the states and people.",
            impact: "Secured individual liberties and helped define the relationship between citizens and government.",
            category: .amendment,
            keyFigures: ["James Madison", "Thomas Jefferson", "George Mason"],
            primarySources: ["Virginia Declaration of Rights", "Madison's Original Proposals", "State Ratification Records"],
            relatedProvisions: ["First Amendment", "Second Amendment", "Fourth Amendment", "Tenth Amendment"]
        ),
        
        HistoricalEvent(
            title: "Marbury v. Madison",
            year: "1803",
            shortDescription: "Supreme Court establishes principle of judicial review.",
            fullDescription: "In this landmark case, Chief Justice John Marshall establishes the principle of judicial review - the power of the Supreme Court to declare acts of Congress unconstitutional. While the immediate case involves a dispute over judicial appointments, the broader impact is to make the judiciary a co-equal branch of government with the power to interpret the Constitution's meaning.",
            impact: "Established judicial review as a fundamental check on legislative and executive power.",
            category: .supremeCourt,
            keyFigures: ["John Marshall", "William Marbury", "James Madison", "Thomas Jefferson"],
            primarySources: ["Court Opinion", "Judiciary Act of 1801", "Midnight Judges Controversy"],
            relatedProvisions: ["Article III", "Supremacy Clause", "Separation of Powers"]
        ),
        
        HistoricalEvent(
            title: "Civil War Amendments",
            year: "1865-1870",
            shortDescription: "Thirteenth, Fourteenth, and Fifteenth Amendments transform American citizenship.",
            fullDescription: "Three constitutional amendments fundamentally reshape American society and government. The Thirteenth Amendment abolishes slavery, the Fourteenth Amendment establishes birthright citizenship and equal protection under law, and the Fifteenth Amendment prohibits racial discrimination in voting rights. These amendments represent the 'second founding' of America, extending constitutional protections to all citizens regardless of race.",
            impact: "Extended constitutional protections to all Americans and redefined federal-state relationships.",
            category: .civilWar,
            keyFigures: ["Abraham Lincoln", "Thaddeus Stevens", "Charles Sumner", "Frederick Douglass"],
            primarySources: ["Emancipation Proclamation", "Congressional Debates", "Reconstruction Acts"],
            relatedProvisions: ["Thirteenth Amendment", "Fourteenth Amendment", "Fifteenth Amendment"]
        ),
        
        HistoricalEvent(
            title: "Nineteenth Amendment",
            year: "1920",
            shortDescription: "Women gain the constitutional right to vote.",
            fullDescription: "After decades of activism by suffragettes, the Nineteenth Amendment is ratified, prohibiting the denial of voting rights based on sex. This amendment represents the culmination of the women's suffrage movement and significantly expands democratic participation in American government.",
            impact: "Doubled the electorate and affirmed the principle of universal adult suffrage.",
            category: .amendment,
            keyFigures: ["Susan B. Anthony", "Elizabeth Cady Stanton", "Alice Paul", "Carrie Chapman Catt"],
            primarySources: ["Seneca Falls Declaration", "Congressional Debates", "State Ratification Records"],
            relatedProvisions: ["Fifteenth Amendment", "Voting Rights", "Equal Protection"]
        ),
        
        HistoricalEvent(
            title: "New Deal Era",
            year: "1933-1939",
            shortDescription: "Supreme Court battles over federal power during the Great Depression.",
            fullDescription: "President Franklin D. Roosevelt's New Deal programs face constitutional challenges as the Supreme Court initially strikes down several key initiatives. The 'constitutional crisis' leads to Roosevelt's court-packing plan and ultimately to a shift in constitutional interpretation that allows for expanded federal power in economic regulation.",
            impact: "Fundamentally altered understanding of federal power and the Commerce Clause.",
            category: .modern,
            keyFigures: ["Franklin D. Roosevelt", "Hugo Black", "Owen Roberts", "Charles Evans Hughes"],
            primarySources: ["Court-Packing Plan", "NLRB v. Jones & Laughlin Steel", "Wickard v. Filburn"],
            relatedProvisions: ["Commerce Clause", "General Welfare Clause", "Necessary and Proper Clause"]
        ),
        
        HistoricalEvent(
            title: "Brown v. Board of Education",
            year: "1954",
            shortDescription: "Supreme Court declares racial segregation in schools unconstitutional.",
            fullDescription: "In a unanimous decision, the Supreme Court overturns the 'separate but equal' doctrine established in Plessy v. Ferguson (1896). Chief Justice Earl Warren writes that separate educational facilities are inherently unequal, violating the Equal Protection Clause of the Fourteenth Amendment. This decision catalyzes the civil rights movement and demonstrates the Court's role in protecting minority rights.",
            impact: "Launched the modern civil rights movement and established active judicial protection of equal rights.",
            category: .supremeCourt,
            keyFigures: ["Earl Warren", "Thurgood Marshall", "Oliver Brown", "Linda Brown"],
            primarySources: ["Court Opinion", "NAACP Legal Strategy", "Social Science Research"],
            relatedProvisions: ["Fourteenth Amendment", "Equal Protection Clause", "Due Process"]
        )
    ]
}
