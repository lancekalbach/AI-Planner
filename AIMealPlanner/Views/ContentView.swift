import SwiftUI

struct ContentView: View {
    @StateObject private var mealPlanStore = MealPlanStore()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MealPlannerView()
                .tabItem {
                    Label("Meal Plan", systemImage: "calendar")
                }
                .tag(0)
            
            GroceryListView()
                .tabItem {
                    Label("Grocery List", systemImage: "cart")
                }
                .tag(1)
            
            StoreNavigationView()
                .tabItem {
                    Label("Navigate", systemImage: "map")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(3)
        }
        .environmentObject(mealPlanStore)
    }
}

#Preview {
    ContentView()
}

