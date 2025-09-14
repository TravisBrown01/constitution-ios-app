//
//  CourseData.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

// MARK: - Course Models
struct Course: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let color: Color
    let category: CourseCategory
    let difficulty: Difficulty
    let lessonCount: Int
    let duration: String
    let progress: Double
    let isCompleted: Bool
    let lessons: [Lesson]
    
    enum CourseCategory: String, CaseIterable, Codable {
        case foundational = "Foundational"
        case historical = "Historical Context"
        case practical = "Practical Application"
        case advanced = "Advanced Study"
        case biblical = "Biblical Foundations"
    }
    
    enum Difficulty: String, CaseIterable, Codable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
    }
    
    init(title: String, description: String, icon: String, color: Color, category: CourseCategory, difficulty: Difficulty, lessonCount: Int, duration: String, progress: Double = 0.0, isCompleted: Bool = false, lessons: [Lesson] = []) {
        self.title = title
        self.description = description
        self.icon = icon
        self.color = color
        self.category = category
        self.difficulty = difficulty
        self.lessonCount = lessonCount
        self.duration = duration
        self.progress = progress
        self.isCompleted = isCompleted
        self.lessons = lessons
    }
}

struct Lesson: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String
    let duration: String
    let type: LessonType
    let isCompleted: Bool
    let isLocked: Bool
    let content: LessonContent?
    
    enum LessonType: String, CaseIterable, Codable {
        case video = "Video"
        case reading = "Reading"
        case quiz = "Quiz"
        case reflection = "Reflection"
        case interactive = "Interactive"
    }
}

struct LessonContent: Codable {
    let videoURL: String?
    let readingText: String?
    let quizQuestions: [QuizQuestion]?
    let reflectionPrompts: [String]?
    let contextLinks: [ContextLink]?
}

struct QuizQuestion: Identifiable, Codable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctAnswer: Int
    let explanation: String
}

struct ContextLink: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String
    let url: String
    let type: LinkType
    
    enum LinkType: String, CaseIterable, Codable {
        case constitution = "Constitution"
        case historical = "Historical Document"
        case biblical = "Biblical Reference"
        case commentary = "Commentary"
    }
}

// MARK: - Course Data
struct CourseData {
    static let allCourses: [Course] = [
        Course(
            title: "Founders' Bootcamp",
            description: "Master the foundational principles that shaped America's founding documents and government structure.",
            icon: "star.fill",
            color: .constitutionBlue,
            category: .foundational,
            difficulty: .beginner,
            lessonCount: 12,
            duration: "4 hours",
            progress: 0.0,
            lessons: foundersBootcampLessons
        ),
        
        Course(
            title: "Natural Law 101",
            description: "Explore the biblical and philosophical foundations that influenced the Constitution and Declaration of Independence.",
            icon: "book.closed.fill",
            color: .foundersGold,
            category: .biblical,
            difficulty: .beginner,
            lessonCount: 8,
            duration: "3 hours",
            progress: 0.0,
            lessons: naturalLawLessons
        ),
        
        Course(
            title: "Constitution Deep Dive",
            description: "Article-by-article analysis of the Constitution with historical context and modern applications.",
            icon: "doc.text.magnifyingglass",
            color: .libertyRed,
            category: .advanced,
            difficulty: .intermediate,
            lessonCount: 15,
            duration: "6 hours",
            progress: 0.0,
            lessons: constitutionDeepDiveLessons
        ),
        
        Course(
            title: "Bill of Rights Mastery",
            description: "Understand your rights and their historical origins through the first ten amendments.",
            icon: "shield.fill",
            color: .constitutionBlue,
            category: .foundational,
            difficulty: .beginner,
            lessonCount: 10,
            duration: "3.5 hours",
            progress: 0.0,
            isCompleted: false,
            lessons: billOfRightsLessons
        ),
        
        Course(
            title: "Federalism & States' Rights",
            description: "Examine the balance of power between federal and state governments throughout American history.",
            icon: "building.columns.fill",
            color: .foundersGold,
            category: .historical,
            difficulty: .intermediate,
            lessonCount: 9,
            duration: "4.5 hours",
            progress: 0.0,
            lessons: federalismLessons
        ),
        
        Course(
            title: "Modern Constitutional Issues",
            description: "Apply constitutional principles to contemporary debates and Supreme Court cases.",
            icon: "scale.3d",
            color: .libertyRed,
            category: .practical,
            difficulty: .advanced,
            lessonCount: 14,
            duration: "5 hours",
            progress: 0.0,
            lessons: modernIssuesLessons
        )
    ]
    
