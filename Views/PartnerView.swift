import SwiftUI

struct PartnerView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var partnerCode = ""
    @State private var showInviteSheet = false
    @State private var showJoinSheet = false
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            if authManager.profile?.partnerId != nil {
                // Has partner
                PartnerConnectedView()
            } else {
                // No partner
                NoPartnerView(
                    showInviteSheet: $showInviteSheet,
                    showJoinSheet: $showJoinSheet
                )
            }
        }
    }
}

struct NoPartnerView: View {
    @Binding var showInviteSheet: Bool
    @Binding var showJoinSheet: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "person.2.circle")
                .font(.system(size: 80))
                .foregroundColor(.orange)
            
            VStack(spacing: 12) {
                Text("Connect with Your Partner")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Sync your meal preferences and vote on meals together")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            VStack(spacing: 16) {
                Button(action: { showInviteSheet = true }) {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("Invite Partner")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                Button(action: { showJoinSheet = true }) {
                    HStack {
                        Image(systemName: "link")
                        Text("Join with Code")
                    }
                    .font(.headline)
                    .foregroundColor(.orange)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .navigationTitle("Partner")
        .sheet(isPresented: $showInviteSheet) {
            InvitePartnerSheet()
        }
        .sheet(isPresented: $showJoinSheet) {
            JoinPartnerSheet()
        }
    }
}

struct PartnerConnectedView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showDisconnectAlert = false
    
    var body: some View {
        List {
            Section {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.orange)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Partner Name") // TODO: Get from profile
                            .font(.headline)
                        Text("Connected")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 8)
            }
            
            Section("Shared Preferences") {
                NavigationLink(destination: SharedPreferencesView()) {
                    Label("Dietary Preferences", systemImage: "leaf")
                }
                
                NavigationLink(destination: VotingHistoryView()) {
                    Label("Voting History", systemImage: "chart.bar")
                }
                
                NavigationLink(destination: AgreementStatsView()) {
                    Label("Agreement Stats", systemImage: "heart.circle")
                }
            }
            
            Section("Meal Planning") {
                NavigationLink(destination: SharedCalendarView()) {
                    Label("Shared Calendar", systemImage: "calendar")
                }
                
                NavigationLink(destination: SharedShoppingListView()) {
                    Label("Shared Shopping List", systemImage: "cart")
                }
            }
            
            Section {
                Button(action: { showDisconnectAlert = true }) {
                    Label("Disconnect Partner", systemImage: "person.badge.minus")
                        .foregroundColor(.red)
                }
            }
        }
        .navigationTitle("Partner")
        .alert("Disconnect Partner?", isPresented: $showDisconnectAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Disconnect", role: .destructive) {
                // Handle disconnection
            }
        } message: {
            Text("This will remove the connection with your partner. You can reconnect anytime.")
        }
    }
}

struct InvitePartnerSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var inviteCode = generateInviteCode()
    @State private var copied = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Image(systemName: "person.badge.plus")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                
                Text("Share this code with your partner")
                    .font(.headline)
                
                VStack(spacing: 16) {
                    Text(inviteCode)
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.orange)
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Button(action: copyCode) {
                        HStack {
                            Image(systemName: copied ? "checkmark" : "doc.on.doc")
                            Text(copied ? "Copied!" : "Copy Code")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(copied ? Color.green : Color.orange)
                        .clipShape(Capsule())
                    }
                    
                    ShareLink(item: "Join me on ForkCast! Use code: \(inviteCode)") {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share Code")
                        }
                        .font(.headline)
                        .foregroundColor(.orange)
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .clipShape(Capsule())
                    }
                }
                
                Text("Code expires in 24 hours")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Invite Partner")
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
    
    private func copyCode() {
        UIPasteboard.general.string = inviteCode
        withAnimation {
            copied = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                copied = false
            }
        }
    }
    
    private static func generateInviteCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map { _ in letters.randomElement()! })
    }
}

struct JoinPartnerSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var partnerCode = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Image(systemName: "link.circle")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                
                Text("Enter your partner's code")
                    .font(.headline)
                
                TextField("Enter Code", text: $partnerCode)
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .autocapitalization(.allCharacters)
                
                if let error = errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                Button(action: joinPartner) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Connect")
                            .fontWeight(.semibold)
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(partnerCode.count == 6 ? Color.orange : Color.gray)
                .clipShape(Capsule())
                .disabled(partnerCode.count != 6 || isLoading)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Join Partner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func joinPartner() {
        isLoading = true
        errorMessage = nil
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isLoading = false
            // Handle success or error
            dismiss()
        }
    }
}

struct SharedPreferencesView: View {
    var body: some View {
        List {
            Section("Your Preferences") {
                Text("Vegetarian")
                Text("Gluten-Free")
            }
            
            Section("Partner's Preferences") {
                Text("Dairy-Free")
                Text("No Spicy Food")
            }
            
            Section("Combined Restrictions") {
                Text("Vegetarian")
                Text("Gluten-Free")
                Text("Dairy-Free")
                Text("No Spicy Food")
            }
        }
        .navigationTitle("Shared Preferences")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct VotingHistoryView: View {
    var body: some View {
        List {
            ForEach(0..<10) { _ in
                HStack {
                    VStack(alignment: .leading) {
                        Text("Grilled Chicken Tacos")
                            .font(.headline)
                        Text("Both liked • 2 days ago")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.green)
                        Image(systemName: "heart.fill")
                            .foregroundColor(.green)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Voting History")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AgreementStatsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Agreement score
                VStack(spacing: 12) {
                    Text("75%")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.orange)
                    
                    Text("Agreement Rate")
                        .font(.headline)
                    
                    Text("You and your partner agree on 3 out of 4 meals")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Stats grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    StatCard(title: "Meals Agreed", value: "42", icon: "heart.fill", color: .green)
                    StatCard(title: "Meals Disagreed", value: "14", icon: "xmark.circle", color: .red)
                    StatCard(title: "Current Streak", value: "7", icon: "flame.fill", color: .orange)
                    StatCard(title: "Best Streak", value: "12", icon: "star.fill", color: .yellow)
                }
                
                // Top agreed cuisines
                VStack(alignment: .leading, spacing: 12) {
                    Text("Favorite Cuisines")
                        .font(.headline)
                    
                    ForEach(["Italian", "Mexican", "Thai"], id: \.self) { cuisine in
                        HStack {
                            Text(cuisine)
                            Spacer()
                            Text("85%")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Agreement Stats")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct SharedCalendarView: View {
    var body: some View {
        Text("Shared Calendar")
            .navigationTitle("Shared Calendar")
            .navigationBarTitleDisplayMode(.inline)
    }
}

struct SharedShoppingListView: View {
    var body: some View {
        Text("Shared Shopping List")
            .navigationTitle("Shopping List")
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    PartnerView()
        .environmentObject(AuthManager())
}