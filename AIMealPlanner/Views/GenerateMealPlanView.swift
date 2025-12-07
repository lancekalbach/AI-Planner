import SwiftUI

struct GenerateMealPlanView: View {
    @EnvironmentObject var mealPlanStore: MealPlanStore
    @Environment(\.dismiss) var dismiss
    
    @State private var numberOfDays = 7
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Plan Duration")) {
                    Stepper("\(numberOfDays) days", value: $numberOfDays, in: 1...14)
                }
                
                Section(header: Text("Preferences")) {
                    NavigationLink("Edit Preferences") {
                        MealPreferencesView()
                    }
                }
                
                Section {
                    Button(action: generateMealPlan) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                            } else {
                                Text("Generate Meal Plan")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(isLoading)
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Generate Meal Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func generateMealPlan() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let preferences = mealPlanStore.preferences
                let mealPlan = try await mealPlanStore.generateMealPlan(days: numberOfDays, preferences: preferences)
                
                await MainActor.run {
                    mealPlanStore.currentMealPlan = mealPlan
                    isLoading = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to generate meal plan: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    GenerateMealPlanView()
        .environmentObject(MealPlanStore())
}

