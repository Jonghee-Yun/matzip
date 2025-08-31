import Foundation
import CoreLocation

struct Restaurant: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let category: RestaurantCategory
    let address: String
    let coordinate: Coordinate
    let phoneNumber: String?
    var rating: Double
    var reviewCount: Int
    let priceRange: PriceRange
    let openingHours: OpeningHours?
    let description: String
    let imageURLs: [String]
    var isFavorite: Bool
    
    var distanceText: String? {
        didSet {
            // Will be set by location service
        }
    }
    
    // Helper to get CLLocationCoordinate2D
    var clLocationCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }
}

struct Coordinate: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    
    init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
    
    init(from coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
}

enum RestaurantCategory: String, CaseIterable, Codable {
    case all = "전체"
    case korean = "한식"
    case chinese = "중식"
    case japanese = "일식"
    case western = "양식"
    case italian = "이탈리안"
    case mexican = "멕시칸"
    case cafe = "카페"
    case fastfood = "패스트푸드"
    case dessert = "디저트"
    case other = "기타"
    
    var displayName: String {
        return self.rawValue
    }
    
    var systemImage: String {
        switch self {
        case .all: return "list.bullet"
        case .korean: return "bowl.fill"
        case .chinese: return "takeoutbag.and.cup.and.straw.fill"
        case .japanese: return "fish.fill"
        case .western: return "fork.knife"
        case .italian: return "leaf.fill"
        case .mexican: return "flame.fill"
        case .cafe: return "cup.and.saucer.fill"
        case .fastfood: return "hamburger.fill"
        case .dessert: return "birthday.cake.fill"
        case .other: return "utensils"
        }
    }
}

enum PriceRange: Int, CaseIterable, Codable {
    case low = 1
    case medium = 2
    case high = 3
    case luxury = 4
    
    var displayText: String {
        String(repeating: "₩", count: rawValue)
    }
    
    var description: String {
        switch self {
        case .low: return "1만원 미만"
        case .medium: return "1-2만원"
        case .high: return "2-5만원"
        case .luxury: return "5만원 이상"
        }
    }
}

struct OpeningHours: Codable, Equatable {
    let monday: DayHours?
    let tuesday: DayHours?
    let wednesday: DayHours?
    let thursday: DayHours?
    let friday: DayHours?
    let saturday: DayHours?
    let sunday: DayHours?
    
    struct DayHours: Codable, Equatable {
        let openTime: String // "09:00" format
        let closeTime: String // "21:00" format
        let isOpen: Bool
        let breakTime: BreakTime?
        
        struct BreakTime: Codable, Equatable {
            let start: String // "14:30" format
            let end: String // "17:00" format
        }
        
        var displayText: String {
            guard isOpen else { return "휴무" }
            
            if let breakTime = breakTime {
                return "\(openTime) - \(breakTime.start), \(breakTime.end) - \(closeTime)"
            } else {
                return "\(openTime) - \(closeTime)"
            }
        }
        
        func isCurrentlyOpen() -> Bool {
            guard isOpen else { return false }
            
            let now = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            let currentTime = formatter.string(from: now)
            
            // Check if currently in break time
            if let breakTime = breakTime {
                if currentTime >= breakTime.start && currentTime < breakTime.end {
                    return false
                }
            }
            
            return currentTime >= openTime && currentTime < closeTime
        }
    }
    
    func todayHours() -> DayHours? {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date())
        
        switch today {
        case 1: return sunday
        case 2: return monday
        case 3: return tuesday
        case 4: return wednesday
        case 5: return thursday
        case 6: return friday
        case 7: return saturday
        default: return nil
        }
    }
    
    func hoursForDay(_ weekday: Int) -> DayHours? {
        switch weekday {
        case 1: return sunday
        case 2: return monday
        case 3: return tuesday
        case 4: return wednesday
        case 5: return thursday
        case 6: return friday
        case 7: return saturday
        default: return nil
        }
    }
    
    var isCurrentlyOpen: Bool {
        return todayHours()?.isCurrentlyOpen() ?? false
    }
    
    var todayStatus: String {
        guard let todayHours = todayHours() else { return "영업시간 정보 없음" }
        
        if todayHours.isCurrentlyOpen() {
            return "영업중 - \(todayHours.closeTime)까지"
        } else if todayHours.isOpen {
            return "영업종료 - 내일 \(todayHours.openTime)부터"
        } else {
            return "휴무"
        }
    }
    
    var weeklySchedule: [(day: String, hours: DayHours?)] {
        return [
            ("월", monday),
            ("화", tuesday),
            ("수", wednesday),
            ("목", thursday),
            ("금", friday),
            ("토", saturday),
            ("일", sunday)
        ]
    }
}

