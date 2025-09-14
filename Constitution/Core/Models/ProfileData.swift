//
//  ProfileData.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

// MARK: - Profile Models
struct CourseProgress: Identifiable {
    let id = UUID()
    let courseName: String
    let progress: Double
    let color: Color
    
    init(courseName: String, progress: Double, color: Color) {
        self.courseName = courseName
        self.progress = progress
        self.color = color
    }
}

struct RecentActivity: Identifiable {
    let id = UUID()
    let title: String
    let timeAgo: String
    let icon: String
    let color: Color
    
    init(title: String, timeAgo: String, icon: String, color: Color) {
        self.title = title
        self.timeAgo = timeAgo
        self.icon = icon
        self.color = color
    }
}

struct Achievement: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let color: Color
    let isEarned: Bool
    let earnedDate: String?
    let requirement: String
    
    init(title: String, description: String, icon: String, color: Color, isEarned: Bool, earnedDate: String? = nil, requirement: String) {
        self.title = title
        self.description = description
        self.icon = icon
        self.color = color
        self.isEarned = isEarned
        self.earnedDate = earnedDate
        self.requirement = requirement
    }
}

// MARK: - Profile Data
struct ProfileData {
    static let courseProgress: [CourseProgress] = [
        CourseProgress(courseName: "Founders' Bootcamp", progress: 0.65, color: .constitutionBlue),
        CourseProgress(courseName: "Natural Law 101", progress: 0.0, color: .foundersGold),
        CourseProgress(courseName: "Constitution Deep Dive", progress: 0.2, color: .libertyRed),
        CourseProgress(courseName: "Bill of Rights Mastery", progress: 1.0, color: .successGreen),
        CourseProgress(courseName: "Federalism & States' Rights", progress: 0.0, color: .foundersGold),
        CourseProgress(courseName: "Modern Constitutional Issues", progress: 0.0, color: .libertyRed)
    ]
    
    static let recentActivities: [RecentActivity] = [
        RecentActivity(
            title: "Completed 'Separation of Powers' lesson",
            timeAgo: "2 hours ago",
            icon: "checkmark.circle.fill",
            color: .successGreen
        ),
        RecentActivity(
            title: "Bookmarked Article I, Section 8",
            timeAgo: "1 day ago",
            icon: "bookmark.fill",
            color: .constitutionBlue
        ),
        RecentActivity(
            title: "Started 'Founders' Bootcamp' course",
            timeAgo: "3 days ago",
            icon: "play.circle.fill",
            color: .constitutionBlue
        ),
        RecentActivity(
            title: "Earned 'First Steps' achievement",
            timeAgo: "3 days ago",
            icon: "trophy.fill",
            color: .foundersGold
        ),
        RecentActivity(
            title: "Downloaded 'Bill of Rights' for offline reading",
            timeAgo: "1 week ago",
            icon: "arrow.down.circle.fill",
            color: .successGreen
        )
    ]
    
    static let achievements: [Achievement] = [
        Achievement(
            title: "First Steps",
            description: "Complete your first lesson",
            icon: "star.fill",
            color: .foundersGold,
            isEarned: true,
            earnedDate: "3 days ago",
            requirement: "Complete any lesson"
        ),
        Achievement(
            title: "Constitution Scholar",
            description: "Complete the Founders' Bootcamp",
            icon: "graduationcap.fill",
            color: .constitutionBlue,
            isEarned: false,
            requirement: "Complete all 12 lessons in Founders' Bootcamp"
        ),
        Achievement(
            title: "Streak Master",
            description: "Maintain a 7-day learning streak",
            icon: "flame.fill",
            color: .libertyRed,
            isEarned: true,
            earnedDate: "Today",
            requirement: "Learn for 7 consecutive days"
        ),
        Achievement(
            title: "Bill of Rights Expert",
            description: "Master all amendments 1-10",
            icon: "shield.fill",
            color: .constitutionBlue,
            isEarned: true,
            earnedDate: "2 weeks ago",
            requirement: "Complete Bill of Rights Mastery course"
        ),
        Achievement(
            title: "Explorer",
            description: "Read 50 Constitution sections",
            icon: "map.fill",
            color: .foundersGold,
            isEarned: false,
            requirement: "Read 50 different Constitution sections"
        ),
        Achievement(
            title: "Debater",
            description: "Win your first constitutional debate",
            icon: "person.2.fill",
            color: .libertyRed,
            isEarned: false,
            requirement: "Successfully defend a constitutional position"
        ),
        Achievement(
            title: "Historian",
            description: "Explore 25 timeline events",
            icon: "clock.fill",
            color: .constitutionBlue,
            isEarned: false,
            requirement: "Read details for 25 historical events"
        ),
        Achievement(
            title: "Founding Father",
            description: "Complete all foundational courses",
            icon: "crown.fill",
            color: .foundersGold,
            isEarned: false,
            requirement: "Complete all courses in Foundational category"
        ),
        Achievement(
            title: "Bookworm",
            description: "Save 20 articles or lessons",
            icon: "books.vertical.fill",
            color: .constitutionBlue,
            isEarned: false,
            requirement: "Bookmark 20 different pieces of content"
        ),
        Achievement(
            title: "Teacher",
            description: "Share 10 quotes or insights",
            icon: "person.crop.circle.badge.plus",
            color: .successGreen,
            isEarned: false,
            requirement: "Share content 10 times"
        ),
        Achievement(
            title: "Constitutional Convention",
            description: "Complete all advanced courses",
            icon: "building.columns.fill",
            color: .constitutionBlue,
            isEarned: false,
            requirement: "Complete all Advanced Study courses"
        ),
        Achievement(
            title: "Liberty Bell",
            description: "Reach 5,000 Constitution XP",
            icon: "bell.fill",
            color: .foundersGold,
            isEarned: false,
            requirement: "Accumulate 5,000 XP points"
        )
    ]
}
