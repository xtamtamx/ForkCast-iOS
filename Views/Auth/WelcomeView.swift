import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    @State private var showSignUp = false
    @State private var showSignIn = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.orange.opacity(0.1), Color.orange.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Logo
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 100))
                        .foregroundStyle(.orange)
                    
                    VStack(spacing: 10) {
                        Text("ForkCast")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Stop arguing about dinner.\nStart agreeing.")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 16) {
                        // Sign in with Apple
                        SignInWithAppleButton(
                            .signIn,
                            onRequest: { request in
                                request.requestedScopes = [.fullName, .email]
                            },
                            onCompletion: { result in
                                handleSignInWithApple(result)
                            }
                        )
                        .signInWithAppleButtonStyle(.black)
                        .frame(height: 50)
                        .cornerRadius(25)
                        
                        // Sign up with email
                        Button(action: { showSignUp = true }) {
                            Text("Sign up with Email")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.orange)
                                .cornerRadius(25)
                        }
                        
                        // Sign in
                        Button(action: { showSignIn = true }) {
                            Text("Already have an account? Sign in")
                                .font(.subheadline)
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 50)
                }
            }
            .sheet(isPresented: $showSignUp) {
                SignUpView()
            }
            .sheet(isPresented: $showSignIn) {
                SignInView()
            }
        }
    }
    
    private func handleSignInWithApple(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            // Handle successful authorization
            if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
                // Process the Apple ID credential
                print("User ID: \(appleIDCredential.user)")
            }
        case .failure(let error):
            print("Sign in with Apple failed: \(error)")
        }
    }
}

#Preview {
    WelcomeView()
}