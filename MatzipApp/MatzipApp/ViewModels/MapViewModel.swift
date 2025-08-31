import Foundation
import MapKit
import SwiftUI
import Combine

class MapViewModel: ObservableObject {
    @Published var restaurants: [Restaurant] = []
    @Published var selectedRestaurant: Restaurant?
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.5665, longitude: 126.9780), // 서울 중심
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @Published var isLoading = false
    @Published var selectedCategory: RestaurantCategory = .all
    
    private let coreDataService = CoreDataService()
    private let locationManager = CLLocationManager()
    private var allRestaurants: [Restaurant] = []
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadRestaurants()
        setupLocationManager()
    }
    
    func loadRestaurants() {
        isLoading = true
        
        // Core Data에서 맛집 데이터 로드
        coreDataService.fetchRestaurants()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("❌ Failed to load restaurants from Core Data: \(error)")
                        // 실패 시 샘플 데이터로 폴백
                        self.allRestaurants = self.generateSampleRestaurants()
                        self.applyFilter()
                    }
                    self.isLoading = false
                },
                receiveValue: { restaurants in
                    self.allRestaurants = restaurants.isEmpty ? self.generateSampleRestaurants() : restaurants
                    self.applyFilter()
                }
            )
            .store(in: &cancellables)
    }
    
    func filterRestaurants(by category: RestaurantCategory) {
        selectedCategory = category
        applyFilter()
    }
    
    private func applyFilter() {
        if selectedCategory == .all {
            restaurants = allRestaurants
        } else {
            restaurants = allRestaurants.filter { $0.category == selectedCategory }
        }
    }
    
    func selectRestaurant(_ restaurant: Restaurant) {
        selectedRestaurant = restaurant
        // 선택된 맛집 위치로 지도 중심 이동
        withAnimation {
            region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(
                    latitude: restaurant.coordinate.latitude,
                    longitude: restaurant.coordinate.longitude
                ),
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
        }
    }
    
    func moveToCurrentLocation() {
        locationManager.requestWhenInUseAuthorization()
        
        if let location = locationManager.location {
            withAnimation {
                region = MKCoordinateRegion(
                    center: location.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                )
            }
        }
    }
    
    private func setupLocationManager() {
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    // MARK: - Sample Data
    
    private func generateSampleRestaurants() -> [Restaurant] {
        return [
            Restaurant(
                id: "map_rest1",
                name: "경복궁 한정식",
                category: .korean,
                address: "서울시 종로구 사직로 161",
                coordinate: Coordinate(latitude: 37.5796, longitude: 126.9770),
                phoneNumber: "02-3700-3900",
                rating: 4.8,
                reviewCount: 234,
                priceRange: .high,
                openingHours: OpeningHours(
                    monday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
                    tuesday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
                    wednesday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
                    thursday: OpeningHours.DayHours(openTime: "11:00", closeTime: "21:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
                    friday: OpeningHours.DayHours(openTime: "11:00", closeTime: "22:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
                    saturday: OpeningHours.DayHours(openTime: "11:00", closeTime: "22:00", isOpen: true, breakTime: OpeningHours.DayHours.BreakTime(start: "15:00", end: "17:00")),
                    sunday: OpeningHours.DayHours(openTime: "12:00", closeTime: "20:00", isOpen: true, breakTime: nil)
                ),
                description: "경복궁 근처의 전통 한정식 맛집",
                imageURLs: [],
                isFavorite: false
            ),
            Restaurant(
                id: "map_rest2",
                name: "명동 칼국수",
                category: .korean,
                address: "서울시 중구 명동길 74",
                coordinate: Coordinate(latitude: 37.5636, longitude: 126.9822),
                phoneNumber: "02-318-8292",
                rating: 4.5,
                reviewCount: 567,
                priceRange: .low,
                openingHours: generateStandardOpeningHours(openTime: "10:00", closeTime: "20:00", closedDay: 7),
                description: "명동의 유명한 칼국수 전문점",
                imageURLs: [],
                isFavorite: true
            ),
            Restaurant(
                id: "map_rest3",
                name: "강남 이탈리안",
                category: .italian,
                address: "서울시 강남구 테헤란로 152",
                coordinate: Coordinate(latitude: 37.5000, longitude: 127.0270),
                phoneNumber: "02-2187-3456",
                rating: 4.6,
                reviewCount: 189,
                priceRange: .medium,
                openingHours: generateStandardOpeningHours(openTime: "11:30", closeTime: "22:00", closedDay: 2),
                description: "정통 이탈리안 요리 전문점",
                imageURLs: [],
                isFavorite: false
            ),
            Restaurant(
                id: "map_rest4",
                name: "홍대 파스타",
                category: .italian,
                address: "서울시 마포구 와우산로 94",
                coordinate: Coordinate(latitude: 37.5563, longitude: 126.9236),
                phoneNumber: "02-324-7890",
                rating: 4.3,
                reviewCount: 298,
                priceRange: .medium,
                openingHours: generateStandardOpeningHours(openTime: "12:00", closeTime: "24:00"),
                description: "홍대 젊은이들이 사랑하는 파스타 맛집",
                imageURLs: [],
                isFavorite: false
            ),
            Restaurant(
                id: "map_rest5",
                name: "신촌 일식",
                category: .japanese,
                address: "서울시 서대문구 신촌로 83",
                coordinate: Coordinate(latitude: 37.5551, longitude: 126.9366),
                phoneNumber: "02-393-2468",
                rating: 4.4,
                reviewCount: 156,
                priceRange: .medium,
                openingHours: generateStandardOpeningHours(openTime: "17:00", closeTime: "23:00", closedDay: 1),
                description: "신선한 회와 초밥을 제공하는 일식당",
                imageURLs: [],
                isFavorite: true
            ),
            Restaurant(
                id: "map_rest6",
                name: "이태원 멕시칸",
                category: .mexican,
                address: "서울시 용산구 이태원로 177",
                coordinate: Coordinate(latitude: 37.5349, longitude: 126.9945),
                phoneNumber: "02-797-1357",
                rating: 4.2,
                reviewCount: 134,
                priceRange: .medium,
                openingHours: generateStandardOpeningHours(openTime: "11:00", closeTime: "02:00"),
                description: "정통 멕시칸 타코와 부리또",
                imageURLs: [],
                isFavorite: false
            )
        ]
    }
    
    private func generateStandardOpeningHours(openTime: String, closeTime: String, closedDay: Int? = nil) -> OpeningHours {
        func createDayHours(day: Int) -> OpeningHours.DayHours? {
            if let closedDay = closedDay, day == closedDay {
                return OpeningHours.DayHours(openTime: "", closeTime: "", isOpen: false, breakTime: nil)
            }
            return OpeningHours.DayHours(openTime: openTime, closeTime: closeTime, isOpen: true, breakTime: nil)
        }
        
        return OpeningHours(
            monday: createDayHours(day: 2),
            tuesday: createDayHours(day: 3),
            wednesday: createDayHours(day: 4),
            thursday: createDayHours(day: 5),
            friday: createDayHours(day: 6),
            saturday: createDayHours(day: 7),
            sunday: createDayHours(day: 1)
        )
    }
}