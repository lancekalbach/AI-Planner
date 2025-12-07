import SwiftUI

struct MealPreferencesView: View {
    @EnvironmentObject var mealPlanStore: MealPlanStore
    @Environment(\.dismiss) var dismiss
    
    @State private var preferences: MealPreferences
    
    init() {
        _preferences = State(initialValue: MealPlanStore().preferences)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Dietary Restrictions")) {
                    ForEach(DietaryRestriction.allCases, id: \.self) { restriction in
                        Toggle(restriction.rawValue, isOn: Binding(
                            get: { preferences.dietaryRestrictions.contains(restriction) },
                            set: { isOn in
                                if isOn {
                                    preferences.dietaryRestrictions.append(restriction)
                                } else {
                                    preferences.dietaryRestrictions.removeAll { $0 == restriction }
                                }
                            }
                        ))
                    }
                }
                
                Section(header: Text("Cuisine Preferences")) {
                    TextField("e.g., Italian, Mexican, Asian", text: Binding(
                        get: { preferences.cuisinePreferences.joined(separator: ", ") },
                        set: { preferences.cuisinePreferences = $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }
                    ))
                }
                
                Section(header: Text("Nutrition Goals")) {
                    HStack {
                        Text("Daily Calorie Goal")
                        Spacer()
                        TextField("Optional", value: $preferences.calorieGoal, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    
                    Stepper("Servings per meal: \(preferences.servings)", value: $preferences.servings, in: 1...10)
                }
                
                Section(header: Text("Cooking")) {
                    Picker("Skill Level", selection: $preferences.cookingSkillLevel) {
                        ForEach(CookingSkillLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                }
                
                Section(header: Text("Ingredients")) {
                    TextField("Avoid (comma-separated)", text: Binding(
                        get: { preferences.avoidIngredients.joined(separator: ", ") },
                        set: { preferences.avoidIngredients = $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }
                    ))
                    
                    TextField("Favorites (comma-separated)", text: Binding(
                        get: { preferences.favoriteIngredients.joined(separator: ", ") },
                        set: { preferences.favoriteIngredients = $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }
                    ))
                }
            }
            .navigationTitle("Preferences")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        mealPlanStore.preferences = preferences
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    MealPreferencesView()
        .environmentObject(MealPlanStore())
}

