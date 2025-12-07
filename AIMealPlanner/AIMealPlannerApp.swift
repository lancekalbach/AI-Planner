import SwiftUI

@main
struct AIMealPlannerApp: App {
    @StateObject private var mealPlanStore = MealPlanStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(mealPlanStore)
        }
    }
}

