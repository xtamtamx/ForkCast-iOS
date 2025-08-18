import Foundation
import Supabase

@MainActor
class MealManager: ObservableObject {
    @Published var suggestedMeals: [Meal] = []
    @Published var plannedMeals: [PlannedMeal] = []
    @Published var likedMeals: [Meal] = []
    @Published var currentMealPlan: MealPlan?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let client = SupabaseClient(
        supabaseURL: URL(string: Configuration.supabaseURL)!,
        supabaseKey: Configuration.supabaseAnonKey
    )
    
    private let groqAPIKey = Configuration.groqAPIKey
    
    init() {
        Task {
            await loadNewMeals()
        }
    }
    
    func loadNewMeals() {
        Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                // Generate AI suggestions using Groq
                let suggestions = try await generateMealSuggestions()
                self.suggestedMeals = suggestions
            } catch {
                self.errorMessage = error.localizedDescription
            }
        }
    }
    
    func voteMeal(_ meal: Meal, vote: Vote) async {
        do {
            let session = try await client.auth.session
            guard let userId = session.user?.id else { return }
            
            let mealVote = MealVote(
                id: UUID(),
                userId: userId,
                mealId: meal.id,
                vote: vote,
                createdAt: Date()
            )
            
            try await client.database
                .from("meal_votes")
                .insert(mealVote)
                .execute()
            
            if vote == .like {
                likedMeals.append(meal)
            }
        } catch {
            print("Error saving vote: \(error)")
        }
    }
    
    func saveMealToPlan(_ meal: Meal, date: Date, mealType: MealType) async {
        do {
            let session = try await client.auth.session
            guard let userId = session.user?.id else { return }
            
            let plannedMeal = PlannedMeal(
                mealId: meal.id,
                date: date,
                mealType: mealType
            )
            
            plannedMeals.append(plannedMeal)
            
            // Save to database
            try await client.database
                .from("meal_plans")
                .insert([
                    "user_id": userId.uuidString,
                    "meal_id": meal.id.uuidString,
                    "date": ISO8601DateFormatter().string(from: date),
                    "meal_type": mealType.rawValue
                ])
                .execute()
        } catch {
            print("Error saving meal to plan: \(error)")
        }
    }
    
    func generateShoppingList() -> [String] {
        var ingredients: [String] = []
        
        for plannedMeal in plannedMeals {
            if let meal = suggestedMeals.first(where: { $0.id == plannedMeal.mealId }) {
                ingredients.append(contentsOf: meal.mainIngredients)
            }
        }
        
        return Array(Set(ingredients)).sorted()
    }
    
    private func generateMealSuggestions() async throws -> [Meal] {
        // For now, return mock data
        // TODO: Implement Groq API integration
        return mockMeals()
    }
    
    private func mockMeals() -> [Meal] {
        [
            Meal(
                id: UUID(),
                name: "Grilled Chicken Tacos",
                description: "Juicy grilled chicken with fresh salsa and creamy avocado",
                cuisine: "Mexican",
                cookTime: 30,
                difficulty: "easy",
                servings: 4,
                mainIngredients: ["Chicken", "Tortillas", "Avocado", "Salsa"],
                fullIngredients: [
                    Ingredient(name: "Chicken breasts", amount: "4", unit: "pieces"),
                    Ingredient(name: "Corn tortillas", amount: "12", unit: "pieces"),
                    Ingredient(name: "Avocado", amount: "2", unit: "pieces"),
                    Ingredient(name: "Salsa", amount: "1", unit: "cup")
                ],
                instructions: [
                    "Season and grill the chicken",
                    "Warm the tortillas",
                    "Slice the avocado",
                    "Assemble tacos with all ingredients"
                ],
                nutritionInfo: NutritionInfo(
                    calories: 450,
                    protein: 35,
                    carbs: 40,
                    fat: 18,
                    fiber: 8
                ),
                imageUrl: nil,
                tags: ["quick", "healthy", "family-friendly"],
                createdAt: Date()
            ),
            Meal(
                id: UUID(),
                name: "Vegetarian Pad Thai",
                description: "Classic Thai noodles with tofu and vegetables",
                cuisine: "Thai",
                cookTime: 25,
                difficulty: "medium",
                servings: 3,
                mainIngredients: ["Rice noodles", "Tofu", "Bean sprouts", "Peanuts"],
                fullIngredients: [
                    Ingredient(name: "Rice noodles", amount: "200", unit: "g"),
                    Ingredient(name: "Firm tofu", amount: "300", unit: "g"),
                    Ingredient(name: "Bean sprouts", amount: "2", unit: "cups"),
                    Ingredient(name: "Peanuts", amount: "1/4", unit: "cup")
                ],
                instructions: [
                    "Soak rice noodles in warm water",
                    "Press and cube tofu",
                    "Stir-fry tofu until golden",
                    "Add noodles and sauce",
                    "Garnish with bean sprouts and peanuts"
                ],
                nutritionInfo: NutritionInfo(
                    calories: 380,
                    protein: 18,
                    carbs: 55,
                    fat: 12,
                    fiber: 6
                ),
                imageUrl: nil,
                tags: ["vegetarian", "asian", "noodles"],
                createdAt: Date()
            ),
            Meal(
                id: UUID(),
                name: "Mediterranean Bowl",
                description: "Fresh and healthy grain bowl with falafel and tahini",
                cuisine: "Mediterranean",
                cookTime: 35,
                difficulty: "easy",
                servings: 2,
                mainIngredients: ["Quinoa", "Falafel", "Cucumber", "Tahini"],
                fullIngredients: [
                    Ingredient(name: "Quinoa", amount: "1", unit: "cup"),
                    Ingredient(name: "Falafel mix", amount: "200", unit: "g"),
                    Ingredient(name: "Cucumber", amount: "1", unit: "piece"),
                    Ingredient(name: "Tahini sauce", amount: "1/4", unit: "cup")
                ],
                instructions: [
                    "Cook quinoa according to package",
                    "Prepare and bake falafel",
                    "Chop fresh vegetables",
                    "Assemble bowl with tahini drizzle"
                ],
                nutritionInfo: NutritionInfo(
                    calories: 520,
                    protein: 22,
                    carbs: 65,
                    fat: 20,
                    fiber: 12
                ),
                imageUrl: nil,
                tags: ["healthy", "vegetarian", "bowl"],
                createdAt: Date()
            )
        ]
    }
}