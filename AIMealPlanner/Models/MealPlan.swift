import Foundation

struct MealPlan: Identifiable, Codable {
    let id: UUID
    var startDate: Date
    var endDate: Date
    var meals: [MealPlanItem]
    var preferences: MealPreferences
    
    init(id: UUID = UUID(), startDate: Date, endDate: Date, meals: [MealPlanItem] = [], preferences: MealPreferences) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.meals = meals
        self.preferences = preferences
    }
    
    var allIngredients: [Ingredient] {
        meals.flatMap { $0.meal.ingredients }
    }
    
    var groceryList: GroceryList {
        GroceryList(items: consolidateIngredients(allIngredients))
    }
    
    private func consolidateIngredients(_ ingredients: [Ingredient]) -> [Ingredient] {
        var consolidated: [String: Ingredient] = [:]
        
        for ingredient in ingredients {
            let key = "\(ingredient.name.lowercased())-\(ingredient.unit)"
            if let existing = consolidated[key] {
                consolidated[key] = Ingredient(
                    id: existing.id,
                    name: existing.name,
                    quantity: existing.quantity + ingredient.quantity,
                    unit: existing.unit,
                    category: existing.category,
                    notes: existing.notes
                )
            } else {
                consolidated[key] = ingredient
            }
        }
        
        return Array(consolidated.values).sorted { $0.category.rawValue < $1.category.rawValue }
    }
}

struct MealPlanItem: Identifiable, Codable {
    let id: UUID
    var date: Date
    var mealType: MealType
    var meal: Meal
    
    init(id: UUID = UUID(), date: Date, mealType: MealType, meal: Meal) {
        self.id = id
        self.date = date
        self.mealType = mealType
        self.meal = meal
    }
}

struct MealPreferences: Codable {
    var dietaryRestrictions: [DietaryRestriction]
    var cuisinePreferences: [String]
    var calorieGoal: Int?
    var servings: Int
    var cookingSkillLevel: CookingSkillLevel
    var avoidIngredients: [String]
    var favoriteIngredients: [String]
    
    init(dietaryRestrictions: [DietaryRestriction] = [], cuisinePreferences: [String] = [], calorieGoal: Int? = nil, servings: Int = 4, cookingSkillLevel: CookingSkillLevel = .intermediate, avoidIngredients: [String] = [], favoriteIngredients: [String] = []) {
        self.dietaryRestrictions = dietaryRestrictions
        self.cuisinePreferences = cuisinePreferences
        self.calorieGoal = calorieGoal
        self.servings = servings
        self.cookingSkillLevel = cookingSkillLevel
        self.avoidIngredients = avoidIngredients
        self.favoriteIngredients = favoriteIngredients
    }
}

enum DietaryRestriction: String, Codable, CaseIterable {
    case vegetarian = "Vegetarian"
    case vegan = "Vegan"
    case glutenFree = "Gluten-Free"
    case dairyFree = "Dairy-Free"
    case nutFree = "Nut-Free"
    case keto = "Keto"
    case paleo = "Paleo"
    case lowCarb = "Low-Carb"
    case lowSodium = "Low-Sodium"
}

enum CookingSkillLevel: String, Codable, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
}

