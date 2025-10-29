//
//  fff.swift
//  leaRniNgjoUrNeY
//
//  Created by Shaima Alnasser on 30/04/1447 AH.
//import SwiftUI

/* MARK: - CalendarCard (Real Calendar)
struct CalendarCard: View {
    @State private var selectedDate: Date = Date()
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter
    
    private var currentMonthDates: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: selectedDate),
              let monthStart = monthInterval.start as Date? else { return [] }
        
        let days = calendar.range(of: .day, in: .month, for: monthStart) ?? 1..<1
        return days.compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - 1, to: monthStart)
        }
    }
    
    init() {
        dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM yyyy"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // MARK: Month Header
            HStack {
                Button(action: {
                    withAnimation {
                        changeMonth(by: -1)
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.orange)
                }
                
                Spacer()
                Text(dateFormatter.string(from: selectedDate))
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                
                Button(action: {
                    withAnimation {
                        changeMonth(by: 1)
                    }
                }) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.orange)
                }
            }
            
            // MARK: Days of Week
            let daysOfWeek = calendar.shortWeekdaySymbols
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day.uppercased())
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // MARK: Calendar Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                ForEach(currentMonthDates, id: \.self) { date in
                    let day = calendar.component(.day, from: date)
                    let isToday = calendar.isDateInToday(date)
                    
                    Text("\(day)")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .frame(width: 34, height: 34)
                        .background(
                            Circle()
                                .fill(isToday ? Color.orange : Color.clear)
                        )
                }
            }
            
            Divider().background(Color.white.opacity(0.2))
            
            // MARK: Stats Section
            Text("Learning Swift")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white)
            
            HStack(spacing: 12) {
                statBox(icon: "flame.fill", value: "3", label: "Days Learned", color: .orange)
                statBox(icon: "cube.box.fill", value: "1", label: "Day Freezed", color: .cyan)
            }
        }
        .padding()
        .background(Color(red: 0.12, green: 0.12, blue: 0.12))
        .cornerRadius(20)
        .padding(.horizontal)
    }
    
    // MARK: - Helper Views
    private func statBox(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .background(color.opacity(0.25))
        .cornerRadius(25)
    }
    
    // MARK: - Change Month
    private func changeMonth(by value: Int) {
        if let newDate = calendar.date(byAdding: .month, value: value, to: selectedDate) {
            selectedDate = newDate
        }
    }
}

// MARK: - Main Activity View
struct ActivityView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Text("Activity")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    HStack(spacing: 16) {
                        Image(systemName: "calendar")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.9))
                        Image(systemName: "person.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
                
                // Real Calendar
                CalendarCard()
                
                Spacer()
                
                // Buttons
                VStack(spacing: 20) {
                    Button(action: {}) {
                        Text("Log as Learned")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .frame(width: 260, height: 260)
                            .background(Color(red: 0.72, green: 0.27, blue: 0.0))
                            .clipShape(Circle())
                            .shadow(color: .orange.opacity(0.4), radius: 20, x: 0, y: 10)
                    }
                    
                    Button(action: {}) {
                        Text("Log as Freezed")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.cyan)
                            .cornerRadius(30)
                            .padding(.horizontal, 50)
                    }
                    
                    Text("1 out of 2 Freezes used")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    ActivityView()
}

*/
