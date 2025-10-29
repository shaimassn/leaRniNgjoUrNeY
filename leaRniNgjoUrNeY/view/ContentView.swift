//
//  ContentView.swift
//  leaRniNgjoUrNeY
//
//  Created by Shaima Alnasser on 29/04/1447 AH.
//
import SwiftUI
import Foundation

// MARK: - 1. Data Models and Types

/// Define the possible duration goals.
enum DurationType: String, CaseIterable, Identifiable, Equatable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    var id: String { self.rawValue }
    
    // A week goal is 7 days.
    var totalDays: Int {
        switch self {
        case .week: return 7
        case .month: return 30 // Simplified for mock logic
        case .year: return 365
        }
    }

    var maxFreezes: Int {
        switch self {
        case .week: return 2
        case .month: return 8
        case .year: return 96
        }
    }
}

/// Represents the status of a specific day in the calendar.
enum DayStatus: String, Codable {
    case none     // not logged yet
    case learned  // orange
    case freezed  // blue
    
    func getColor(accent: Color, freeze: Color) -> Color {
        switch self {
        case .none: return Color.clear
        case .learned: return accent
        case .freezed: return freeze
        }
    }
}

/// A data model for a logged day.
struct Day: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    var status: DayStatus = .none
    
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
}

/// Holds the core state of the learning goal and progress.
struct LearningGoal {
    var topic: String
    var duration: DurationType
    var daysLearned: Int = 0
    var daysFreezed: Int = 0
    var isGoalCompleted: Bool = false
    
    var totalFreezesAllowed: Int { duration.maxFreezes }
}

// MARK: - 2. View Models

class ViewModel1: ObservableObject {
    @Published var selectedDuration: DurationType? = .week
    @Published var topic: String = "Swift"
    
    // UI Colors (Centralized)
    let accentColor = Color(red: 0.85, green: 0.4, blue: 0.15) // Orange/Brown
    let freezeColor = Color(red: 0.1, green: 0.5, blue: 0.6)  // Teal/Blue
    let backgroundColor = Color.black
}


class ActivityViewModel: ObservableObject {
    @Published var goal: LearningGoal
    @Published var days: [Day] = []
    
    let accentColor = Color(red: 0.85, green: 0.4, blue: 0.15)
    let freezeColor = Color(red: 0.1, green: 0.5, blue: 0.6)
    private let calendar = Calendar.current
    
    // For managing the LearningGoalView presentation
    @Published var isShowingGoalUpdate = false
    @Published var isShowingStreakAlert = false // Controls the 'Update Learning Goal' alert

    init(goal: LearningGoal) {
        // Goal always starts with 0 progress
        self.goal = LearningGoal(
            topic: goal.topic,
            duration: goal.duration,
            daysLearned: 0,
            daysFreezed: 0,
            isGoalCompleted: false
        )
        self.days = [] // Days history is clear
    }
    
    var isTodayLogged: Bool {
        days.contains(where: { calendar.isDateInToday($0.date) })
    }
    
    var freezesRemaining: Int {
        goal.totalFreezesAllowed - goal.daysFreezed
    }
    
    var canLogFreezed: Bool {
        !isTodayLogged && freezesRemaining > 0
    }
    
    var currentDayStatus: DayStatus {
        days.first(where: { calendar.isDateInToday($0.date) })?.status ?? .none
    }

    var hasActiveStreak: Bool {
        return goal.daysLearned > 0 || goal.daysFreezed > 0
    }
    
    func logDay(status: DayStatus) {
        guard !isTodayLogged && !goal.isGoalCompleted else { return }
        
        let today = calendar.startOfDay(for: Date())
        
        if status == .learned {
            goal.daysLearned += 1
        } else if status == .freezed && freezesRemaining > 0 {
            goal.daysFreezed += 1
        } else {
            return
        }
        
        let newDay = Day(date: today, status: status)
        days.append(newDay)
        
        // Goal completion check
        if (goal.daysLearned + goal.daysFreezed) >= goal.duration.totalDays {
             goal.isGoalCompleted = true
        }
    }
    
