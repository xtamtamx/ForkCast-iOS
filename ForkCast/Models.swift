import Foundation
import SwiftUI

// MARK: - Screen Navigation Enum
enum Screen: String {
  case onboarding
  case home
  case createPlan
  case voting
  case schedule
  case shopping
}

// MARK: - Onboarding Step Enum
enum OnboardingStep: String {
  case signup
  case restrictions  // dietary restrictions
  case preferences  // food preferences
  case group  // group creation
}

// MARK: - Vote Type Enum
enum VoteType: String {
  case up = "thumbs_up"
  case down = "thumbs_down"
  case neutral = "neutral"
}

// MARK: - Dietary Restriction Enum
enum DietaryRestriction: String, CaseIterable {
  case vegan = "Vegan"
  case vegetarian = "Vegetarian"
  case glutenFree = "Gluten-Free"
  case dairyFree = "Dairy-Free"
  case nutFree = "Nut-Free"
  case kosher = "Kosher"
  case halal = "Halal"
  case lowCarb = "Low-Carb"
  case keto = "Keto"
  case pescatarian = "Pescatarian"
  case other = "Other"
}

// MARK: - Meal Type Enum
enum MealType: String, CaseIterable {
  case breakfast = "Breakfast"
  case lunch = "Lunch"
  case dinner = "Dinner"
  case snack = "Snack"
}

// MARK: - Input Validation
struct InputValidator {
  static func validateAge(_ ageString: String) -> Int? {
    guard let age = Int(ageString),
      age > 0,
      age < 150
    else {
      return nil
    }
    return age
  }

  static func validateName(_ name: String) -> Bool {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    return !trimmed.isEmpty && trimmed.count >= 2 && trimmed.count <= 50
  }

  static func validateGroupName(_ name: String) -> Bool {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    return !trimmed.isEmpty && trimmed.count >= 3 && trimmed.count <= 30
  }

  static func validateEmail(_ email: String) -> Bool {
    let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
    let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
    return emailPred.evaluate(with: email)
  }

  static func sanitizeInput(_ input: String) -> String {
    return input.trimmingCharacters(in: .whitespacesAndNewlines)
      .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
  }
}

// MARK: - Error Types
enum ForkCastError: LocalizedError {
  case invalidAge
  case invalidName
  case invalidGroupName
  case missingRequiredField(String)
  case apiKeyMissing(String)
  case networkError(String)

  var errorDescription: String? {
    switch self {
    case .invalidAge:
      return "Please enter a valid age between 1 and 150"
    case .invalidName:
      return "Please enter a valid name (2-50 characters)"
    case .invalidGroupName:
      return "Please enter a valid group name (3-30 characters)"
    case .missingRequiredField(let field):
      return "Required field missing: \(field)"
    case .apiKeyMissing(let key):
      return "API key missing: \(key). Please set environment variables."
    case .networkError(let message):
      return "Network error: \(message)"
    }
  }
}

// MARK: - Alert Model
struct AlertItem: Identifiable {
  let id = UUID()
  let title: String
  let message: String
  let dismissButton: Alert.Button = .default(Text("OK"))
}