    // MARK: - Sample Lesson Data
    static let foundersBootcampLessons: [Lesson] = [
        Lesson(
            title: "Introduction: Why the Constitution Matters",
            description: "Discover why understanding the Constitution is essential for every American citizen.",
            duration: "15 min",
            type: .video,
            isCompleted: true,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "The Founders' Vision",
            description: "Explore the philosophical foundations and biblical influences on America's founding.",
            duration: "20 min",
            type: .reading,
            isCompleted: true,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "From Articles to Constitution",
            description: "Learn why the Articles of Confederation failed and how the Constitution solved those problems.",
            duration: "18 min",
            type: .video,
            isCompleted: true,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "Separation of Powers",
            description: "Understanding the three branches of government and their distinct roles.",
            duration: "22 min",
            type: .reading,
            isCompleted: false,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "Quiz: Foundational Principles",
            description: "Test your understanding of the key concepts covered so far.",
            duration: "10 min",
            type: .quiz,
            isCompleted: false,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "Checks and Balances",
            description: "How the branches of government keep each other accountable.",
            duration: "25 min",
            type: .interactive,
            isCompleted: false,
            isLocked: true,
            content: nil
        )
    ]
    
    static let naturalLawLessons: [Lesson] = [
        Lesson(
            title: "What is Natural Law?",
            description: "Introduction to natural law theory and its role in American founding.",
            duration: "20 min",
            type: .video,
            isCompleted: false,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "Biblical Foundations of Government",
            description: "How Scripture influenced the Founders' view of government and authority.",
            duration: "25 min",
            type: .reading,
            isCompleted: false,
            isLocked: false,
            content: nil
        )
    ]
    
    static let constitutionDeepDiveLessons: [Lesson] = [
        Lesson(
            title: "The Preamble: Purpose and Promise",
            description: "Analyzing the Constitution's opening statement and its enduring significance.",
            duration: "18 min",
            type: .reading,
            isCompleted: true,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "Article I: Legislative Power",
            description: "Deep dive into Congress's powers and limitations.",
            duration: "30 min",
            type: .video,
            isCompleted: false,
            isLocked: false,
            content: nil
        )
    ]
    
    static let billOfRightsLessons: [Lesson] = [
        Lesson(
            title: "First Amendment: Foundation of Freedom",
            description: "Religion, speech, press, assembly, and petition rights.",
            duration: "25 min",
            type: .video,
            isCompleted: true,
            isLocked: false,
            content: nil
        ),
        Lesson(
            title: "Second Amendment: Right to Bear Arms",
            description: "Historical context and modern interpretations.",
            duration: "22 min",
            type: .reading,
            isCompleted: true,
            isLocked: false,
            content: nil
        )
    ]
    
    static let federalismLessons: [Lesson] = [
        Lesson(
            title: "Federalism Explained",
            description: "Understanding the division of power between federal and state governments.",
            duration: "20 min",
            type: .video,
            isCompleted: false,
            isLocked: false,
            content: nil
        )
    ]
    
    static let modernIssuesLessons: [Lesson] = [
        Lesson(
            title: "Technology and Privacy Rights",
            description: "How the Fourth Amendment applies in the digital age.",
            duration: "28 min",
            type: .interactive,
            isCompleted: false,
            isLocked: false,
            content: nil
        )
    ]
}