    func logAsLearned() { logDay(status: .learned) }
    
    func logAsFreezed() {
        if currentDayStatus == .none && canLogFreezed {
            logDay(status: .freezed)
        }
    }
    
    // This is called from the ActivityView to open the sheet.
    func startUpdateGoal() {
        isShowingGoalUpdate = true
    }
    
    func setSameGoal() {
        // Reset progress but keep the goal
        goal.daysLearned = 0
        goal.daysFreezed = 0
        goal.isGoalCompleted = false
        days = []
    }

    // Called after alert confirmation or if no streak exists
    func saveNewGoal(topic: String, duration: DurationType) {
        // This function completely resets the state to the new goal
        goal = LearningGoal(topic: topic, duration: duration)
        goal.daysLearned = 0
        goal.daysFreezed = 0
        goal.isGoalCompleted = false
        days = []
        isShowingGoalUpdate = false // Close the sheet
        isShowingStreakAlert = false // Dismiss the alert if it was showing
    }
    
    // Helper function to get the status for a given date
    func getDayStatus(for date: Date) -> DayStatus {
        days.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) })?.status ?? .none
    }
}

// MARK: - 3. Component Views

struct DurationPicker: View {
    let duration: DurationType
    @Binding var selected: DurationType?
    @ObservedObject var viewM: ViewModel1
    
    var isSelected: Bool { selected == duration }
    
    var body: some View {
        Button {
            selected = duration
        } label: {
            Text(duration.rawValue)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .black : .white)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                    
                        .fill(isSelected ? viewM.accentColor : Color.gray.opacity(0.3))
                )
        }
    }
}

struct Fireicon: View {
    var body: some View {
        ZStack{
            Circle()
                .fill(Color(red: 0.2, green: 0.1, blue: 0.05))
                .frame(width: 85, height: 85)
                .overlay(Circle().stroke(Color.orange .opacity(0.3),lineWidth: 1))
            Image(systemName: "flame.fill")
                .resizable()
                .scaledToFit()
                .foregroundColor(.white.opacity(0.9))
                .frame(width: 35, height: 35)
        }
    }
}

struct StatBoxView: View {
    let icon: String
    let value: Int
    let baseLabel: String
    let color: Color
    
    var formattedLabel: String {
        let word = baseLabel.replacingOccurrences(of: "Days", with: "Day")
        let finalWord = value == 1 ? word : baseLabel
        return finalWord
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.callout)
            VStack(alignment: .leading, spacing: 0) {
                Text("\(value)")
                    .font(.title2.bold())
                Text(formattedLabel)
                    .font(.footnote)
            }
        }
        .foregroundColor(.white)
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.3))
        .cornerRadius(12)
    }
}

// MARK: - Full Calendar View (NEW)

