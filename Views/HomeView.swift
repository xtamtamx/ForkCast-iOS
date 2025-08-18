import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var mealManager: MealManager
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Welcome section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Welcome back,")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        Text(authManager.profile?.fullName ?? "Chef")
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
                                QuickActionCard(
                                    icon: "fork.knife",
                                    title: "Find Meals",
                                    color: .orange
                                ) {
                                    // Navigate to swipe view
                                }
                                
                                QuickActionCard(
                                    icon: "calendar",
                                    title: "Plan Week",
                                    color: .blue
                                ) {
                                    // Navigate to meal planning
                                }
                                
                                QuickActionCard(
                                    icon: "cart",
                                    title: "Shop List",
                                    color: .green
                                ) {
                                    // Navigate to shopping list
                                }
                                
                                QuickActionCard(
                                    icon: "person.2",
                                    title: "Add Partner",
                                    color: .purple
                                ) {
                                    // Navigate to partner view
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Today's meals
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Today's Meals")
                                .font(.headline)
                            
                            Spacer()
                            
                            Button("View All") {
                                // Navigate to full calendar
                            }
                            .font(.subheadline)
                            .foregroundColor(.orange)
                        }
                        .padding(.horizontal)
                        
                        if mealManager.plannedMeals.isEmpty {
                            EmptyMealCard()
                                .padding(.horizontal)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(MealType.allCases, id: \.self) { mealType in
                                    if let plannedMeal = todaysMeal(for: mealType) {
                                        PlannedMealCard(
                                            mealType: mealType,
                                            meal: getMeal(for: plannedMeal)
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Recent likes
                    if !mealManager.likedMeals.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Recently Liked")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(mealManager.likedMeals.prefix(5)) { meal in
                                        LikedMealCard(meal: meal)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.bottom, 100)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "bell")
                    }
                }
            }
        }
    }
    
    private func todaysMeal(for type: MealType) -> PlannedMeal? {
        let calendar = Calendar.current
        return mealManager.plannedMeals.first { meal in
            calendar.isDateInToday(meal.date) && meal.mealType == type
        }
    }
    
    private func getMeal(for plannedMeal: PlannedMeal) -> Meal? {
        mealManager.suggestedMeals.first { $0.id == plannedMeal.mealId }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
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
}

struct EmptyMealCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text("No meals planned for today")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button("Plan Meals") {
                // Navigate to meal planning
            }
            .font(.subheadline)
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(Color.orange)
            .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct PlannedMealCard: View {
    let mealType: MealType
    let meal: Meal?
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(mealType.rawValue.capitalized)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(meal?.name ?? "Not planned")
                    .font(.headline)
                
                if let meal = meal {
                    Text("\(meal.cookTime) min • \(meal.difficulty.capitalized)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if meal != nil {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 5)
    }
}

struct LikedMealCard: View {
    let meal: Meal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Image placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(LinearGradient(
                    colors: [.orange.opacity(0.4), .orange.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 120, height: 90)
                .overlay(
                    Image(systemName: "fork.knife")
                        .font(.title2)
                        .foregroundColor(.white)
                )
            
            Text(meal.name)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)
            
            Text("\(meal.cookTime) min")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(width: 120)
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthManager())
        .environmentObject(MealManager())
}