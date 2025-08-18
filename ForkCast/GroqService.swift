import Foundation

// MARK: - Groq Service for AI Meal Suggestions
class GroqService {
  static let shared = GroqService()

  private var apiKey: String {
    Configuration.groqAPIKey
  }
  private let baseURL = "https://api.groq.com/openai/v1/chat/completions"
  private let model = "mixtral-8x7b-32768"  // Fast and good for structured responses
  private let maxRetries = 3
  private let retryDelay: UInt64 = 1_000_000_000  // 1 second in nanoseconds

  private init() {}

  struct MealSuggestionRequest {
    let restrictions: Set<String>
    let preferences: [String]
    let avoidIngredients: [String]
    let bannedIngredients: [String]
    let moodTags: [String]
    let numberOfMeals: Int
    let excludedMeals: [String]
    let groupSize: Int
    let hasChildren: Bool
  }

  struct AIGeneratedMeal: Codable {
    let name: String
    let emoji: String
    let tags: [String]
    let matchScore: Double
    let description: String?
    let estimatedTime: Int?  // in minutes
    let difficulty: String?  // easy, medium, hard
  }

  func generateMealSuggestions(request: MealSuggestionRequest) async throws -> [Meal] {
    // Validate API key
    guard !apiKey.isEmpty else {
      print("⚠️ Groq API key not configured, using fallback suggestions")
      return generateFallbackMeals(request: request)
    }

    // Try with retry logic
    return try await withRetry { [self] in
      let systemPrompt = """
        You are a meal planning assistant helping a family plan their meals. Generate creative, delicious meal suggestions that respect dietary restrictions and preferences.

        IMPORTANT RULES:
        1. If someone is vegan/vegetarian, NEVER suggest meat - use plant-based alternatives
        2. Respect all allergies and banned ingredients as absolute restrictions
        3. Consider preferences but these can be occasionally ignored for variety
        4. If there are children, suggest some kid-friendly options
        5. Return meals in JSON format
        """

      let userPrompt = buildUserPrompt(from: request)

      let requestBody: [String: Any] = [
        "model": model,
        "messages": [
          ["role": "system", "content": systemPrompt],
          ["role": "user", "content": userPrompt],
        ],
        "temperature": 0.7,
        "max_tokens": 2000,
        "response_format": ["type": "json_object"],
      ]

      guard let url = URL(string: self.baseURL) else {
        throw GroqError.invalidURL
      }

      var urlRequest = URLRequest(url: url)
      urlRequest.httpMethod = "POST"
      urlRequest.setValue("Bearer \(self.apiKey)", forHTTPHeaderField: "Authorization")
      urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
      urlRequest.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
      urlRequest.timeoutInterval = 30

      let (data, response) = try await URLSession.shared.data(for: urlRequest)

      guard let httpResponse = response as? HTTPURLResponse else {
        throw GroqError.invalidResponse
      }

      guard httpResponse.statusCode == 200 else {
        if let errorData = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let error = errorData["error"] as? [String: Any],
          let message = error["message"] as? String
        {
          throw GroqError.apiError(message)
        }
        throw GroqError.httpError(httpResponse.statusCode)
      }

      // Parse the response
      guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
        let choices = json["choices"] as? [[String: Any]],
        let firstChoice = choices.first,
        let message = firstChoice["message"] as? [String: Any],
        let content = message["content"] as? String,
        let contentData = content.data(using: .utf8),
        let mealsJson = try JSONSerialization.jsonObject(with: contentData) as? [String: Any],
        let mealsArray = mealsJson["meals"] as? [[String: Any]]
      else {
        throw GroqError.parsingError
      }

      // Convert to Meal objects
      var meals: [Meal] = []
      for mealData in mealsArray {
        if let name = mealData["name"] as? String,
          let emoji = mealData["emoji"] as? String,
          let tags = mealData["tags"] as? [String],
          let matchScore = mealData["matchScore"] as? Double
        {

          let meal = Meal(
            name: name,
            emoji: emoji,
            tags: tags,
            matchScore: matchScore
          )
          meals.append(meal)
        }
      }

      return meals
    }  // End of withRetry closure
  }