struct FullCalendarView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ActivityViewModel
    
    @State private var currentMonth: Date = Calendar.current.startOfDay(for: Date())
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    
    private var daysInMonth: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let startOfMonth = calendar.date(byAdding: .day, value: 0, to: monthInterval.start) else { return [] }
        
        let firstWeekday = calendar.component(.weekday, from: startOfMonth) // 1 = Sunday, 7 = Saturday
        let totalDays = calendar.range(of: .day, in: .month, for: currentMonth)?.count ?? 0
        
        // Determine the number of leading empty spaces (offset to start at the correct weekday)
        let startIndex = (firstWeekday - calendar.firstWeekday + 7) % 7
        
        var days: [Date] = []
        
        // Add padding days
        for _ in 0..<startIndex {
            if let date = calendar.date(byAdding: .day, value: -startIndex + days.count, to: startOfMonth) {
                days.append(date)
            }
        }
        
        // Add actual month days
        for day in 0..<totalDays {
            if let date = calendar.date(byAdding: .day, value: day, to: startOfMonth) {
                days.append(date)
            }
        }
        return days
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 20) {
                
                // Header and Dismiss Button
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Text(dateFormatter.string(from: currentMonth))
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Month Navigation Buttons
                    HStack(spacing: 15) {
                        Button {
                            if let newDate = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
                                currentMonth = newDate
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        Button {
                            if let newDate = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
                                currentMonth = newDate
                            }
                        } label: {
                            Image(systemName: "chevron.right")
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }
                .padding(.horizontal)
                
                // Weekday Labels
                HStack(spacing: 0) {
                    ForEach(calendar.shortStandaloneWeekdaySymbols, id: \.self) { day in
                        Text(day.uppercased().prefix(3))
                            .font(.caption2)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)
                
                // Calendar Grid
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(daysInMonth, id: \.self) { date in
                        let month = calendar.component(.month, from: date)
                        let currentMonthInt = calendar.component(.month, from: currentMonth)
                        let dayNumber = calendar.component(.day, from: date)
                        let isCurrentMonth = month == currentMonthInt
                        let status = viewModel.getDayStatus(for: date)
                        let isLogged = status != .none
                        let fillColor = status.getColor(accent: viewModel.accentColor, freeze: viewModel.freezeColor)
                        let isToday = calendar.isDateInToday(date)
                        
                        // Calendar Day Cell
                        Circle()
                            .fill(fillColor)
                            .frame(width: 36, height: 36)
                            .opacity(isCurrentMonth ? 1.0 : 0.4) // Dim days outside the current month
                            .overlay(
                                Text("\(dayNumber)")
                                    .font(.subheadline)
                                    .foregroundColor(isLogged ? .black : (isToday ? viewModel.accentColor : .white))
                            )
                            .background(
                                Group {
                                    if !isLogged && isCurrentMonth {
                                        Circle().fill(Color.gray.opacity(0.4))
                                    }
                                    if isToday && !isLogged {
                                        Circle().stroke(viewModel.accentColor, lineWidth: 2)
                                    }
                                }
                            )
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.top, 20)
        }
    }
}


// MARK: - Activity Sub-Views (UNMODIFIED)

struct CalendarCardView: View {
    @ObservedObject var viewModel: ActivityViewModel
    
