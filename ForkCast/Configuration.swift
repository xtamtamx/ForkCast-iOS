import Foundation

enum Configuration {
  // MARK: - Environment Variables
  // These should be set in your Xcode scheme or CI/CD environment
  static var supabaseURL: String {
    ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? ""
  }

  static var supabaseAnonKey: String {
    ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? ""
  }

  static var groqAPIKey: String {
    ProcessInfo.processInfo.environment["GROQ_API_KEY"] ?? ""
  }

  // MARK: - App Configuration
  static let appName = "ForkCast"
  static let appDescription = "AI-powered meal planning for groups"

  // MARK: - Validation
  static func validateConfiguration() -> Bool {
    guard !supabaseURL.isEmpty else {
      print("⚠️ Warning: SUPABASE_URL environment variable not set")
      return false
    }
    guard !supabaseAnonKey.isEmpty else {
      print("⚠️ Warning: SUPABASE_ANON_KEY environment variable not set")
      return false
    }
    guard !groqAPIKey.isEmpty else {
      print("⚠️ Warning: GROQ_API_KEY environment variable not set")
      return false
    }
    return true
  }

  // MARK: - Development Defaults (Remove in production)
  #if DEBUG
    static func loadDevelopmentCredentials() {
      // Only for development - these should be in a .env file that is gitignored
      if ProcessInfo.processInfo.environment["SUPABASE_URL"] == nil {
        print("⚠️ Using development credentials - DO NOT use in production")
      }
    }
  #endif
}