  private func buildUserPrompt(from request: MealSuggestionRequest) -> String {
    var prompt =
      "Generate \(request.numberOfMeals) meal suggestions for a group of \(request.groupSize) people"

    if request.hasChildren {
      prompt += " including young children"
    }

    prompt += ".\n\n"

    // Add restrictions
    if !request.restrictions.isEmpty {
      prompt += "DIETARY RESTRICTIONS (MUST follow):\n"
      for restriction in request.restrictions {
        prompt += "- \(restriction)\n"
      }
      prompt += "\n"
    }

    // Add banned ingredients
    if !request.bannedIngredients.isEmpty {
      prompt += "BANNED INGREDIENTS (NEVER use):\n"
      for ingredient in request.bannedIngredients {
        prompt += "- \(ingredient)\n"
      }
      prompt += "\n"
    }

    // Add avoided ingredients
    if !request.avoidIngredients.isEmpty {
      prompt += "INGREDIENTS TO AVOID (prefer not to use):\n"
      for ingredient in request.avoidIngredients {
        prompt += "- \(ingredient)\n"
      }
      prompt += "\n"
    }

    // Add mood/preference tags
    if !request.moodTags.isEmpty {
      prompt += "PREFERENCES (prioritize these):\n"
      for tag in request.moodTags {
        // Clean emoji from tag
        let cleanTag = tag.replacingOccurrences(
          of: #"^[^\s]+ "#, with: "", options: .regularExpression)
        prompt += "- \(cleanTag)\n"
      }
      prompt += "\n"
    }

    // Add excluded meals
    if !request.excludedMeals.isEmpty {
      prompt += "ALREADY SUGGESTED (don't repeat):\n"
      for meal in request.excludedMeals.prefix(10) {  // Limit to avoid token overflow
        prompt += "- \(meal)\n"
      }
      prompt += "\n"
    }

    prompt += """
      Return a JSON object with a "meals" array. Each meal should have:
      - name: string (if vegan/vegetarian, specify plant-based alternatives like "Plant-Based Beef Tacos")
      - emoji: string (single emoji that represents the meal)
      - tags: array of strings (cuisine type, dietary info, etc.)
      - matchScore: number between 0 and 1 (how well it matches preferences)

      Example format:
      {
        "meals": [
          {
            "name": "Plant-Based Beef Tacos",
            "emoji": "🌮",
            "tags": ["Mexican", "Quick", "Vegan"],
            "matchScore": 0.9
          }
        ]
      }

      Be creative and suggest diverse meals that the whole group will enjoy!
      """

    return prompt
  }

  // MARK: - Retry Logic
  private func withRetry<T>(
    maxAttempts: Int = 3,
    operation: () async throws -> T
  ) async throws -> T {
    var lastError: Error?

    for attempt in 0..<maxAttempts {
      do {
        return try await operation()
      } catch {
        lastError = error

        // Don't retry on client errors (4xx)
        if let groqError = error as? GroqError,
          case .httpError(let code) = groqError,
          code >= 400 && code < 500
        {
          throw error
        }

        // Wait before retrying (exponential backoff)
        if attempt < maxAttempts - 1 {
          let delay = UInt64(pow(2.0, Double(attempt))) * retryDelay
          try? await Task.sleep(nanoseconds: delay)
        }
      }
    }

    throw lastError ?? GroqError.apiError("Maximum retries exceeded")
  }

  // MARK: - Fallback Meals
  private func generateFallbackMeals(request: MealSuggestionRequest) -> [Meal] {
    let isVegan = request.restrictions.contains("Vegan")
    let isVegetarian = request.restrictions.contains("Vegetarian")
    let isGlutenFree = request.restrictions.contains("Gluten-Free")

    var meals: [Meal] = []

    // Generate meals based on restrictions
    if isVegan {
      meals = [
        Meal(name: "Buddha Bowl", emoji: "🥗", tags: ["Healthy", "Vegan"], matchScore: 0.9),
        Meal(name: "Vegan Pad Thai", emoji: "🍜", tags: ["Asian", "Vegan"], matchScore: 0.85),
        Meal(name: "Chickpea Curry", emoji: "🍛", tags: ["Indian", "Vegan"], matchScore: 0.88),
        Meal(name: "Quinoa Salad", emoji: "🥗", tags: ["Healthy", "Vegan"], matchScore: 0.87),
        Meal(name: "Vegan Burrito Bowl", emoji: "🌯", tags: ["Mexican", "Vegan"], matchScore: 0.86),
      ]
    } else if isVegetarian {
      meals = [
        Meal(
          name: "Margherita Pizza", emoji: "🍕", tags: ["Italian", "Vegetarian"], matchScore: 0.9),
        Meal(
          name: "Vegetable Stir-Fry", emoji: "🥘", tags: ["Asian", "Vegetarian"], matchScore: 0.85),
        Meal(name: "Caprese Salad", emoji: "🥗", tags: ["Italian", "Vegetarian"], matchScore: 0.88),
        Meal(
          name: "Mushroom Risotto", emoji: "🍄", tags: ["Italian", "Vegetarian"], matchScore: 0.87),
        Meal(
          name: "Vegetable Lasagna", emoji: "🍝", tags: ["Italian", "Vegetarian"], matchScore: 0.86),
      ]
    } else if isGlutenFree {
      meals = [
        Meal(
          name: "Grilled Chicken Salad", emoji: "🥗", tags: ["Healthy", "Gluten-Free"],
          matchScore: 0.9),
        Meal(name: "Rice Bowl", emoji: "🍚", tags: ["Asian", "Gluten-Free"], matchScore: 0.85),
        Meal(
          name: "Salmon with Vegetables", emoji: "🐟", tags: ["Healthy", "Gluten-Free"],
          matchScore: 0.88),
        Meal(name: "Beef Stir-Fry", emoji: "🥘", tags: ["Asian", "Gluten-Free"], matchScore: 0.87),
        Meal(
          name: "Shrimp Tacos (Corn Tortillas)", emoji: "🌮", tags: ["Mexican", "Gluten-Free"],
          matchScore: 0.86),
      ]
    } else {
      meals = [
        Meal(
          name: "Spaghetti Carbonara", emoji: "🍝", tags: ["Italian", "Comfort"], matchScore: 0.9),
        Meal(name: "Chicken Fajitas", emoji: "🌯", tags: ["Mexican", "Quick"], matchScore: 0.85),
        Meal(name: "Beef Stir-Fry", emoji: "🥘", tags: ["Asian", "Quick"], matchScore: 0.88),
        Meal(name: "Fish Tacos", emoji: "🌮", tags: ["Mexican", "Seafood"], matchScore: 0.87),
        Meal(name: "BBQ Ribs", emoji: "🍖", tags: ["BBQ", "Comfort"], matchScore: 0.86),
      ]
    }

    // Shuffle and return requested number
    return Array(meals.shuffled().prefix(request.numberOfMeals))
  }
}

// MARK: - Groq Errors
enum GroqError: LocalizedError {
  case invalidURL
  case invalidResponse
  case httpError(Int)
  case apiError(String)
  case parsingError
  case noMealsGenerated

