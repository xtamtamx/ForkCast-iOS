import SwiftUI
import StoreKit

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showDeleteAccount = false
    @State private var showSignOut = false
    @State private var notificationsEnabled = true
    @State private var showPurchaseOptions = false
    
    var body: some View {
        NavigationStack {
            List {
                // Profile section
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authManager.profile?.fullName ?? "User")
                                .font(.headline)
                            Text(authManager.profile?.email ?? "")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    
                    NavigationLink(destination: EditProfileView()) {
                        Label("Edit Profile", systemImage: "pencil")
                    }
                }
                
                // Preferences section
                Section("Preferences") {
                    NavigationLink(destination: DietaryPreferencesView()) {
                        Label("Dietary Preferences", systemImage: "leaf")
                    }
                    
                    Toggle(isOn: $notificationsEnabled) {
                        Label("Meal Reminders", systemImage: "bell")
                    }
                    
                    NavigationLink(destination: CookingPreferencesView()) {
                        Label("Cooking Preferences", systemImage: "flame")
                    }
                }
                
                // Support section
                Section("Support") {
                    Button(action: { showPurchaseOptions = true }) {
                        HStack {
                            Label("Remove Ads", systemImage: "star")
                            Spacer()
                            Text("$4.99")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Link(destination: URL(string: "https://forkcast.app/help")!) {
                        Label("Help & FAQ", systemImage: "questionmark.circle")
                    }
                    
                    Link(destination: URL(string: "mailto:support@forkcast.app")!) {
                        Label("Contact Support", systemImage: "envelope")
                    }
                    
                    NavigationLink(destination: AboutView()) {
                        Label("About", systemImage: "info.circle")
                    }
                }
                
                // Legal section
                Section("Legal") {
                    Link(destination: URL(string: "https://forkcast.app/privacy")!) {
                        Label("Privacy Policy", systemImage: "lock")
                    }
                    
                    Link(destination: URL(string: "https://forkcast.app/terms")!) {
                        Label("Terms of Service", systemImage: "doc.text")
                    }
                }
                
                // Account actions
                Section {
                    Button(action: { showSignOut = true }) {
                        Label("Sign Out", systemImage: "arrow.right.square")
                            .foregroundColor(.orange)
                    }
                    
                    Button(action: { showDeleteAccount = true }) {
                        Label("Delete Account", systemImage: "trash")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog("Sign Out?", isPresented: $showSignOut) {
                Button("Sign Out", role: .destructive) {
                    Task {
                        try? await authManager.signOut()
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .confirmationDialog("Delete Account?", isPresented: $showDeleteAccount) {
                Button("Delete Account", role: .destructive) {
                    // Handle account deletion
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This action cannot be undone. All your data will be permanently deleted.")
            }
            .sheet(isPresented: $showPurchaseOptions) {
                PurchaseView()
            }
        }
    }
}

struct EditProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var fullName = ""
    @State private var email = ""
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Form {
            Section("Personal Information") {
                TextField("Full Name", text: $fullName)
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }
        }
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    // Save changes
                    dismiss()
                }
            }
        }
        .onAppear {
            fullName = authManager.profile?.fullName ?? ""
            email = authManager.profile?.email ?? ""
        }
    }
}

struct DietaryPreferencesView: View {
    @State private var vegetarian = false
    @State private var vegan = false
    @State private var glutenFree = false
    @State private var dairyFree = false
    @State private var nutFree = false
    @State private var selectedAllergies: Set<String> = []
    
    let commonAllergies = ["Peanuts", "Tree Nuts", "Milk", "Eggs", "Wheat", "Soy", "Fish", "Shellfish"]
    
    var body: some View {
        Form {
            Section("Dietary Restrictions") {
                Toggle("Vegetarian", isOn: $vegetarian)
                Toggle("Vegan", isOn: $vegan)
                Toggle("Gluten-Free", isOn: $glutenFree)
                Toggle("Dairy-Free", isOn: $dairyFree)
                Toggle("Nut-Free", isOn: $nutFree)
            }
            
            Section("Allergies") {
                ForEach(commonAllergies, id: \.self) { allergy in
                    HStack {
                        Text(allergy)
                        Spacer()
                        if selectedAllergies.contains(allergy) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.orange)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if selectedAllergies.contains(allergy) {
                            selectedAllergies.remove(allergy)
                        } else {
                            selectedAllergies.insert(allergy)
                        }
                    }
                }
            }
        }
        .navigationTitle("Dietary Preferences")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CookingPreferencesView: View {
    @State private var maxCookTime = 30.0
    @State private var skillLevel = "intermediate"
    @State private var avoidIngredients = ""
    
    let skillLevels = ["beginner", "intermediate", "advanced"]
    
    var body: some View {
        Form {
            Section("Time Preferences") {
                VStack(alignment: .leading) {
                    Text("Maximum Cook Time: \(Int(maxCookTime)) minutes")
                        .font(.subheadline)
                    Slider(value: $maxCookTime, in: 15...120, step: 15)
                        .tint(.orange)
                }
            }
            
            Section("Skill Level") {
                Picker("Cooking Experience", selection: $skillLevel) {
                    ForEach(skillLevels, id: \.self) { level in
                        Text(level.capitalized).tag(level)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            Section("Ingredients to Avoid") {
                TextField("e.g., cilantro, mushrooms", text: $avoidIngredients)
            }
        }
        .navigationTitle("Cooking Preferences")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PurchaseView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "star.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                
                Text("Support ForkCast")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Remove ads and support development")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                VStack(spacing: 16) {
                    PurchaseOption(
                        title: "Remove Ads Forever",
                        price: "$4.99",
                        description: "One-time purchase",
                        isPopular: true
                    ) {
                        // Handle purchase
                    }
                    
                    PurchaseOption(
                        title: "Tip Jar - Small",
                        price: "$1.99",
                        description: "Buy us a coffee",
                        isPopular: false
                    ) {
                        // Handle purchase
                    }
                    
                    PurchaseOption(
                        title: "Tip Jar - Large",
                        price: "$9.99",
                        description: "Buy us lunch",
                        isPopular: false
                    ) {
                        // Handle purchase
                    }
                }
                .padding()
                
                Spacer()
                
                Button("Restore Purchases") {
                    // Restore purchases
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PurchaseOption: View {
    let title: String
    let price: String
    let description: String
    let isPopular: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.headline)
                        if isPopular {
                            Text("POPULAR")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.orange)
                                .clipShape(Capsule())
                        }
                    }
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text(price)
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Build")
                    Spacer()
                    Text("2024.1")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Credits") {
                Text("ForkCast is made with ❤️ to help couples stop arguing about dinner and start enjoying meals together.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthManager())
}