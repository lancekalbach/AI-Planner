import Foundation

struct GroceryList: Identifiable, Codable {
    let id: UUID
    var items: [Ingredient]
    var storeLayout: StoreLayout?
    var createdAt: Date
    
    init(id: UUID = UUID(), items: [Ingredient], storeLayout: StoreLayout? = nil, createdAt: Date = Date()) {
        self.id = id
        self.items = items
        self.storeLayout = storeLayout
        self.createdAt = createdAt
    }
    
    var itemsByCategory: [GroceryCategory: [Ingredient]] {
        Dictionary(grouping: items, by: { $0.category })
    }
    
    var optimizedRoute: [GroceryCategory] {
        guard let layout = storeLayout else {
            return Array(Set(items.map { $0.category })).sorted { $0.rawValue < $1.rawValue }
        }
        return layout.optimizeRoute(for: Array(Set(items.map { $0.category })))
    }
}

struct StoreLayout: Codable {
    var sections: [StoreSection]
    
    func optimizeRoute(for categories: [GroceryCategory]) -> [GroceryCategory] {
        // Simple optimization: order by section position
        let categoryPositions = Dictionary(uniqueKeysWithValues: sections.enumerated().map { ($0.element.category, $0.offset) })
        
        return categories.sorted { category1, category2 in
            let pos1 = categoryPositions[category1] ?? Int.max
            let pos2 = categoryPositions[category2] ?? Int.max
            return pos1 < pos2
        }
    }
}

struct StoreSection: Identifiable, Codable {
    let id: UUID
    var category: GroceryCategory
    var aisle: String?
    var position: Int // For ordering sections in the store
    var location: StoreLocation?
    
    init(id: UUID = UUID(), category: GroceryCategory, aisle: String? = nil, position: Int, location: StoreLocation? = nil) {
        self.id = id
        self.category = category
        self.aisle = aisle
        self.position = position
        self.location = location
    }
}

struct StoreLocation: Codable {
    var latitude: Double
    var longitude: Double
    var floor: Int?
    
    init(latitude: Double, longitude: Double, floor: Int? = nil) {
        self.latitude = latitude
        self.longitude = longitude
        self.floor = floor
    }
}

