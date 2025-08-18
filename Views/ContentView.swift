import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            SimpleMealSwipeView()
                .tabItem {
                    Label("Discover", systemImage: "fork.knife")
                }
                .tag(1)
            
            SimpleShoppingListView()
                .tabItem {
                    Label("Shop", systemImage: "cart.fill")
                }
                .tag(2)
            
            SimplePartnerView()
                .tabItem {
                    Label("Partner", systemImage: "person.2.fill")
                }
                .tag(3)
            
            SimpleSettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .tint(.orange)
    }
}

// Simplified views without external dependencies
struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Welcome section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Welcome back,")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        Text("Chef")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // Quick actions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                QuickActionCard(icon: "fork.knife", title: "Find Meals", color: .orange)
                                QuickActionCard(icon: "calendar", title: "Plan Week", color: .blue)
                                QuickActionCard(icon: "cart", title: "Shop List", color: .green)
                                QuickActionCard(icon: "person.2", title: "Add Partner", color: .purple)
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Today's meals placeholder
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Today's Meals")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            MealCard(mealType: "Breakfast", meal: "Not planned")
                            MealCard(mealType: "Lunch", meal: "Not planned")
                            MealCard(mealType: "Dinner", meal: "Not planned")
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 100)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(color)
                .clipShape(Circle())
            
            Text(title)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .frame(width: 80)
    }
}

struct MealCard: View {
    let mealType: String
    let meal: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(mealType)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(meal)
                    .font(.headline)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 5)
    }
}

struct SimpleMealSwipeView: View {
    @State private var currentIndex = 0
    @State private var dragOffset = CGSize.zero
    let meals = ["Tacos", "Pasta", "Pizza", "Salad", "Burger"]
    
    var body: some View {
        NavigationStack {
            VStack {
                if currentIndex < meals.count {
                    // Card
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(LinearGradient(
                                colors: [.orange.opacity(0.6), .orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(height: 400)
                            .overlay(
                                VStack {
                                    Image(systemName: "fork.knife")
                                        .font(.system(size: 60))
                                        .foregroundColor(.white)
                                    
                                    Text(meals[currentIndex])
                                        .font(.largeTitle)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                }
                            )
                            .offset(x: dragOffset.width)
                            .rotationEffect(.degrees(Double(dragOffset.width / 10)))
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        dragOffset = value.translation
                                    }
                                    .onEnded { value in
                                        if abs(value.translation.width) > 100 {
                                            withAnimation {
                                                dragOffset = CGSize(
                                                    width: value.translation.width > 0 ? 500 : -500,
                                                    height: 0
                                                )
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                currentIndex += 1
                                                dragOffset = .zero
                                            }
                                        } else {
                                            withAnimation {
                                                dragOffset = .zero
                                            }
                                        }
                                    }
                            )
                    }
                    .padding()
                    
                    // Buttons
                    HStack(spacing: 60) {
                        Button(action: {
                            withAnimation {
                                dragOffset = CGSize(width: -500, height: 0)
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                currentIndex += 1
                                dragOffset = .zero
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(.white, .red)
                        }
                        
                        Button(action: {
                            withAnimation {
                                dragOffset = CGSize(width: 500, height: 0)
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                currentIndex += 1
                                dragOffset = .zero
                            }
                        }) {
                            Image(systemName: "heart.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(.white, .green)
                        }
                    }
                    .padding()
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                        
                        Text("All done!")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Button("Start Over") {
                            currentIndex = 0
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.orange)
                        .clipShape(Capsule())
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SimpleShoppingListView: View {
    @State private var items = ["Milk", "Eggs", "Bread", "Cheese"]
    @State private var newItem = ""
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(items, id: \.self) { item in
                    HStack {
                        Image(systemName: "circle")
                            .foregroundColor(.gray)
                        Text(item)
                        Spacer()
                    }
                }
                .onDelete { indexSet in
                    items.remove(atOffsets: indexSet)
                }
                
                HStack {
                    TextField("Add item", text: $newItem)
                    Button("Add") {
                        if !newItem.isEmpty {
                            items.append(newItem)
                            newItem = ""
                        }
                    }
                }
            }
            .navigationTitle("Shopping List")
        }
    }
}

struct SimplePartnerView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()
                
                Image(systemName: "person.2.circle")
                    .font(.system(size: 80))
                    .foregroundColor(.orange)
                
                Text("Connect with Your Partner")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Sync your meal preferences and vote on meals together")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(spacing: 16) {
                    Button(action: {}) {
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
                    
                    Button(action: {}) {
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
        }
    }
}

struct SimpleSettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("User")
                                .font(.headline)
                            Text("user@example.com")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Preferences") {
                    Label("Dietary Preferences", systemImage: "leaf")
                    Label("Cooking Preferences", systemImage: "flame")
                    Label("Meal Reminders", systemImage: "bell")
                }
                
                Section("Support") {
                    Label("Remove Ads", systemImage: "star")
                    Label("Help & FAQ", systemImage: "questionmark.circle")
                    Label("Contact Support", systemImage: "envelope")
                }
                
                Section {
                    Button(action: {}) {
                        Label("Sign Out", systemImage: "arrow.right.square")
                            .foregroundColor(.orange)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    ContentView()
}