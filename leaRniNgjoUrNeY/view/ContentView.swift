//
//  ContentView.swift
//  leaRniNgjoUrNeY
//
//  Created by Shaima Alnasser on 29/04/1447 AH.
//
// MARK: - Activity Sub-Views

// MARK: - Activity Sub-Views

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
                
                // Left Button with glassEffect()
                Button {
                    if let newDate = calendar.date(byAdding: .weekOfYear, value: -1, to: currentWeek) {
                        currentWeek = newDate
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white) // Changed to white for better contrast over the glass
                        .padding(8) // Added padding to make the glass effect visible
                        .background(
                            Color.clear // Ensure the background is clear before applying the effect
                                .glassEffect() // Apply the effect here
                                .clipShape(Circle())
                        )
                }
                
                // Right Button with glassEffect()
                Button {
                    if let newDate = calendar.date(byAdding: .weekOfYear, value: 1, to: currentWeek) {
                        currentWeek = newDate
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white) // Changed to white for better contrast over the glass
                        .padding(8) // Added padding to make the glass effect visible
                        .background(
                            Color.clear // Ensure the background is clear before applying the effect
                                .glassEffect() // Apply the effect here
                                .clipShape(Circle())
                        )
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
            
            // --- UPDATED Stats Section ---
            VStack(alignment: .leading, spacing: 12) {
                // Goal and Duration Display
                HStack {
                    Text("Learning **\(viewModel.goal.topic)**")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(viewModel.goal.duration.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.4))
                        .cornerRadius(12)
                }
                .padding(.top, 8) // Add some space from the calendar grid
                
                // Stats Boxes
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
            // --- END UPDATED Stats Section ---
        }
        .padding()
        .background(Color(red: 0.1, green: 0.1, blue: 0.1))
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
}
