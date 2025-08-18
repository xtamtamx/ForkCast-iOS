import Foundation

struct Meal: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let cuisine: String
    let cookTime: Int
    let difficulty: String
    let servings: Int
    let mainIngredients: [String]
    let fullIngredients: [Ingredient]
    let instructions: [String]
    let nutritionInfo: NutritionInfo?
    let imageUrl: String?
    let tags: [String]
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case cuisine
        case cookTime = "cook_time"
        case difficulty
        case servings
        case mainIngredients = "main_ingredients"
        case fullIngredients = "full_ingredients"
        case instructions
        case nutritionInfo = "nutrition_info"
        case imageUrl = "image_url"
        case tags
        case createdAt = "created_at"
    }
}

struct Ingredient: Codable {
    let name: String
    let amount: String
    let unit: String?
}

struct NutritionInfo: Codable {
    let calories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    let fiber: Double?
}

struct MealPlan: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let weekOf: Date
    let meals: [PlannedMeal]
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case weekOf = "week_of"
        case meals
        case createdAt = "created_at"
    }
}

struct PlannedMeal: Codable {
    let mealId: UUID
    let date: Date
    let mealType: MealType
    
    enum CodingKeys: String, CodingKey {
        case mealId = "meal_id"
        case date
        case mealType = "meal_type"
    }
}

enum MealType: String, Codable, CaseIterable {
    case breakfast
    case lunch
    case dinner
    case snack
}

struct MealVote: Codable {
    let id: UUID
    let userId: UUID
    let mealId: UUID
    let vote: Vote
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case mealId = "meal_id"
        case vote
        case createdAt = "created_at"
    }
}

enum Vote: String, Codable {
    case like
    case dislike
    case neutral
}