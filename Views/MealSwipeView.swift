import SwiftUI

struct MealSwipeView: View {
    @EnvironmentObject var mealManager: MealManager
    @State private var currentIndex = 0
    @State private var dragOffset = CGSize.zero
    @State private var showDetails = false
    @State private var selectedMeal: Meal?
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if mealManager.suggestedMeals.isEmpty {
                    EmptyStateView()
                } else if currentIndex >= mealManager.suggestedMeals.count {
                    CompletedView(onRestart: resetSwipes)
                } else {
                    VStack {
                        // Progress indicator
                        ProgressView(value: Double(currentIndex), total: Double(mealManager.suggestedMeals.count))
                            .tint(.orange)
                            .padding(.horizontal)
                        
                        // Card stack
                        ZStack {
                            ForEach(Array(mealManager.suggestedMeals.enumerated()), id: \.element.id) { index, meal in
                                if index >= currentIndex && index < currentIndex + 2 {
                                    MealCard(meal: meal)
                                        .offset(y: index == currentIndex ? 0 : 10)
                                        .scaleEffect(index == currentIndex ? 1 : 0.95)
                                        .opacity(index == currentIndex ? 1 : 0.7)
                                        .offset(x: index == currentIndex ? dragOffset.width : 0)
                                        .rotationEffect(.degrees(Double(dragOffset.width / 10)))
                                        .gesture(
                                            index == currentIndex ? dragGesture : nil
                                        )
                                        .onTapGesture {
                                            selectedMeal = meal
                                            showDetails = true
                                        }
                                        .animation(.spring(), value: dragOffset)
                                }
                            }
                        }
                        .padding()
                        
                        // Action buttons
                        HStack(spacing: 60) {
                            // Dislike button
                            Button(action: { swipeCard(.left) }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.white, .red)
                            }
                            
                            // Undo button
                            Button(action: undoLastSwipe) {
                                Image(systemName: "arrow.uturn.backward.circle.fill")
                                    .font(.system(size: 45))
                                    .foregroundStyle(.white, .gray)
                            }
                            .disabled(currentIndex == 0)
                            
                            // Like button
                            Button(action: { swipeCard(.right) }) {
                                Image(systemName: "heart.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.white, .green)
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { mealManager.loadNewMeals() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .sheet(item: $selectedMeal) { meal in
                MealDetailView(meal: meal)
            }
        }
    }
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                let threshold: CGFloat = 100
                
                if abs(value.translation.width) > threshold {
                    swipeCard(value.translation.width > 0 ? .right : .left)
                } else {
                    withAnimation(.spring()) {
                        dragOffset = .zero
                    }
                }
            }
    }
    
    private func swipeCard(_ direction: SwipeDirection) {
        guard currentIndex < mealManager.suggestedMeals.count else { return }
        
        let meal = mealManager.suggestedMeals[currentIndex]
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        withAnimation(.easeOut(duration: 0.3)) {
            dragOffset = CGSize(
                width: direction == .right ? 500 : -500,
                height: 0
            )
        }
        
        // Save vote
        Task {
            await mealManager.voteMeal(meal, vote: direction == .right ? .like : .dislike)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentIndex += 1
            dragOffset = .zero
        }
    }
    
    private func undoLastSwipe() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
    }
    
    private func resetSwipes() {
        currentIndex = 0
        mealManager.loadNewMeals()
    }
}

enum SwipeDirection {
    case left, right
}

struct MealCard: View {
    let meal: Meal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image placeholder
            ZStack {
                LinearGradient(
                    colors: [.orange.opacity(0.6), .orange],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                Image(systemName: "fork.knife")
                    .font(.system(size: 60))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(height: 300)
            
            // Content
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(meal.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Text(meal.cuisine)
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .clipShape(Capsule())
                }
                
                Text(meal.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                
                HStack(spacing: 16) {
                    Label("\(meal.cookTime) min", systemImage: "clock")
                    Label(meal.difficulty.capitalized, systemImage: "chart.bar")
                    Label("Serves \(meal.servings)", systemImage: "person.2")
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(meal.mainIngredients, id: \.self) { ingredient in
                            Text(ingredient)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color(.systemGray6))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 10)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No meals available")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Pull to refresh or check back later")
                .foregroundColor(.secondary)
        }
    }
}

struct CompletedView: View {
    let onRestart: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("All done!")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("You've reviewed all available meals")
                .foregroundColor(.secondary)
            
            Button(action: onRestart) {
                Text("Start Over")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.orange)
                    .clipShape(Capsule())
            }
        }
    }
}

#Preview {
    MealSwipeView()
        .environmentObject(MealManager())
}