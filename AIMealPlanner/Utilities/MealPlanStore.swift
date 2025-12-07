import Foundation
import SwiftUI

class MealPlanStore: ObservableObject {
    @Published var currentMealPlan: MealPlan?
    @Published var preferences: MealPreferences
    
    private var aiService: AIMealPlanningService?
    
    init() {
        // Load saved preferences
        if let data = UserDefaults.standard.data(forKey: "mealPreferences"),
           let prefs = try? JSONDecoder().decode(MealPreferences.self, from: data) {
            self.preferences = prefs
        } else {
            self.preferences = MealPreferences()
        }
        
        // Load saved meal plan
        if let data = UserDefaults.standard.data(forKey: "currentMealPlan"),
           let plan = try? JSONDecoder().decode(MealPlan.self, from: data) {
            self.currentMealPlan = plan
        }
        
        // Initialize AI service if API key is available
        if let apiKey = UserDefaults.standard.string(forKey: "apiKey"), !apiKey.isEmpty {
            self.aiService = AIMealPlanningService(apiKey: apiKey)
        }
    }
    
    func generateMealPlan(days: Int, preferences: MealPreferences) async throws -> MealPlan {
        guard let apiKey = UserDefaults.standard.string(forKey: "apiKey"), !apiKey.isEmpty else {
            throw ServiceError.apiError
        }
        
        let service = AIMealPlanningService(apiKey: apiKey)
        let mealPlan = try await service.generateMealPlan(for: days, preferences: preferences)
        
        // Save meal plan
        if let data = try? JSONEncoder().encode(mealPlan) {
            UserDefaults.standard.set(data, forKey: "currentMealPlan")
        }
        
        await MainActor.run {
            self.currentMealPlan = mealPlan
        }
        
        return mealPlan
    }
    
    func savePreferences() {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(data, forKey: "mealPreferences")
        }
    }
}

