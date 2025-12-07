import SwiftUI
import MapKit
import CoreLocation

struct StoreNavigationView: View {
    @EnvironmentObject var mealPlanStore: MealPlanStore
    @StateObject private var navigationService = GroceryNavigationService()
    @State private var showingStoreSetup = false
    
    var groceryList: GroceryList? {
        mealPlanStore.currentMealPlan?.groceryList
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                if let list = groceryList, !list.items.isEmpty {
                    if navigationService.isNavigating {
                        navigationView(list)
                    } else {
                        startNavigationView(list)
                    }
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Store Navigation")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingStoreSetup = true }) {
                        Image(systemName: "map")
                    }
                }
            }
            .sheet(isPresented: $showingStoreSetup) {
                StoreLayoutSetupView()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "map")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No Navigation Available")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Generate a meal plan to start navigating")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
        .padding()
    }
    
    private func startNavigationView(_ list: GroceryList) -> some View {
        VStack(spacing: 30) {
            Image(systemName: "location.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.blue)
            
            Text("Ready to Navigate?")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Get optimized directions through the store")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                navigationService.startNavigation(for: list)
            }) {
                Label("Start Navigation", systemImage: "arrow.right.circle.fill")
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
    
    private func navigationView(_ list: GroceryList) -> some View {
        VStack(spacing: 0) {
            // Progress indicator
            VStack(spacing: 12) {
                ProgressView(value: navigationService.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                
                if let currentCategory = navigationService.currentCategory {
                    Text("Current: \(currentCategory.icon) \(currentCategory.rawValue)")
                        .font(.headline)
                    
                    if let distance = navigationService.calculateDistance(
                        to: currentCategory,
                        in: list.storeLayout
                    ) {
                        Text("Distance: \(Int(distance))m")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            
            // Category list
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(Array(navigationService.currentRoute.enumerated()), id: \.offset) { index, category in
                        CategoryNavigationCard(
                            category: category,
                            isCurrent: index == navigationService.currentCategoryIndex,
                            isCompleted: index < navigationService.currentCategoryIndex,
                            items: list.items.filter { $0.category == category }
                        )
                    }
                }
                .padding()
            }
            
            // Navigation controls
            HStack(spacing: 20) {
                Button(action: {
                    navigationService.previousCategory()
                }) {
                    Label("Previous", systemImage: "chevron.left")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                }
                .disabled(navigationService.currentCategoryIndex == 0)
                
                Button(action: {
                    navigationService.nextCategory()
                }) {
                    Label("Next", systemImage: "chevron.right")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(navigationService.currentCategoryIndex >= navigationService.currentRoute.count - 1)
            }
            .padding()
            .background(Color(.systemBackground))
        }
    }
}

struct CategoryNavigationCard: View {
    let category: GroceryCategory
    let isCurrent: Bool
    let isCompleted: Bool
    let items: [Ingredient]
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(category.icon)
                        .font(.title2)
                    
                    Text(category.rawValue)
                        .font(.headline)
                        .foregroundColor(isCurrent ? .blue : .primary)
                    
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }
                
                Text("\(items.count) items")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isCurrent {
                Image(systemName: "location.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
            }
        }
        .padding()
        .background(isCurrent ? Color.blue.opacity(0.1) : Color(.systemGray6))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isCurrent ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
}

struct StoreLayoutSetupView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Store Layout")) {
                    Text("Configure your store layout to enable precise navigation")
                        .foregroundColor(.secondary)
                }
                
                Section(header: Text("Instructions")) {
                    Text("1. Select your grocery store")
                    Text("2. Configure aisle locations for each category")
                    Text("3. Enable location services for precise navigation")
                }
                .font(.caption)
            }
            .navigationTitle("Store Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    StoreNavigationView()
        .environmentObject(MealPlanStore())
}

