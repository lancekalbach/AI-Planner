import Foundation
import CoreLocation
import MapKit

class GroceryNavigationService: NSObject, ObservableObject {
    @Published var currentLocation: CLLocation?
    @Published var storeLocation: CLLocation?
    @Published var isNavigating: Bool = false
    @Published var currentRoute: [GroceryCategory] = []
    @Published var currentCategoryIndex: Int = 0
    
    private let locationManager = CLLocationManager()
    
    override init() {
        super.init()
        setupLocationManager()
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startNavigation(for groceryList: GroceryList) {
        currentRoute = groceryList.optimizedRoute
        currentCategoryIndex = 0
        isNavigating = true
    }
    
    func nextCategory() {
        if currentCategoryIndex < currentRoute.count - 1 {
            currentCategoryIndex += 1
        }
    }
    
    func previousCategory() {
        if currentCategoryIndex > 0 {
            currentCategoryIndex -= 1
        }
    }
    
    var currentCategory: GroceryCategory? {
        guard currentCategoryIndex < currentRoute.count else { return nil }
        return currentRoute[currentCategoryIndex]
    }
    
    var progress: Double {
        guard !currentRoute.isEmpty else { return 0 }
        return Double(currentCategoryIndex + 1) / Double(currentRoute.count)
    }
    
    func getDirections(to category: GroceryCategory, in storeLayout: StoreLayout?) -> String? {
        guard let layout = storeLayout,
              let section = layout.sections.first(where: { $0.category == category }) else {
            return "Find items in the \(category.rawValue) section"
        }
        
        var directions = "Go to \(category.rawValue) section"
        
        if let aisle = section.aisle {
            directions += " (Aisle \(aisle))"
        }
        
        return directions
    }
    
    func calculateDistance(to category: GroceryCategory, in storeLayout: StoreLayout?) -> Double? {
        guard let current = currentLocation,
              let layout = storeLayout,
              let section = layout.sections.first(where: { $0.category == category }),
              let location = section.location else {
            return nil
        }
        
        let targetLocation = CLLocation(
            latitude: location.latitude,
            longitude: location.longitude
        )
        
        return current.distance(from: targetLocation)
    }
}

extension GroceryNavigationService: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        currentLocation = locations.last
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        default:
            break
        }
    }
}

