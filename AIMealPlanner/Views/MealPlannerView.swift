import SwiftUI

struct MealPlannerView: View {
    @EnvironmentObject var mealPlanStore: MealPlanStore
    @State private var showingPreferences = false
    @State private var showingGeneratePlan = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            ZStack {
                if mealPlanStore.currentMealPlan == nil {
                    emptyStateView
                } else {
                    mealPlanView
                }
            }
            .navigationTitle("Meal Planner")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingPreferences = true }) {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
            }
            .sheet(isPresented: $showingPreferences) {
                MealPreferencesView()
            }
            .sheet(isPresented: $showingGeneratePlan) {
                GenerateMealPlanView()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No Meal Plan Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Generate a personalized meal plan based on your preferences")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            Button(action: { showingGeneratePlan = true }) {
                Label("Generate Meal Plan", systemImage: "sparkles")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: 250)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
    
    private var mealPlanView: some View {
        ScrollView {
            if let mealPlan = mealPlanStore.currentMealPlan {
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(groupedMeals(mealPlan.meals)) { dayGroup in
                        DayMealSection(day: dayGroup.date, meals: dayGroup.meals)
                    }
                }
                .padding()
            }
        }
    }
    
    private func groupedMeals(_ meals: [MealPlanItem]) -> [DayMealGroup] {
        let grouped = Dictionary(grouping: meals) { item in
            Calendar.current.startOfDay(for: item.date)
        }
        
        return grouped.map { date, items in
            DayMealGroup(date: date, meals: items)
        }.sorted { $0.date < $1.date }
    }
}

struct DayMealGroup: Identifiable {
    let id = UUID()
    let date: Date
    let meals: [MealPlanItem]
}

struct DayMealSection: View {
    let day: Date
    let meals: [MealPlanItem]
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(dateFormatter.string(from: day))
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            ForEach(meals) { item in
                MealCard(meal: item.meal, mealType: item.mealType)
            }
        }
    }
}

struct MealCard: View {
    let meal: Meal
    let mealType: MealType
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(mealType.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.blue)
                    .cornerRadius(8)
                
                Spacer()
                
                if let nutrition = meal.nutritionInfo {
                    Text("\(nutrition.calories) cal")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(meal.name)
                .font(.headline)
            
            Text(meal.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Label("\(meal.prepTime) min prep", systemImage: "clock")
                Text("•")
                Label("\(meal.cookTime) min cook", systemImage: "flame")
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    MealPlannerView()
        .environmentObject(MealPlanStore())
}