    @State private var currentWeek: Date = Calendar.current.startOfDay(for: Date())
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    private var weekDays: [Day] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: currentWeek) else { return [] }
        
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: weekInterval.start)!
            let status = viewModel.days.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) })?.status ?? .none
            return Day(date: date, status: status)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            // Header (Month and Navigation)
            HStack {
                Text(dateFormatter.string(from: currentWeek))
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.9))
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                
                Spacer()
                
                Button {
                    if let newDate = calendar.date(byAdding: .weekOfYear, value: -1, to: currentWeek) {
                        currentWeek = newDate
                    }
                } label: {
                    Image(systemName: "chevron.left").foregroundColor(.white.opacity(0.6))
                }
                
                Button {
                    if let newDate = calendar.date(byAdding: .weekOfYear, value: 1, to: currentWeek) {
                        currentWeek = newDate
                    }
                } label: {
                    Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(.horizontal, 4)
            
            // Weekday Labels and Calendar Grid
            VStack(spacing: 8) {
                HStack(spacing: 0) {
                    ForEach(calendar.shortStandaloneWeekdaySymbols, id: \.self) { day in
                        Text(day.uppercased().prefix(3))
                            .font(.caption2)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                HStack(spacing: 0) {
                    ForEach(weekDays) { day in
                        let dayNumber = calendar.component(.day, from: day.date)
                        let isLogged = day.status != .none
                        let fillColor = day.status.getColor(accent: viewModel.accentColor, freeze: viewModel.freezeColor)
                        let isToday = day.isToday
                        let textColor: Color = {
                            if isLogged { return .black }
                            if isToday { return viewModel.accentColor }
                            return .white
                        }()
                        
                        Circle()
                            .fill(fillColor)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Text("\(dayNumber)")
                                    .foregroundColor(textColor)
                                    .font(.subheadline)
                            )
                            .background(
                                Circle()
                                    .fill(isLogged ? Color.clear : Color.gray.opacity(0.4))
                                    .overlay(
                                        // Outer ring for today if unlogged
                                        Circle().stroke(isToday && !isLogged ? viewModel.accentColor : Color.clear, lineWidth: 2)
                                    )
                            )
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            
            // Stats Section
            VStack(alignment: .leading, spacing: 12) {
                Text("Learning \(viewModel.goal.topic)")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 16) {
                    StatBoxView(icon: "flame.fill",
                                value: viewModel.goal.daysLearned,
                                baseLabel: "Days Learned",
                                color: viewModel.accentColor)
                    
                    StatBoxView(icon: "cube.box.fill",
                                value: viewModel.goal.daysFreezed,
                                baseLabel: "Day Freezed",
                                color: viewModel.freezeColor)
                }
            }
        }
        .padding()
        .background(Color(red: 0.1, green: 0.1, blue: 0.1))
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
}

struct LogActionSection: View {
    @ObservedObject var viewModel: ActivityViewModel
    
    var mainButtonText: String {
        switch viewModel.currentDayStatus {
        case .learned: return "Learned\nToday"
        case .freezed: return "Day\nFreezed"
        case .none: return "Log as\nLearned"
        }
    }
    
    var mainButtonColor: Color {
        switch viewModel.currentDayStatus {
        case .learned, .none: return viewModel.accentColor
        case .freezed: return viewModel.freezeColor
        }
    }
    
    var body: some View {
        VStack(spacing: 30) {
            
            if viewModel.goal.isGoalCompleted {
                // MARK: Goal Completed State
                VStack(spacing: 20) {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 40))
                        .foregroundColor(viewModel.accentColor)
                    
                    VStack(spacing: 8) {
                        Text("Will done!")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        Text("Goal completed! start learning again or\nset new learning goal")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(height: 250)
                
                VStack(spacing: 12) {
                    Button(action: viewModel.startUpdateGoal) {
                        Text("Set new learning goal")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(viewModel.accentColor)
                            .cornerRadius(25)
                    }
                    
                    Button(action: viewModel.setSameGoal) {
                        Text("Set same learning goal and duration")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 50)
                
            } else {
                // MARK: Active Logging State
                
                Button(action: viewModel.logAsLearned) {
                    Text(mainButtonText)
                        .font(.title2.bold())
                        .foregroundColor(viewModel.currentDayStatus == .freezed ? .white : .black)
                        .multilineTextAlignment(.center)
                        .frame(width: 250, height: 250)
                        .background(
                            Circle()
                                .fill(mainButtonColor)
                                .shadow(color: mainButtonColor.opacity(0.5), radius: 10, x: 0, y: 5)
                        )
                }
                .disabled(viewModel.isTodayLogged)
                
                // Log as Freezed Button
                Button(action: viewModel.logAsFreezed) {
                    Text("Log as Freezed")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(viewModel.freezeColor)
                        .cornerRadius(25)
                }
                .disabled(!viewModel.canLogFreezed)
                .opacity(viewModel.canLogFreezed ? 1.0 : 0.5)
                .padding(.horizontal, 50)
            }
        }
    }
}

// MARK: - Navigation Views (Goal Setting) (UNMODIFIED)

struct LearningGoalView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ActivityViewModel
    
    // Local state for the new goal being set
    @State private var newTopic: String
    @State private var newDuration: DurationType?
    
    let viewM1 = ViewModel1()
    
    init(viewModel: ActivityViewModel) {
        self.viewModel = viewModel
        _newTopic = State(initialValue: viewModel.goal.topic)
        _newDuration = State(initialValue: viewModel.goal.duration)
    }
    
    // Helper function to handle saving logic (either direct or via alert)
    private func handleSave() {
        guard let duration = newDuration, !newTopic.isEmpty else { return }

        if viewModel.hasActiveStreak {
            // Trigger the alert on the ActivityView
            viewModel.isShowingStreakAlert = true
        } else {
            // Save immediately if no streak to lose
            viewModel.saveNewGoal(topic: newTopic, duration: duration)
        }
    }
    
    var body: some View {
        ZStack {
            viewM1.backgroundColor.edgesIgnoringSafeArea(.all)
            
            VStack(alignment: .leading, spacing: 30) {
                
                // Header (Back button and Checkmark)
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .font(.title2)
                    }
                    Spacer()
                    Text("Learning Goal")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    // Checkmark button that triggers the new save logic
                    Button(action: handleSave) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(viewM1.accentColor)
                            .font(.title2)
                    }
                    .disabled(newTopic.isEmpty || newDuration == nil)
                }
                .padding(.horizontal, 20)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("I want to learn")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                    
                    TextField("", text: $newTopic)
                        .foregroundColor(.white)
                        .font(.title3)
                        .keyboardType(.default)
                        .autocapitalization(.words)
                        .disableAutocorrection(true)
                    
                    Rectangle()
                        .fill(Color.gray.opacity(0.5))
                        .frame(height: 1)
                }
                .padding(.horizontal, 20)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("I want to learn it in a")
                        .foregroundColor(.white)
                        .font(.system(size: 24, weight: .medium))
                        .padding(.top, 15)
                    
                    HStack(spacing: 10) {
                        ForEach(DurationType.allCases) { duration in
                            DurationPicker(
                                duration: duration,
                                selected: $newDuration,
                                viewM: viewM1
                            )
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .padding(.top)
        }
        .navigationBarHidden(true)
    }
}

struct NewGoalInputView: View {
    @State private var newTopic: String = ""
    @State private var newDuration: DurationType? = .week
    @State private var navigateToActivity = false
    
    let viewM1 = ViewModel1()
    
    var body: some View {
        NavigationStack {
            ZStack {
                viewM1.backgroundColor.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 40) {
                    Spacer().frame(height: 40)
                    
                    VStack(spacing: 4) {
                        Fireicon().padding(.bottom, 40)
                        Text("Hello Learner")
                            .font(.system(size: 36, weight: .bold)).foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("This app will help you learn everyday!")
                            .foregroundColor(.gray).font(.title3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }.padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("I want to learn")
                            .font(.system(size: 24, weight: .medium)).foregroundColor(.white.opacity(0.9))
                        
                        TextField("Swift", text: $newTopic)
                            .foregroundColor(.white.opacity(100))
                            .font(.title3)
                            .padding(.bottom, 9)
                        
                        Rectangle().fill(Color.gray.opacity(0.5)).frame(height: 1)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("I want to learn it in a")
                                .foregroundColor(.gray.opacity(0.9)).font(.system(size: 24, weight: .medium)).padding(.top, 15)
                            HStack(spacing: 5) {
                                ForEach(DurationType.allCases) { duration in
                                    DurationPicker(duration: duration, selected: $newDuration, viewM: viewM1)
                                }
                                Spacer()
                            }
                        }
                    }.padding(.horizontal, 20)
                    
                    Spacer()
                    
                    NavigationLink(
                        destination: ActivityView(viewModel: ActivityViewModel(
                            goal: LearningGoal(topic: newTopic, duration: newDuration ?? .week)
                        )),
                        isActive: $navigateToActivity
                    ) {
                        Text("Start learning").font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                            .background(newTopic.isEmpty ? Color.gray.opacity(0.5) : viewM1.accentColor).cornerRadius(25)
                    }
                    .disabled(newTopic.isEmpty || newDuration == nil)
                    .padding(.horizontal).padding(.bottom, 30)
                }
            }
        }
    }
}

