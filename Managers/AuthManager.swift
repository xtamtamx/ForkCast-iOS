import Foundation
import Supabase
import AuthenticationServices

@MainActor
class AuthManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var profile: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let client = SupabaseClient(
        supabaseURL: URL(string: Configuration.supabaseURL)!,
        supabaseKey: Configuration.supabaseAnonKey
    )
    
    init() {
        Task {
            await checkSession()
        }
    }
    
    func checkSession() async {
        do {
            let session = try await client.auth.session
            self.currentUser = session.user
            self.isAuthenticated = session.user != nil
            
            if let user = session.user {
                await loadProfile(userId: user.id)
            }
        } catch {
            self.isAuthenticated = false
        }
    }
    
    func signUp(email: String, password: String, fullName: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let response = try await client.auth.signUp(
            email: email,
            password: password,
            data: ["full_name": .string(fullName)]
        )
        
        if let user = response.user {
            // Create profile
            let profile = UserProfile(
                id: user.id,
                email: email,
                fullName: fullName,
                onboardingCompleted: false
            )
            
            try await client.database
                .from("profiles")
                .insert(profile)
                .execute()
            
            self.currentUser = user
            self.profile = profile
            self.isAuthenticated = true
        }
    }
    
    func signIn(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let session = try await client.auth.signIn(
            email: email,
            password: password
        )
        
        self.currentUser = session.user
        self.isAuthenticated = true
        
        if let user = session.user {
            await loadProfile(userId: user.id)
        }
    }
    
    func signInWithApple() async throws {
        // Implementation for Sign in with Apple
        // This would integrate with ASAuthorizationController
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
        self.currentUser = nil
        self.profile = nil
        self.isAuthenticated = false
    }
    
    private func loadProfile(userId: UUID) async {
        do {
            let response: UserProfile = try await client.database
                .from("profiles")
                .select()
                .eq("id", value: userId.uuidString)
                .single()
                .execute()
                .value
            
            self.profile = response
        } catch {
            print("Error loading profile: \(error)")
        }
    }
}

struct UserProfile: Codable {
    let id: UUID
    let email: String
    let fullName: String
    var partnerId: UUID?
    var onboardingCompleted: Bool
    var subscriptionTier: String = "free"
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case fullName = "full_name"
        case partnerId = "partner_id"
        case onboardingCompleted = "onboarding_completed"
        case subscriptionTier = "subscription_tier"
    }
}