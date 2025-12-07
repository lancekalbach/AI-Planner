import Foundation

class AIMealPlanningService: ObservableObject {
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    func generateMealPlan(for days: Int, preferences: MealPreferences) async throws -> MealPlan {
        let prompt = buildPrompt(days: days, preferences: preferences)
        
        let requestBody: [String: Any] = [
            "model": "gpt-4",
            "messages": [
                [
                    "role": "system",
                    "content": "You are a helpful meal planning assistant. Generate meal plans in JSON format."
                ],
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "temperature": 0.7
        ]
        
        guard let url = URL(string: baseURL) else {
            throw ServiceError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw ServiceError.apiError
        }
        
        let apiResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
        
        // Parse the meal plan from the response
        return try parseMealPlan(from: apiResponse, days: days, preferences: preferences)
    }
    
    private func buildPrompt(days: Int, preferences: MealPreferences) -> String {
        var prompt = "Generate a \(days)-day meal plan with the following preferences:\n\n"
        
        if !preferences.dietaryRestrictions.isEmpty {
            prompt += "Dietary restrictions: \(preferences.dietaryRestrictions.map { $0.rawValue }.joined(separator: ", "))\n"
        }
        
        if !preferences.cuisinePreferences.isEmpty {
            prompt += "Preferred cuisines: \(preferences.cuisinePreferences.joined(separator: ", "))\n"
        }
        
        if let calorieGoal = preferences.calorieGoal {
            prompt += "Daily calorie goal: \(calorieGoal)\n"
        }
        
        prompt += "Servings per meal: \(preferences.servings)\n"
        prompt += "Cooking skill level: \(preferences.cookingSkillLevel.rawValue)\n"
        
        if !preferences.avoidIngredients.isEmpty {
            prompt += "Avoid these ingredients: \(preferences.avoidIngredients.joined(separator: ", "))\n"
        }
        
        if !preferences.favoriteIngredients.isEmpty {
            prompt += "Favorite ingredients: \(preferences.favoriteIngredients.joined(separator: ", "))\n"
        }
        
        prompt += "\nFor each meal, provide:\n"
        prompt += "- Name\n"
        prompt += "- Description\n"
        prompt += "- Ingredients with quantities and units\n"
        prompt += "- Step-by-step instructions\n"
        prompt += "- Prep time and cook time in minutes\n"
        prompt += "- Estimated calories, protein, carbs, and fat\n"
        prompt += "- Meal type (breakfast, lunch, dinner, snack)\n"
        
        prompt += "\nReturn the response as a JSON object with this structure:\n"
        prompt += """
        {
          "meals": [
            {
              "name": "Meal Name",
              "description": "Description",
              "ingredients": [
                {"name": "Ingredient", "quantity": 2, "unit": "cups", "category": "Produce"}
              ],
              "instructions": ["Step 1", "Step 2"],
              "prepTime": 15,
              "cookTime": 30,
              "servings": 4,
              "nutritionInfo": {
                "calories": 500,
                "protein": 25,
                "carbs": 50,
                "fat": 20
              },
              "mealType": "dinner",
              "tags": ["tag1", "tag2"]
            }
          ]
        }
        """
        
        return prompt
    }
    
    private func parseMealPlan(from response: OpenAIResponse, days: Int, preferences: MealPreferences) throws -> MealPlan {
        guard let content = response.choices.first?.message.content else {
            throw ServiceError.invalidResponse
        }
        
        // Extract JSON from the response (might be wrapped in markdown code blocks)
        let jsonString = extractJSON(from: content)
        guard let jsonData = jsonString.data(using: .utf8) else {
            throw ServiceError.invalidResponse
        }
        
        let mealPlanData = try JSONDecoder().decode(MealPlanData.self, from: jsonData)
        
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .day, value: days - 1, to: startDate) ?? startDate
        
        var mealPlanItems: [MealPlanItem] = []
        var currentDate = startDate
        
        for mealData in mealPlanData.meals {
            let meal = Meal(
                name: mealData.name,
                description: mealData.description,
                ingredients: mealData.ingredients.map { ing in
                    Ingredient(
                        name: ing.name,
                        quantity: ing.quantity,
                        unit: ing.unit,
                        category: GroceryCategory(rawValue: ing.category) ?? .other
                    )
                },
                instructions: mealData.instructions,
                prepTime: mealData.prepTime,
                cookTime: mealData.cookTime,
                servings: mealData.servings,
                nutritionInfo: mealData.nutritionInfo,
                mealType: MealType(rawValue: mealData.mealType) ?? .dinner,
                tags: mealData.tags
            )
            
            mealPlanItems.append(MealPlanItem(
                date: currentDate,
                mealType: meal.mealType,
                meal: meal
            ))
            
            // Move to next day if we've added all meals for the day
            if mealPlanItems.count % 3 == 0 {
                currentDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
            }
        }
        
        return MealPlan(
            startDate: startDate,
            endDate: endDate,
            meals: mealPlanItems,
            preferences: preferences
        )
    }
    
    private func extractJSON(from content: String) -> String {
        // Remove markdown code blocks if present
        var json = content.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if json.hasPrefix("```json") {
            json = String(json.dropFirst(7))
        } else if json.hasPrefix("```") {
            json = String(json.dropFirst(3))
        }
        
        if json.hasSuffix("```") {
            json = String(json.dropLast(3))
        }
        
        return json.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Response Models

struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
        
        struct Message: Codable {
            let content: String
        }
    }
}

struct MealPlanData: Codable {
    let meals: [MealData]
}

struct MealData: Codable {
    let name: String
    let description: String
    let ingredients: [IngredientData]
    let instructions: [String]
    let prepTime: Int
    let cookTime: Int
    let servings: Int
    let nutritionInfo: NutritionInfo?
    let mealType: String
    let tags: [String]
}

struct IngredientData: Codable {
    let name: String
    let quantity: Double
    let unit: String
    let category: String
}

enum ServiceError: Error {
    case invalidURL
    case apiError
    case invalidResponse
}

