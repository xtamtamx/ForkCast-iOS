import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var currentPage = 0
    
    var body: some View {
        TabView(selection: $currentPage) {
            OnboardingPage1()
                .tag(0)
            
            OnboardingPage2()
                .tag(1)
            
            OnboardingPage3()
                .tag(2)
            
            OnboardingPreferencesPage()
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

struct OnboardingPage1: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.orange)
            
            VStack(spacing: 16) {
                Text("Welcome to ForkCast")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Stop arguing about dinner.\nStart agreeing on meals.")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}

struct OnboardingPage2: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "hand.draw.fill")
                .font(.system(size: 100))
                .foregroundColor(.orange)
            
            VStack(spacing: 16) {
                Text("Swipe to Decide")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Swipe right on meals you love,\nleft on ones you don't.\nIt's that simple!")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}

struct OnboardingPage3: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "person.2.fill")
                .font(.system(size: 100))
                .foregroundColor(.orange)
            
            VStack(spacing: 16) {
                Text("Sync with Your Partner")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Connect with your partner to find\nmeals you both will love.\nNo more food fights!")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}

struct OnboardingPreferencesPage: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var vegetarian = false
    @State private var vegan = false
    @State private var glutenFree = false
    @State private var dairyFree = false
    @State private var selectedCuisines: Set<String> = []
    @State private var maxCookTime = 30.0
    
    let cuisines = ["Italian", "Mexican", "Thai", "Indian", "Chinese", "Japanese", "Mediterranean", "American"]
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Set Your Preferences")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 40)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Dietary restrictions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Dietary Restrictions")
                            .font(.headline)
                        
                        VStack(spacing: 8) {
                            PreferenceToggle(title: "Vegetarian", isOn: $vegetarian)
                            PreferenceToggle(title: "Vegan", isOn: $vegan)
                            PreferenceToggle(title: "Gluten-Free", isOn: $glutenFree)
                            PreferenceToggle(title: "Dairy-Free", isOn: $dairyFree)
                        }
                    }
                    
                    // Favorite cuisines
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Favorite Cuisines")
                            .font(.headline)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 10) {
                            ForEach(cuisines, id: \.self) { cuisine in
                                CuisineChip(
                                    title: cuisine,
                                    isSelected: selectedCuisines.contains(cuisine)
                                ) {
                                    if selectedCuisines.contains(cuisine) {
                                        selectedCuisines.remove(cuisine)
                                    } else {
                                        selectedCuisines.insert(cuisine)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Cook time preference
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Maximum Cook Time")
                            .font(.headline)
                        
                        VStack(alignment: .leading) {
                            Text("\(Int(maxCookTime)) minutes")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Slider(value: $maxCookTime, in: 15...90, step: 15)
                                .tint(.orange)
                        }
                    }
                }
                .padding()
            }
            
            Button(action: completeOnboarding) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding()
        }
    }
    
    private func completeOnboarding() {
        // Save preferences and mark onboarding complete
        Task {
            // Update profile with onboarding completed
            // Navigate to main app
        }
    }
}

struct PreferenceToggle: View {
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        Toggle(isOn: $isOn) {
            Text(title)
                .font(.subheadline)
        }
        .tint(.orange)
    }
}

struct CuisineChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.orange : Color(.systemGray5))
                .clipShape(Capsule())
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AuthManager())
}