// MARK: - Custom Alert Modifier (UNMODIFIED)

struct UpdateAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    var onUpdate: (String, DurationType) -> Void // Now accepts topic and duration
    var accentColor: Color
    
    // Add local state to hold the new goal details temporarily
    @Binding var tempTopic: String
    @Binding var tempDuration: DurationType
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Group {
                    if isPresented {
                        Color.black.opacity(0.6)
                            .edgesIgnoringSafeArea(.all)
                            .onTapGesture { isPresented = false }
                        
                        VStack(spacing: 20) {
                            Text("Update Learning goal")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Text("If you update now, your streak will start over.")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                            
                            HStack {
                                Button("Dismiss") {
                                    isPresented = false
                                }
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.gray.opacity(0.3))
                                .cornerRadius(12)
                                
                                Button("Update") {
                                    onUpdate(tempTopic, tempDuration) // Pass the temporary values to the action
                                }
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(accentColor)
                                .cornerRadius(12)
                            }
                        }
                        .padding(25)
                        .frame(maxWidth: 300)
                        .background(Color(red: 0.1, green: 0.1, blue: 0.1))
                        .cornerRadius(16)
                    }
                }
            )
    }
}

extension View {
    // Modified extension to handle temporary data for the alert
    func updateAlert(isPresented: Binding<Bool>, onUpdate: @escaping (String, DurationType) -> Void, accentColor: Color, topic: Binding<String>, duration: Binding<DurationType>) -> some View {
        self.modifier(UpdateAlertModifier(isPresented: isPresented, onUpdate: onUpdate, accentColor: accentColor, tempTopic: topic, tempDuration: duration))
    }
}


