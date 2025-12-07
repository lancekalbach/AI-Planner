import Foundation

struct Meal: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String
    var ingredients: [Ingredient]
    var instructions: [String]
    var prepTime: Int // in minutes
    var cookTime: Int // in minutes
    var servings: Int
    var nutritionInfo: NutritionInfo?
    var mealType: MealType
    var tags: [String]
    
    init(id: UUID = UUID(), name: String, description: String, ingredients: [Ingredient], instructions: [String], prepTime: Int, cookTime: Int, servings: Int, nutritionInfo: NutritionInfo? = nil, mealType: MealType, tags: [String] = []) {
        self.id = id
        self.name = name
        self.description = description
        self.ingredients = ingredients
        self.instructions = instructions
        self.prepTime = prepTime
        self.cookTime = cookTime
        self.servings = servings
        self.nutritionInfo = nutritionInfo
        self.mealType = mealType
        self.tags = tags
    }
    
    var totalTime: Int {
        prepTime + cookTime
    }
}

enum MealType: String, Codable, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
    case dessert = "Dessert"
}

struct NutritionInfo: Codable {
    var calories: Int
    var protein: Double // in grams
    var carbs: Double // in grams
    var fat: Double // in grams
    var fiber: Double? // in grams
    var sugar: Double? // in grams
}