  var errorDescription: String? {
    switch self {
    case .invalidURL:
      return "Invalid API URL"
    case .invalidResponse:
      return "Invalid response from server"
    case .httpError(let code):
      return "HTTP error: \(code)"
    case .apiError(let message):
      return "API error: \(message)"
    case .parsingError:
      return "Failed to parse meal suggestions"
    case .noMealsGenerated:
      return "No meals were generated"
    }
  }
}

// MARK: - Mock Service for Testing
extension GroqService {
  /// Use this for testing without making API calls
  func generateMockMealSuggestions(request: MealSuggestionRequest) -> [Meal] {
    // This would return the same fallback meals we currently have
    // But adapted based on restrictions
    let mockMeals = [
      Meal(
        name: "Thai Basil Stir-Fry", emoji: "🥘", tags: ["Thai", "Quick", "Spicy"], matchScore: 0.85),
      Meal(
        name: "Mediterranean Bowl", emoji: "🥙", tags: ["Mediterranean", "Healthy"], matchScore: 0.82
      ),
      Meal(name: "Homemade Ramen", emoji: "🍜", tags: ["Japanese", "Comfort"], matchScore: 0.79),
      Meal(
        name: "Stuffed Bell Peppers", emoji: "🫑", tags: ["Healthy", "Colorful"], matchScore: 0.77),
      Meal(name: "Coconut Curry", emoji: "🍛", tags: ["Indian", "Creamy"], matchScore: 0.88),
    ]

    // Adapt for vegan if needed
    if request.restrictions.contains("vegan") {
      return mockMeals.map { meal in
        var adapted = meal
        if meal.name.contains("Chicken") || meal.name.contains("Beef") {
          adapted.name = meal.name.replacingOccurrences(of: "Chicken", with: "Tofu")
            .replacingOccurrences(of: "Beef", with: "Plant-Based")
        }
        return adapted
      }
    }

    return mockMeals
  }
}