// MARK: - Activity View (Final)

struct ActivityView: View {
    @ObservedObject var viewModel: ActivityViewModel
    
    // Local state variables for the new goal, managed by the LearningGoalView
    // and passed to the alert modifier below.
    @State private var tempNewTopic: String = ""
    @State private var tempNewDuration: DurationType = .week
    
    // New state to control the FullCalendarView sheet
    @State private var isShowingFullCalendar = false

    var body: some View {
        VStack(spacing: 24) {
            
            // Header (Activity, Calendar Icon, Profile Icon)
            HStack {
                Text("Activity")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                HStack(spacing: 16) {
                    // **Calendar Button - Toggles the new sheet**
                    Button {
                        isShowingFullCalendar = true
                    } label: {
                        Image(systemName: "calendar")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            // Calendar and Stats Card
            CalendarCardView(viewModel: viewModel)
            
            Spacer()
            
            // Log Buttons and Status
            LogActionSection(viewModel: viewModel)
            
            // Freeze Usage Text
            Text("\(viewModel.goal.daysFreezed) out of \(viewModel.goal.totalFreezesAllowed) Freezes used")
                .foregroundColor(.gray)
                .font(.footnote)
                .padding(.bottom, 40)
            
            Spacer()
        }
        .background(Color.black.ignoresSafeArea())
        .navigationBarHidden(true)
        .sheet(isPresented: $viewModel.isShowingGoalUpdate) {
            // Pass the temporary states down to the sheet so we can capture them later
            LearningGoalView(viewModel: viewModel)
        }
        // **New Sheet for Full Calendar**
        .sheet(isPresented: $isShowingFullCalendar) {
            FullCalendarView(viewModel: viewModel)
        }
        // The alert now uses the saved temporary values and calls the full save action on confirmation.
        .updateAlert(
            isPresented: $viewModel.isShowingStreakAlert,
            onUpdate: viewModel.saveNewGoal, // Calls the final save function
            accentColor: viewModel.accentColor,
            topic: $tempNewTopic, // Passed to the modifier's local state
            duration: $tempNewDuration // Passed to the modifier's local state
        )
        // Helper to ensure the temporary states are updated when the sheet is shown
        .onChange(of: viewModel.isShowingGoalUpdate) { newValue in
            if newValue {
                tempNewTopic = viewModel.goal.topic
                tempNewDuration = viewModel.goal.duration
            }
        }
    }
}

struct ContentView: View {
    var body: some View {
        NewGoalInputView()
    }
}
 
#Preview {
    ContentView()
}
