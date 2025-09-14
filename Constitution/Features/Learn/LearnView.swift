//
//  LearnView.swift
//  Constitution
//
//  Created by Travis Brown on 9/13/25.
//

import SwiftUI

struct LearnView: View {
    @State private var selectedCourse: Course?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Header
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Learn")
                            .font(.largeTitle)
                            .foregroundColor(.primaryText)
                        
                        Text("Become fluent in liberty through structured courses")
                            .font(.bodyMedium)
                            .foregroundColor(.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.lg)
                    
                    // Featured Course
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Featured Course")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        FeaturedCourseCard()
                            .padding(.horizontal, Spacing.lg)
                    }
                    
                    // Course Categories
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Course Library")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: Spacing.md) {
                            ForEach(CourseData.allCourses) { course in
                                CourseCard(course: course)
                                    .onTapGesture {
                                        selectedCourse = course
                                    }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.screenBackground)
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(item: $selectedCourse) { course in
            CourseDetailView(course: course)
        }
    }
}

struct FeaturedCourseCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Founders' Bootcamp")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Master the foundational principles")
                        .font(.bodyMedium)
                        .foregroundColor(.white.opacity(0.9))
                    
                    HStack {
                        Label("12 Lessons", systemImage: "book.fill")
                        Label("4 hours", systemImage: "clock.fill")
                    }
                    .font(.bodySmall)
                    .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "star.circle.fill")
                    .font(.title)
                    .foregroundColor(.foundersGold)
            }
            
            ProgressView(value: 0.65)
                .progressViewStyle(LinearProgressViewStyle(tint: .foundersGold))
                .background(.white.opacity(0.3))
            
            HStack {
                Text("65% Complete")
                    .font(.bodySmall)
                    .foregroundColor(.white.opacity(0.9))
                
                Spacer()
                
                Text("Continue")
                    .font(.bodyMedium)
                    .fontWeight(.semibold)
                    .foregroundColor(.foundersGold)
            }
        }
        .padding(Spacing.lg)
        .background(
            LinearGradient(
                colors: [.constitutionBlue, .constitutionBlue.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(CornerRadius.large)
    }
}

struct CourseCard: View {
    let course: Course
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            // Course Icon and Badge
            HStack {
                Image(systemName: course.icon)
                    .font(.title2)
                    .foregroundColor(course.color)
                
                Spacer()
                
                if course.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.successGreen)
                } else if course.progress > 0 {
                    Text("\(Int(course.progress * 100))%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(course.color)
                }
            }
            
            // Course Info
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(course.title)
                    .font(.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)
                    .lineLimit(2)
                
                Text(course.description)
                    .font(.bodySmall)
                    .foregroundColor(.secondaryText)
                    .lineLimit(3)
            }
            
            // Course Metadata
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Label("\(course.lessonCount) lessons", systemImage: "book")
                    Spacer()
                    Label(course.duration, systemImage: "clock")
                }
                .font(.caption)
                .foregroundColor(.secondaryText)
                
                if course.progress > 0 && !course.isCompleted {
                    ProgressView(value: course.progress)
                        .progressViewStyle(LinearProgressViewStyle(tint: course.color))
                }
            }
            
            Spacer()
        }
        .padding(Spacing.lg)
        .cardStyle()
        .frame(height: 180)
    }
}

struct CourseDetailView: View {
    let course: Course
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Course Header
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack {
                            Image(systemName: course.icon)
                                .font(.largeTitle)
                                .foregroundColor(course.color)
                            
                            VStack(alignment: .leading) {
                                Text(course.title)
                                    .font(.title)
                                    .fontWeight(.bold)
                                
                                Text(course.category.rawValue)
                                    .font(.bodyMedium)
                                    .foregroundColor(.secondaryText)
                            }
                            
                            Spacer()
                        }
                        
                        Text(course.description)
                            .constitutionTextStyle()
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Course Stats
                    HStack {
                        StatView(title: "Lessons", value: "\(course.lessonCount)")
                        StatView(title: "Duration", value: course.duration)
                        StatView(title: "Level", value: course.difficulty.rawValue)
                    }
                    .padding(.horizontal, Spacing.lg)
                    
                    // Lessons List
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Course Content")
                            .sectionHeaderStyle()
                            .padding(.horizontal, Spacing.lg)
                        
                        ForEach(course.lessons) { lesson in
                            LessonRowView(lesson: lesson)
                                .padding(.horizontal, Spacing.lg)
                        }
                    }
                    
                    // Call to Action Button
                    VStack(spacing: Spacing.md) {
                        Button(action: {
                            // TODO: Navigate to first lesson
                        }) {
                            HStack {
                                Image(systemName: course.progress > 0 ? "play.fill" : "play.circle.fill")
                                Text(course.progress > 0 ? "Continue Learning" : "Start Course")
                            }
                            .font(.bodyLarge)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.lg)
                            .background(Color.constitutionBlue)
                            .cornerRadius(CornerRadius.medium)
                        }
                        .padding(.horizontal, Spacing.lg)
                        
                        if course.lessons.isEmpty {
                            Text("Lessons coming soon!")
                                .font(.bodyMedium)
                                .foregroundColor(.secondaryText)
                                .padding(.horizontal, Spacing.lg)
                        }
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
                    Button(course.progress > 0 ? "Continue" : "Start Course") {
                        // TODO: Navigate to lesson
                    }
                    .font(.bodyMedium)
                    .fontWeight(.semibold)
                    .foregroundColor(.constitutionBlue)
                }
            }
        }
    }
}

struct StatView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.constitutionBlue)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.md)
        .cardStyle()
    }
}

struct LessonRowView: View {
    let lesson: Lesson
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Lesson Status Icon
            Group {
                if lesson.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.successGreen)
                } else if lesson.isLocked {
                    Image(systemName: "lock.circle.fill")
                        .foregroundColor(.secondaryText)
                } else {
                    Image(systemName: "play.circle.fill")
                        .foregroundColor(.constitutionBlue)
                }
            }
            .font(.title3)
            
            // Lesson Info
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title)
                    .font(.bodyLarge)
                    .fontWeight(.medium)
                    .foregroundColor(lesson.isLocked ? .secondaryText : .primaryText)
                
                Text(lesson.description)
                    .font(.bodySmall)
                    .foregroundColor(.secondaryText)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Duration
            Text(lesson.duration)
                .font(.caption)
                .foregroundColor(.secondaryText)
        }
        .padding(Spacing.md)
        .cardStyle()
        .opacity(lesson.isLocked ? 0.6 : 1.0)
    }
}

#Preview {
    LearnView()
}
