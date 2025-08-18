import SwiftUI

struct MealDetailView: View {
    let meal: Meal
    @Environment(\.dismiss) var dismiss
    @State private var selectedTab = 0
    @State private var servingSize = 4
    @State private var showAddToCalendar = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero image
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(
                            colors: [.orange.opacity(0.6), .orange],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 250)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(meal.cuisine)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(.white.opacity(0.9))
                                .clipShape(Capsule())
                            
                            Text(meal.name)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            HStack(spacing: 16) {
                                Label("\(meal.cookTime) min", systemImage: "clock")
                                Label(meal.difficulty.capitalized, systemImage: "chart.bar")
                                Label("Serves \(meal.servings)", systemImage: "person.2")
                            }
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                        }
                        .padding()
                    }
                    
                    // Content
                    VStack(alignment: .leading, spacing: 24) {
                        // Description
                        Text(meal.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        // Serving adjuster
                        HStack {
                            Text("Servings")
                                .font(.headline)
                            
                            Spacer()
                            
                            HStack(spacing: 16) {
                                Button(action: { if servingSize > 1 { servingSize -= 1 } }) {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.orange)
                                }
                                .disabled(servingSize <= 1)
                                
                                Text("\(servingSize)")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .frame(minWidth: 30)
                                
                                Button(action: { servingSize += 1 }) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        // Tab selection
                        Picker("Content", selection: $selectedTab) {
                            Text("Ingredients").tag(0)
                            Text("Instructions").tag(1)
                            Text("Nutrition").tag(2)
                        }
                        .pickerStyle(.segmented)
                        
                        // Tab content
                        switch selectedTab {
                        case 0:
                            IngredientsView(
                                ingredients: meal.fullIngredients,
                                servingMultiplier: Double(servingSize) / Double(meal.servings)
                            )
                        case 1:
                            InstructionsView(instructions: meal.instructions)
                        case 2:
                            NutritionView(nutrition: meal.nutritionInfo)
                        default:
                            EmptyView()
                        }
                        
                        // Action buttons
                        VStack(spacing: 12) {
                            Button(action: { showAddToCalendar = true }) {
                                HStack {
                                    Image(systemName: "calendar.badge.plus")
                                    Text("Add to Meal Plan")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            
                            Button(action: addToShoppingList) {
                                HStack {
                                    Image(systemName: "cart.badge.plus")
                                    Text("Add Ingredients to Shopping List")
                                }
                                .font(.headline)
                                .foregroundColor(.orange)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding()
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: shareMeal) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(isPresented: $showAddToCalendar) {
                AddToCalendarView(meal: meal)
            }
        }
    }
    
    private func addToShoppingList() {
        // Add ingredients to shopping list
    }
    
    private func shareMeal() {
        // Share meal details
    }
}

struct IngredientsView: View {
    let ingredients: [Ingredient]
    let servingMultiplier: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(ingredients, id: \.name) { ingredient in
                HStack {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 6))
                        .foregroundColor(.orange)
                    
                    Text(ingredient.name)
                        .font(.body)
                    
                    Spacer()
                    
                    if let amount = Double(ingredient.amount) {
                        Text("\(Int(amount * servingMultiplier)) \(ingredient.unit ?? "")")
                            .font(.body)
                            .foregroundColor(.secondary)
                    } else {
                        Text("\(ingredient.amount) \(ingredient.unit ?? "")")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
}

struct InstructionsView: View {
    let instructions: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(Array(instructions.enumerated()), id: \.offset) { index, instruction in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.orange)
                        .clipShape(Circle())
                    
                    Text(instruction)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer(minLength: 0)
                }
            }
        }
    }
}

struct NutritionView: View {
    let nutrition: NutritionInfo?
    
    var body: some View {
        if let nutrition = nutrition {
            VStack(spacing: 16) {
                NutritionRow(label: "Calories", value: "\(nutrition.calories)")
                NutritionRow(label: "Protein", value: "\(Int(nutrition.protein))g")
                NutritionRow(label: "Carbohydrates", value: "\(Int(nutrition.carbs))g")
                NutritionRow(label: "Fat", value: "\(Int(nutrition.fat))g")
                if let fiber = nutrition.fiber {
                    NutritionRow(label: "Fiber", value: "\(Int(fiber))g")
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            Text("Nutrition information not available")
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}

struct NutritionRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.body)
            Spacer()
            Text(value)
                .font(.body)
                .fontWeight(.semibold)
        }
    }
}

struct AddToCalendarView: View {
    let meal: Meal
    @Environment(\.dismiss) var dismiss
    @State private var selectedDate = Date()
    @State private var selectedMealType = MealType.dinner
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                    
                    Picker("Meal Type", selection: $selectedMealType) {
                        ForEach(MealType.allCases, id: \.self) { type in
                            Text(type.rawValue.capitalized).tag(type)
                        }
                    }
                }
                
                Section {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(meal.name)
                                .font(.headline)
                            Text("\(meal.cookTime) min • \(meal.cuisine)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                }
            }
            .navigationTitle("Add to Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        // Save to calendar
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    MealDetailView(meal: Meal(
        id: UUID(),
        name: "Grilled Chicken Tacos",
        description: "Juicy grilled chicken with fresh salsa and creamy avocado",
        cuisine: "Mexican",
        cookTime: 30,
        difficulty: "easy",
        servings: 4,
        mainIngredients: ["Chicken", "Tortillas", "Avocado"],
        fullIngredients: [
            Ingredient(name: "Chicken breasts", amount: "4", unit: "pieces"),
            Ingredient(name: "Corn tortillas", amount: "12", unit: nil)
        ],
        instructions: [
            "Season the chicken with spices",
            "Grill chicken until cooked through",
            "Warm tortillas",
            "Assemble tacos"
        ],
        nutritionInfo: NutritionInfo(
            calories: 450,
            protein: 35,
            carbs: 40,
            fat: 18,
            fiber: 8
        ),
        imageUrl: nil,
        tags: ["quick", "healthy"],
        createdAt: Date()
    ))
}