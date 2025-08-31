import SwiftUI

struct OpeningHoursView: View {
    let openingHours: OpeningHours?
    @State private var showFullSchedule = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let openingHours = openingHours {
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.secondary)
                        .font(.caption)
                    
                    Text(openingHours.todayStatus)
                        .font(.subheadline)
                        .foregroundColor(openingHours.isCurrentlyOpen ? .green : .secondary)
                    
                    Spacer()
                    
                    Button(showFullSchedule ? "접기" : "전체보기") {
                        withAnimation {
                            showFullSchedule.toggle()
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                
                if showFullSchedule {
                    Divider()
                        .padding(.vertical, 4)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("운영시간")
                            .font(.headline)
                            .padding(.bottom, 4)
                        
                        ForEach(Array(openingHours.weeklySchedule.enumerated()), id: \.offset) { index, schedule in
                            HStack {
                                Text(schedule.day)
                                    .font(.system(.body, design: .monospaced))
                                    .frame(width: 20, alignment: .leading)
                                    .foregroundColor(.secondary)
                                
                                if let dayHours = schedule.hours {
                                    Text(dayHours.displayText)
                                        .font(.body)
                                        .foregroundColor(dayHours.isOpen ? .primary : .secondary)
                                } else {
                                    Text("정보 없음")
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                // 현재 운영중인지 표시 (오늘인 경우)
                                if isToday(weekday: index + 1), 
                                   let dayHours = schedule.hours,
                                   dayHours.isCurrentlyOpen() {
                                    Circle()
                                        .fill(Color.green)
                                        .frame(width: 8, height: 8)
                                }
                            }
                        }
                    }
                }
            } else {
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.secondary)
                        .font(.caption)
                    
                    Text("운영시간 정보 없음")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func isToday(weekday: Int) -> Bool {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date())
        return today == weekday
    }
}

// Compact version for list views
struct CompactOpeningHoursView: View {
    let openingHours: OpeningHours?
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "clock")
                .foregroundColor(.secondary)
                .font(.caption2)
            
            if let openingHours = openingHours {
                Text(openingHours.todayStatus)
                    .font(.caption)
                    .foregroundColor(openingHours.isCurrentlyOpen ? .green : .secondary)
            } else {
                Text("운영시간 정보 없음")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        // Sample with full opening hours
        OpeningHoursView(openingHours: OpeningHours(
            monday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
            tuesday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
            wednesday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
            thursday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
            friday: OpeningHours.DayHours(openTime: "11:00", closeTime: "22:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
            saturday: OpeningHours.DayHours(openTime: "11:00", closeTime: "22:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
            sunday: OpeningHours.DayHours(openTime: "12:00", closeTime: "20:00", isOpen: true, breakTime: nil)
        ))
        
        // Sample with nil opening hours
        OpeningHoursView(openingHours: nil)
        
        // Compact version
        CompactOpeningHoursView(openingHours: OpeningHours(
            monday: OpeningHours.DayHours(openTime: "10:00", closeTime: "22:00", isOpen: true, breakTime: nil),
            tuesday: OpeningHours.DayHours(openTime: "10:00", closeTime: "22:00", isOpen: true, breakTime: nil),
            wednesday: OpeningHours.DayHours(openTime: "10:00", closeTime: "22:00", isOpen: true, breakTime: nil),
            thursday: OpeningHours.DayHours(openTime: "10:00", closeTime: "22:00", isOpen: true, breakTime: nil),
            friday: OpeningHours.DayHours(openTime: "10:00", closeTime: "22:00", isOpen: true, breakTime: nil),
            saturday: OpeningHours.DayHours(openTime: "10:00", closeTime: "22:00", isOpen: true, breakTime: nil),
            sunday: OpeningHours.DayHours(openTime: "", closeTime: "", isOpen: false, breakTime: nil)
        ))
    }
    .padding()
}