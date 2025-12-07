import Foundation

struct Ingredient: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var quantity: Double
    var unit: String
    var category: GroceryCategory
    var notes: String?
    
    init(id: UUID = UUID(), name: String, quantity: Double, unit: String, category: GroceryCategory, notes: String? = nil) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.category = category
        self.notes = notes
    }
    
    var displayName: String {
        "\(quantity.formatted()) \(unit) \(name)"
    }
}

enum GroceryCategory: String, Codable, CaseIterable {
    case produce = "Produce"
    case meat = "Meat & Seafood"
    case dairy = "Dairy"
    case bakery = "Bakery"
    case frozen = "Frozen"
    case pantry = "Pantry"
    case beverages = "Beverages"
    case snacks = "Snacks"
    case deli = "Deli"
    case health = "Health & Beauty"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .produce: return "🥬"
        case .meat: return "🥩"
        case .dairy: return "🥛"
        case .bakery: return "🍞"
        case .frozen: return "🧊"
        case .pantry: return "🥫"
        case .beverages: return "🥤"
        case .snacks: return "🍿"
        case .deli: return "🥓"
        case .health: return "💊"
        case .other: return "📦"
        }
    }
}

