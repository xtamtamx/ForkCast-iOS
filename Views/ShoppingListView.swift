import SwiftUI

struct ShoppingListView: View {
    @EnvironmentObject var mealManager: MealManager
    @State private var shoppingItems: [ShoppingItem] = []
    @State private var showAddItem = false
    @State private var newItemName = ""
    @State private var selectedCategory = ShoppingCategory.produce
    
    var body: some View {
        NavigationStack {
            List {
                if shoppingItems.isEmpty {
                    EmptyShoppingListView()
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(ShoppingCategory.allCases, id: \.self) { category in
                        let items = shoppingItems.filter { $0.category == category && !$0.isChecked }
                        if !items.isEmpty {
                            Section(category.rawValue.capitalized) {
                                ForEach(items) { item in
                                    ShoppingItemRow(item: item) {
                                        toggleItem(item)
                                    }
                                }
                                .onDelete { indexSet in
                                    deleteItems(in: category, at: indexSet)
                                }
                            }
                        }
                    }
                    
                    // Completed items section
                    let completedItems = shoppingItems.filter { $0.isChecked }
                    if !completedItems.isEmpty {
                        Section("Completed") {
                            ForEach(completedItems) { item in
                                ShoppingItemRow(item: item) {
                                    toggleItem(item)
                                }
                            }
                            .onDelete { indexSet in
                                deleteCompletedItems(at: indexSet)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Shopping List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                        .disabled(shoppingItems.isEmpty)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddItem = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddItem) {
                AddItemSheet(
                    itemName: $newItemName,
                    selectedCategory: $selectedCategory,
                    onAdd: addNewItem
                )
            }
            .onAppear {
                generateShoppingList()
            }
        }
    }
    
    private func generateShoppingList() {
        // Generate from meal plan
        let ingredients = mealManager.generateShoppingList()
        
        shoppingItems = ingredients.map { ingredient in
            ShoppingItem(
                id: UUID(),
                name: ingredient,
                category: categorizeIngredient(ingredient),
                quantity: nil,
                isChecked: false
            )
        }
    }
    
    private func categorizeIngredient(_ ingredient: String) -> ShoppingCategory {
        let ingredient = ingredient.lowercased()
        
        if ["chicken", "beef", "pork", "fish", "salmon", "shrimp", "tofu"].contains(where: ingredient.contains) {
            return .protein
        } else if ["milk", "cheese", "yogurt", "butter", "cream"].contains(where: ingredient.contains) {
            return .dairy
        } else if ["bread", "pasta", "rice", "cereal", "flour"].contains(where: ingredient.contains) {
            return .grains
        } else if ["apple", "banana", "lettuce", "tomato", "onion", "carrot"].contains(where: ingredient.contains) {
            return .produce
        } else {
            return .other
        }
    }
    
    private func toggleItem(_ item: ShoppingItem) {
        if let index = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            withAnimation {
                shoppingItems[index].isChecked.toggle()
            }
        }
    }
    
    private func addNewItem() {
        guard !newItemName.isEmpty else { return }
        
        let newItem = ShoppingItem(
            id: UUID(),
            name: newItemName,
            category: selectedCategory,
            quantity: nil,
            isChecked: false
        )
        
        withAnimation {
            shoppingItems.append(newItem)
        }
        
        newItemName = ""
        showAddItem = false
    }
    
    private func deleteItems(in category: ShoppingCategory, at offsets: IndexSet) {
        let itemsToDelete = shoppingItems
            .filter { $0.category == category && !$0.isChecked }
            .enumerated()
            .filter { offsets.contains($0.offset) }
            .map { $0.element }
        
        shoppingItems.removeAll { item in
            itemsToDelete.contains { $0.id == item.id }
        }
    }
    
    private func deleteCompletedItems(at offsets: IndexSet) {
        let completedItems = shoppingItems.filter { $0.isChecked }
        let itemsToDelete = offsets.map { completedItems[$0] }
        
        shoppingItems.removeAll { item in
            itemsToDelete.contains { $0.id == item.id }
        }
    }
}

struct ShoppingItem: Identifiable {
    let id: UUID
    var name: String
    var category: ShoppingCategory
    var quantity: String?
    var isChecked: Bool
}

enum ShoppingCategory: String, CaseIterable {
    case produce = "Produce"
    case protein = "Protein"
    case dairy = "Dairy"
    case grains = "Grains"
    case frozen = "Frozen"
    case pantry = "Pantry"
    case other = "Other"
}

struct ShoppingItemRow: View {
    let item: ShoppingItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.isChecked ? .green : .gray)
                    .font(.title3)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .strikethrough(item.isChecked)
                    .foregroundColor(item.isChecked ? .secondary : .primary)
                
                if let quantity = item.quantity {
                    Text(quantity)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct EmptyShoppingListView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cart")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Your shopping list is empty")
                .font(.headline)
            
            Text("Add items manually or generate from your meal plan")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }
}

struct AddItemSheet: View {
    @Binding var itemName: String
    @Binding var selectedCategory: ShoppingCategory
    let onAdd: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Item name", text: $itemName)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(ShoppingCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        onAdd()
                    }
                    .disabled(itemName.isEmpty)
                }
            }
        }
    }
}

#Preview {
    ShoppingListView()
        .environmentObject(MealManager())
}