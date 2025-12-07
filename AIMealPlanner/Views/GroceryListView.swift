import SwiftUI

struct GroceryListView: View {
    @EnvironmentObject var mealPlanStore: MealPlanStore
    @State private var checkedItems: Set<UUID> = []
    
    var groceryList: GroceryList? {
        mealPlanStore.currentMealPlan?.groceryList
    }
    
    var body: some View {
        NavigationView {
            Group {
                if let list = groceryList, !list.items.isEmpty {
                    groceryListView(list)
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Grocery List")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if let list = groceryList {
                        ShareLink(item: generateShoppingListText(from: list)) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "cart")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No Grocery List")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Generate a meal plan to create your grocery list")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
        .padding()
    }
    
    private func groceryListView(_ list: GroceryList) -> some View {
        List {
            ForEach(list.itemsByCategory.keys.sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { category in
                Section(header: categoryHeader(category)) {
                    ForEach(list.itemsByCategory[category] ?? []) { ingredient in
                        GroceryItemRow(
                            ingredient: ingredient,
                            isChecked: checkedItems.contains(ingredient.id)
                        ) {
                            toggleItem(ingredient.id)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
    
    private func categoryHeader(_ category: GroceryCategory) -> some View {
        HStack {
            Text(category.icon)
            Text(category.rawValue)
                .fontWeight(.semibold)
        }
    }
    
    private func toggleItem(_ id: UUID) {
        if checkedItems.contains(id) {
            checkedItems.remove(id)
        } else {
            checkedItems.insert(id)
        }
    }
    
    private func generateShoppingListText(from list: GroceryList) -> String {
        var text = "Grocery List\n\n"
        
        for (category, items) in list.itemsByCategory.sorted(by: { $0.key.rawValue < $1.key.rawValue }) {
            text += "\(category.icon) \(category.rawValue)\n"
            for item in items {
                text += "  • \(item.displayName)\n"
            }
            text += "\n"
        }
        
        return text
    }
}

struct GroceryItemRow: View {
    let ingredient: Ingredient
    let isChecked: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isChecked ? .green : .gray)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(ingredient.name)
                        .foregroundColor(.primary)
                        .strikethrough(isChecked)
                    
                    Text(ingredient.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    GroceryListView()
        .environmentObject(MealPlanStore())
}

