import SwiftUI

// MARK: - Custom Placeholder Style
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - Emoji Generator
func generateFoodEmoji(for text: String) -> String {
    let lowercased = text.lowercased()
    
    // Common food mappings
    let emojiMap: [String: String] = [
        "pizza": "🍕", "burger": "🍔", "taco": "🌮", "sushi": "🍱",
        "pasta": "🍝", "salad": "🥗", "sandwich": "🥪", "chicken": "🍗",
        "steak": "🥩", "fish": "🐟", "shrimp": "🍤", "rice": "🍚",
        "noodle": "🍜", "soup": "🍲", "curry": "🍛", "bread": "🍞",
        "cheese": "🧀", "egg": "🥚", "bacon": "🥓", "hot dog": "🌭",
        "fries": "🍟", "pancake": "🥞", "waffle": "🧇", "cookie": "🍪",
        "cake": "🍰", "pie": "🥧", "donut": "🍩", "chocolate": "🍫",
        "ice cream": "🍦", "coffee": "☕", "tea": "🍵", "beer": "🍺",
        "wine": "🍷", "cocktail": "🍹", "smoothie": "🥤", "juice": "🧃",
        "apple": "🍎", "banana": "🍌", "strawberry": "🍓", "orange": "🍊",
        "avocado": "🥑", "broccoli": "🥦", "carrot": "🥕", "corn": "🌽",
        "potato": "🥔", "tomato": "🍅", "pepper": "🌶️", "mushroom": "🍄",
        "bbq": "🍖", "seafood": "🦞", "lobster": "🦞", "crab": "🦀",
        "oyster": "🦪", "spaghetti": "🍝", "ramen": "🍜", "pho": "🍜",
        "dim sum": "🥟", "dumpling": "🥟", "spring roll": "🌯", "burrito": "🌯",
        "quesadilla": "🧀", "nachos": "🌮", "popcorn": "🍿", "pretzel": "🥨",
        "bagel": "🥯", "croissant": "🥐", "baguette": "🥖", "flatbread": "🫓",
        "eggplant": "🍆", "cucumber": "🥒", "lettuce": "🥬", "spinach": "🥬",
        "onion": "🧅", "garlic": "🧄", "peanut": "🥜", "chestnut": "🌰",
        "meat": "🍖", "poultry": "🍗", "lamb": "🍖", "pork": "🥓",
        "beef": "🥩", "turkey": "🦃", "duck": "🦆"
    ]
    
    // Check for exact matches or partial matches
    for (key, emoji) in emojiMap {
        if lowercased.contains(key) {
            return emoji
        }
    }
    
    // Check for cuisine types
    if lowercased.contains("italian") { return "🇮🇹" }
    if lowercased.contains("mexican") { return "🇲🇽" }
    if lowercased.contains("chinese") { return "🇨🇳" }
    if lowercased.contains("japanese") { return "🇯🇵" }
    if lowercased.contains("indian") { return "🇮🇳" }
    if lowercased.contains("thai") { return "🇹🇭" }
    if lowercased.contains("greek") { return "🇬🇷" }
    if lowercased.contains("french") { return "🇫🇷" }
    if lowercased.contains("korean") { return "🇰🇷" }
    if lowercased.contains("vietnamese") { return "🇻🇳" }
    
    // Default food emoji if no match
    return "🍽️"
}

// MARK: - Main App
@main
struct ForkCastApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Content View (Main Flow Controller)
struct ContentView: View {
    @State private var currentScreen = "onboarding"
    @State private var onboardingStep = "signup"
    @State private var userProfile = UserProfile()
    @State private var currentGroup: Group?
    @State private var planSettings = PlanSettings()
    @State private var currentMealPlan: MealPlan?
    
    var body: some View {
        ZStack {
            // Beautiful gradient background
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.647, blue: 0),
                    Color(red: 1.0, green: 0.42, blue: 0.208)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            switch currentScreen {
            case "onboarding":
                OnboardingFlow(
                    step: $onboardingStep,
                    userProfile: $userProfile,
                    currentGroup: $currentGroup,
                    onComplete: {
                        currentScreen = "home"
                    }
                )
            case "home":
                HomeScreen(
                    userProfile: userProfile,
                    currentGroup: currentGroup,
                    onNewPlan: {
                        currentScreen = "createPlan"
                    }
                )
            case "createPlan":
                CreatePlanFlow(
                    userProfile: userProfile,
                    currentGroup: currentGroup,
                    planSettings: $planSettings,
                    onComplete: { plan in
                        currentMealPlan = plan
                        currentScreen = "voting"
                    },
                    onBack: {
                        currentScreen = "home"
                    }
                )
            case "voting":
                VotingFlow(
                    mealPlan: $currentMealPlan,
                    currentGroup: currentGroup,
                    userProfile: userProfile,
                    planSettings: planSettings,
                    onComplete: {
                        currentScreen = "schedule"
                    },
                    onBack: {
                        currentScreen = "createPlan"
                    }
                )
            case "schedule":
                ScheduleView(
                    mealPlan: currentMealPlan,
                    onGenerateList: {
                        currentScreen = "shopping"
                    },
                    onBack: {
                        currentScreen = "home"
                    }
                )
            case "shopping":
                ShoppingListView(
                    mealPlan: currentMealPlan,
                    onBack: {
                        currentScreen = "schedule"
                    }
                )
            default:
                EmptyView()
            }
        }
    }
}

// MARK: - Data Models
struct UserProfile {
    var name: String = ""
    var email: String = ""
    var restrictions: Set<String> = []
    var avoidIngredients: [String] = []  // Dislikes - prefer not to eat
    var bannedIngredients: [String] = [] // Allergies - absolutely cannot eat
    var favoriteMeals: [Meal] = []
    var bannedMeals: [String] = []
}

struct Group {
    var id = UUID()
    var name: String
    var members: [GroupMember]
}

struct GroupMember: Identifiable {
    var id = UUID()
    var name: String
    var age: Int?
    var isAppUser: Bool = false
    var restrictions: Set<String> = []
    var avoidIngredients: [String] = []
    var bannedIngredients: [String] = []
}

struct PlanSettings {
    var days: Int = 7
    var users: [UUID] = []
    var meals: Set<String> = []
    var moodTags: [String] = []
    var customTags: [String] = []
}

struct MealPlan {
    var id = UUID()
    var settings: PlanSettings
    var schedule: [MealSlot] = []
    var meals: [Meal] = []
}

struct MealSlot {
    var id = UUID()
    var date: Date
    var mealType: String
    var meal: Meal?
    var votes: [UUID: Vote] = [:]
}

struct Meal: Identifiable {
    var id = UUID()
    var name: String
    var emoji: String
    var tags: [String]
    var matchScore: Double
}

struct Vote {
    var userId: UUID
    var vote: VoteType
}

enum VoteType {
    case thumbsUp, thumbsDown, neutral
}

// MARK: - Onboarding Flow
struct OnboardingFlow: View {
    @Binding var step: String
    @Binding var userProfile: UserProfile
    @Binding var currentGroup: Group?
    let onComplete: () -> Void
    
    var body: some View {
        VStack {
            // Progress bar
            ProgressView(value: progressValue)
                .tint(.white)
                .scaleEffect(y: 2)
                .padding()
                .padding(.top, 50)
            
            switch step {
            case "signup":
                SignupStep(userProfile: $userProfile) {
                    step = "restrictions"
                }
            case "restrictions":
                RestrictionsStep(userProfile: $userProfile) {
                    step = "preferences"
                }
            case "preferences":
                PreferencesStep(userProfile: $userProfile) {
                    step = "group"
                }
            case "group":
                GroupSetupStep(userProfile: userProfile, currentGroup: $currentGroup) {
                    onComplete()
                }
            default:
                EmptyView()
            }
        }
    }
    
    private var progressValue: Double {
        switch step {
        case "signup": return 0.25
        case "restrictions": return 0.5
        case "preferences": return 0.75
        case "group": return 1.0
        default: return 0
        }
    }
}

// MARK: - Signup Step
struct SignupStep: View {
    @Binding var userProfile: UserProfile
    let onNext: () -> Void
    @FocusState private var isNameFocused: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Logo with dark background circle for contrast
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.25))
                        .frame(width: 140, height: 140)
                        .blur(radius: 15)
                    
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.white)
                        .symbolEffect(.bounce)
                }
                
                Text("Welcome to ForkCast")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                
                Text("Let's start with your name")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            VStack(spacing: 16) {
                ZStack(alignment: .leading) {
                    if userProfile.name.isEmpty {
                        Text("Your name")
                            .foregroundColor(.black.opacity(0.4))
                            .padding(.horizontal, 13)
                    }
                    TextField("", text: $userProfile.name)
                        .textFieldStyle(.plain)
                        .foregroundColor(.black)
                        .tint(.orange)
                        .padding()
                        .background(Color.white.opacity(0.95))
                        .cornerRadius(12)
                        .focused($isNameFocused)
                }
                
                Button(action: onNext) {
                    HStack {
                        Text("Next")
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(userProfile.name.isEmpty ? Color.white.opacity(0.3) : Color.black.opacity(0.2))
                    .cornerRadius(12)
                }
                .disabled(userProfile.name.isEmpty)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .onTapGesture {
            isNameFocused = false
        }
    }
}

// MARK: - Restrictions Step
struct RestrictionsStep: View {
    @Binding var userProfile: UserProfile
    let onNext: () -> Void
    @State private var otherRestriction = ""
    @FocusState private var isOtherFocused: Bool
    
    let restrictions = [
        ("vegetarian", "Vegetarian", "🥗"),
        ("vegan", "Vegan", "🌱"),
        ("gluten-free", "Gluten Free", "🌾"),
        ("nut-free", "Nut Free", "🥜"),
        ("dairy-free", "Dairy Free", "🥛"),
        ("kosher", "Kosher", "✡️"),
        ("halal", "Halal", "☪️"),
        ("pescatarian", "Pescatarian", "🐟")
    ]
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 20) {
                Text("Any dietary restrictions?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Select all that apply")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(restrictions, id: \.0) { restriction in
                        Button(action: {
                            if userProfile.restrictions.contains(restriction.0) {
                                userProfile.restrictions.remove(restriction.0)
                            } else {
                                userProfile.restrictions.insert(restriction.0)
                            }
                        }) {
                            HStack {
                                Text(restriction.2)
                                    .font(.title2)
                                Text(restriction.1)
                                    .font(.body)
                                Spacer()
                                if userProfile.restrictions.contains(restriction.0) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.white)
                                }
                            }
                            .foregroundColor(.white)
                            .padding()
                            .background(
                                userProfile.restrictions.contains(restriction.0) ?
                                Color.white.opacity(0.25) : Color.white.opacity(0.1)
                            )
                            .cornerRadius(12)
                        }
                    }
                    
                    // Other option with text field
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("✏️")
                                .font(.title2)
                            Text("Other")
                                .font(.body)
                            Spacer()
                        }
                        .foregroundColor(.white)
                        
                        HStack {
                            ZStack(alignment: .leading) {
                                if otherRestriction.isEmpty {
                                    Text("e.g., shellfish allergy, low FODMAP")
                                        .foregroundColor(.black.opacity(0.4))
                                        .padding(.horizontal, 13)
                                }
                                TextField("", text: $otherRestriction)
                                    .textFieldStyle(.plain)
                                    .foregroundColor(.black)
                                    .tint(.orange)
                                    .padding()
                                    .background(Color.white.opacity(0.95))
                                    .cornerRadius(12)
                                    .focused($isOtherFocused)
                                    .onSubmit {
                                        if !otherRestriction.isEmpty {
                                            userProfile.restrictions.insert(otherRestriction)
                                            otherRestriction = ""
                                        }
                                    }
                            }
                            
                            Button(action: {
                                if !otherRestriction.isEmpty {
                                    userProfile.restrictions.insert(otherRestriction)
                                    otherRestriction = ""
                                }
                            }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                        }
                        
                        // Show custom restrictions
                        if !userProfile.restrictions.filter({ !restrictions.map { $0.0 }.contains($0) }).isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack {
                                    ForEach(Array(userProfile.restrictions.filter({ !restrictions.map { $0.0 }.contains($0) })), id: \.self) { item in
                                        HStack(spacing: 6) {
                                            Text(item)
                                            Button(action: {
                                                userProfile.restrictions.remove(item)
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .font(.caption)
                                            }
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.orange.opacity(0.3))
                                        .cornerRadius(20)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                    
                    // None button
                    Button(action: {
                        userProfile.restrictions.removeAll()
                        onNext()
                    }) {
                        HStack {
                            Image(systemName: "checkmark")
                                .font(.title2)
                            Text("None apply")
                            Spacer()
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                    }
                }
            }
            .frame(maxHeight: 400)
            .padding(.horizontal, 40)
            
            Button(action: onNext) {
                HStack {
                    Text("Next")
                    Image(systemName: "arrow.right.circle.fill")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.black.opacity(0.2))
                .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

// MARK: - Preferences Step (Dislikes vs Bans)
struct PreferencesStep: View {
    @Binding var userProfile: UserProfile
    let onNext: () -> Void
    @State private var dislikeInput = ""
    @State private var banInput = ""
    @FocusState private var isDislikeFocused: Bool
    @FocusState private var isBanFocused: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 20) {
                Text("Food Preferences")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("What are your likes and dislikes?")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            VStack(spacing: 25) {
                // Dislikes section
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Prefer to avoid", systemImage: "hand.raised")
                            .foregroundColor(.white)
                            .font(.headline)
                        Text("Foods you don't love but can tolerate occasionally")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    HStack {
                        ZStack(alignment: .leading) {
                            if dislikeInput.isEmpty {
                                Text("e.g., tomatoes, mushrooms")
                                    .foregroundColor(.black.opacity(0.4))
                                    .padding(.horizontal, 13)
                            }
                            TextField("", text: $dislikeInput)
                                .textFieldStyle(.plain)
                                .foregroundColor(.black)
                                .tint(.orange)
                                .padding()
                                .background(Color.white.opacity(0.95))
                                .cornerRadius(12)
                                .focused($isDislikeFocused)
                        }
                        
                        Button(action: {
                            if !dislikeInput.isEmpty {
                                userProfile.avoidIngredients.append(dislikeInput)
                                dislikeInput = ""
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Show added items
                    if !userProfile.avoidIngredients.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(userProfile.avoidIngredients, id: \.self) { item in
                                    HStack(spacing: 6) {
                                        Text(item)
                                        Button(action: {
                                            userProfile.avoidIngredients.removeAll { $0 == item }
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.caption)
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.yellow.opacity(0.3))
                                    .cornerRadius(20)
                                }
                            }
                        }
                    }
                }
                
                // Bans section (Allergies)
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Never include", systemImage: "xmark.octagon.fill")
                            .foregroundColor(.white)
                            .font(.headline)
                        Text("Allergies or foods you absolutely cannot eat")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    HStack {
                        ZStack(alignment: .leading) {
                            if banInput.isEmpty {
                                Text("e.g., shellfish, peanuts")
                                    .foregroundColor(.black.opacity(0.4))
                                    .padding(.horizontal, 13)
                            }
                            TextField("", text: $banInput)
                                .textFieldStyle(.plain)
                                .foregroundColor(.black)
                                .tint(.orange)
                                .padding()
                                .background(Color.white.opacity(0.95))
                                .cornerRadius(12)
                                .focused($isBanFocused)
                        }
                        
                        Button(action: {
                            if !banInput.isEmpty {
                                userProfile.bannedIngredients.append(banInput)
                                banInput = ""
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Show added items
                    if !userProfile.bannedIngredients.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(userProfile.bannedIngredients, id: \.self) { item in
                                    HStack(spacing: 6) {
                                        Text(item)
                                        Button(action: {
                                            userProfile.bannedIngredients.removeAll { $0 == item }
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.caption)
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.red.opacity(0.4))
                                    .cornerRadius(20)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 40)
            
            Button(action: onNext) {
                HStack {
                    Text("Next")
                    Image(systemName: "arrow.right.circle.fill")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.black.opacity(0.2))
                .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .onTapGesture {
            isDislikeFocused = false
            isBanFocused = false
        }
    }
}

// MARK: - Group Setup Step
struct GroupSetupStep: View {
    let userProfile: UserProfile
    @Binding var currentGroup: Group?
    let onNext: () -> Void
    @State private var groupName = ""
    @State private var members: [GroupMember] = []
    @State private var showAddMember = false
    @FocusState private var isNameFocused: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 20) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white)
                
                Text("Create Your Group")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Add family, roommates, or friends")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            VStack(spacing: 16) {
                ZStack(alignment: .leading) {
                    if groupName.isEmpty {
                        Text("Group name (e.g., 'Colello Crew')")
                            .foregroundColor(.black.opacity(0.4))
                            .padding(.horizontal, 13)
                    }
                    TextField("", text: $groupName)
                        .textFieldStyle(.plain)
                        .foregroundColor(.black)
                        .tint(.orange)
                        .padding()
                        .background(Color.white.opacity(0.95))
                        .cornerRadius(12)
                        .focused($isNameFocused)
                }
                
                // Action buttons
                HStack(spacing: 12) {
                    Button(action: { showAddMember = true }) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                            Text("Add Member")
                        }
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                    }
                    
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "envelope")
                            Text("Send Invite")
                        }
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                    }
                }
                
                // Members list
                if !members.isEmpty {
                    ScrollView {
                        VStack(spacing: 8) {
                            // Current user (always included)
                            MemberRow(
                                name: "\(userProfile.name) (You)",
                                age: nil,
                                isAppUser: true,
                                onDelete: nil
                            )
                            
                            // Added members
                            ForEach(members) { member in
                                MemberRow(
                                    name: member.name,
                                    age: member.age,
                                    isAppUser: member.isAppUser,
                                    onDelete: {
                                        members.removeAll { $0.id == member.id }
                                    }
                                )
                            }
                        }
                    }
                    .frame(maxHeight: 200)
                }
                
                Button(action: {
                    var allMembers = members
                    allMembers.insert(GroupMember(
                        name: userProfile.name,
                        isAppUser: true,
                        restrictions: userProfile.restrictions,
                        avoidIngredients: userProfile.avoidIngredients,
                        bannedIngredients: userProfile.bannedIngredients
                    ), at: 0)
                    
                    currentGroup = Group(
                        name: groupName.isEmpty ? "\(userProfile.name)'s Group" : groupName,
                        members: allMembers
                    )
                    onNext()
                }) {
                    HStack {
                        Text(members.isEmpty && groupName.isEmpty ? "Skip for now" : "Complete Setup")
                        Image(systemName: "checkmark.circle.fill")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.3))
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .onTapGesture {
            isNameFocused = false
        }
        .sheet(isPresented: $showAddMember) {
            AddMemberSheet(members: $members)
        }
    }
}

// MARK: - Member Row
struct MemberRow: View {
    let name: String
    let age: Int?
    let isAppUser: Bool
    let onDelete: (() -> Void)?
    
    var body: some View {
        HStack {
            Image(systemName: isAppUser ? "person.fill.checkmark" : "person.fill")
                .foregroundColor(.white.opacity(0.7))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .foregroundColor(.white)
                if let age = age {
                    Text("\(age) years old")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            Spacer()
            
            if let onDelete = onDelete {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
        .padding()
        .background(Color.white.opacity(onDelete == nil ? 0.15 : 0.1))
        .cornerRadius(8)
    }
}

// MARK: - Add Member Sheet
struct AddMemberSheet: View {
    @Binding var members: [GroupMember]
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var age = ""
    @State private var selectedRestrictions: Set<String> = []
    @State private var avoidIngredients: [String] = []
    @State private var bannedIngredients: [String] = []
    @State private var avoidInput = ""
    @State private var banInput = ""
    @FocusState private var isAvoidFocused: Bool
    @FocusState private var isBanFocused: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 1.0, green: 0.647, blue: 0),
                        Color(red: 1.0, green: 0.42, blue: 0.208)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        ZStack(alignment: .leading) {
                            if name.isEmpty {
                                Text("Name")
                                    .foregroundColor(.black.opacity(0.4))
                                    .padding(.horizontal, 13)
                            }
                            TextField("", text: $name)
                                .textFieldStyle(.plain)
                                .foregroundColor(.black)
                                .tint(.orange)
                                .padding()
                                .background(Color.white.opacity(0.95))
                                .cornerRadius(12)
                        }
                        
                        ZStack(alignment: .leading) {
                            if age.isEmpty {
                                Text("Age (optional)")
                                    .foregroundColor(.black.opacity(0.4))
                                    .padding(.horizontal, 13)
                            }
                            TextField("", text: $age)
                                .textFieldStyle(.plain)
                                .foregroundColor(.black)
                                .tint(.orange)
                                .keyboardType(.numberPad)
                                .padding()
                                .background(Color.white.opacity(0.95))
                                .cornerRadius(12)
                        }
                        
                        // Dietary restrictions section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Dietary Restrictions")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            ForEach([("vegetarian", "🥗 Vegetarian"),
                                    ("vegan", "🌱 Vegan"),
                                    ("gluten-free", "🌾 Gluten Free"),
                                    ("dairy-free", "🥛 Dairy Free"),
                                    ("nut-free", "🥜 Nut Free")], id: \.0) { restriction in
                                Button(action: {
                                    if selectedRestrictions.contains(restriction.0) {
                                        selectedRestrictions.remove(restriction.0)
                                    } else {
                                        selectedRestrictions.insert(restriction.0)
                                    }
                                }) {
                                    HStack {
                                        Text(restriction.1)
                                        Spacer()
                                        if selectedRestrictions.contains(restriction.0) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.white)
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background(
                                        selectedRestrictions.contains(restriction.0) ?
                                        Color.white.opacity(0.25) : Color.white.opacity(0.1)
                                    )
                                    .cornerRadius(8)
                                }
                            }
                        }
                        
                        // Food preferences section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Food Preferences")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            // Dislikes (avoid)
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Prefer to avoid", systemImage: "hand.raised")
                                    .foregroundColor(.white.opacity(0.9))
                                    .font(.subheadline)
                                
                                HStack {
                                    ZStack(alignment: .leading) {
                                        if avoidInput.isEmpty {
                                            Text("e.g., tomatoes, mushrooms")
                                                .foregroundColor(.black.opacity(0.4))
                                                .padding(.horizontal, 13)
                                        }
                                        TextField("", text: $avoidInput)
                                            .textFieldStyle(.plain)
                                            .foregroundColor(.black)
                                            .tint(.orange)
                                            .padding()
                                            .background(Color.white.opacity(0.95))
                                            .cornerRadius(8)
                                            .focused($isAvoidFocused)
                                            .onSubmit {
                                                if !avoidInput.isEmpty {
                                                    avoidIngredients.append(avoidInput)
                                                    avoidInput = ""
                                                }
                                            }
                                    }
                                    
                                    Button(action: {
                                        if !avoidInput.isEmpty {
                                            avoidIngredients.append(avoidInput)
                                            avoidInput = ""
                                        }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                if !avoidIngredients.isEmpty {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack {
                                            ForEach(avoidIngredients, id: \.self) { item in
                                                HStack(spacing: 6) {
                                                    Text(item)
                                                    Button(action: {
                                                        avoidIngredients.removeAll { $0 == item }
                                                    }) {
                                                        Image(systemName: "xmark.circle.fill")
                                                            .font(.caption)
                                                    }
                                                }
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(Color.yellow.opacity(0.3))
                                                .cornerRadius(20)
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // Allergies/Bans
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Absolutely cannot eat", systemImage: "exclamationmark.triangle")
                                    .foregroundColor(.white.opacity(0.9))
                                    .font(.subheadline)
                                
                                HStack {
                                    ZStack(alignment: .leading) {
                                        if banInput.isEmpty {
                                            Text("e.g., peanuts, shellfish")
                                                .foregroundColor(.black.opacity(0.4))
                                                .padding(.horizontal, 13)
                                        }
                                        TextField("", text: $banInput)
                                            .textFieldStyle(.plain)
                                            .foregroundColor(.black)
                                            .tint(.orange)
                                            .padding()
                                            .background(Color.white.opacity(0.95))
                                            .cornerRadius(8)
                                            .focused($isBanFocused)
                                            .onSubmit {
                                                if !banInput.isEmpty {
                                                    bannedIngredients.append(banInput)
                                                    banInput = ""
                                                }
                                            }
                                    }
                                    
                                    Button(action: {
                                        if !banInput.isEmpty {
                                            bannedIngredients.append(banInput)
                                            banInput = ""
                                        }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                if !bannedIngredients.isEmpty {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack {
                                            ForEach(bannedIngredients, id: \.self) { item in
                                                HStack(spacing: 6) {
                                                    Text(item)
                                                    Button(action: {
                                                        bannedIngredients.removeAll { $0 == item }
                                                    }) {
                                                        Image(systemName: "xmark.circle.fill")
                                                            .font(.caption)
                                                    }
                                                }
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(Color.red.opacity(0.3))
                                                .cornerRadius(20)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        Button(action: {
                            let member = GroupMember(
                                name: name,
                                age: Int(age),
                                isAppUser: false,
                                restrictions: selectedRestrictions,
                                avoidIngredients: avoidIngredients,
                                bannedIngredients: bannedIngredients
                            )
                            members.append(member)
                            dismiss()
                        }) {
                            Text("Add Member")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(name.isEmpty ? Color.white.opacity(0.3) : Color.green.opacity(0.3))
                                .cornerRadius(12)
                        }
                        .disabled(name.isEmpty)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Family Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Home Screen
struct HomeScreen: View {
    let userProfile: UserProfile
    let currentGroup: Group?
    let onNewPlan: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            // Header
            VStack(spacing: 8) {
                Text("Hello, \(userProfile.name)!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                if let group = currentGroup {
                    Text(group.name)
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .padding(.top, 60)
            
            Spacer()
            
            // Main action buttons
            VStack(spacing: 20) {
                Button(action: onNewPlan) {
                    VStack(spacing: 12) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 50))
                        Text("Create Meal Plan")
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(20)
                }
                
                Button(action: {}) {
                    VStack(spacing: 12) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 50))
                        Text("Favorite Meals")
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(20)
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Group info
            if let group = currentGroup {
                VStack(spacing: 8) {
                    Text("\(group.members.count) members")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    HStack(spacing: -10) {
                        ForEach(0..<min(4, group.members.count), id: \.self) { index in
                            Circle()
                                .fill(Color.white.opacity(0.3))
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Text(String(group.members[index].name.prefix(1)))
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                )
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
    }
}

// MARK: - Create Plan Flow
struct CreatePlanFlow: View {
    let userProfile: UserProfile
    let currentGroup: Group?
    @Binding var planSettings: PlanSettings
    let onComplete: (MealPlan) -> Void
    let onBack: () -> Void
    
    @State private var step = "days"
    @State private var selectedMoods: [String] = []
    
    var body: some View {
        VStack {
            // Header
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text("Create Meal Plan")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Color.clear.frame(width: 30, height: 30)
            }
            .padding()
            .padding(.top, 40)
            
            switch step {
            case "days":
                DaysSelectionView(planSettings: $planSettings) {
                    step = "meals"
                }
            case "meals":
                MealTypeSelectionView(planSettings: $planSettings) {
                    step = "mood"
                }
            case "mood":
                MoodTagsView(planSettings: $planSettings) {
                    let plan = MealPlan(settings: planSettings)
                    onComplete(plan)
                }
            default:
                EmptyView()
            }
        }
    }
}

// MARK: - Days Selection View
struct DaysSelectionView: View {
    @Binding var planSettings: PlanSettings
    let onNext: () -> Void
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            VStack(spacing: 20) {
                Image(systemName: "calendar")
                    .font(.system(size: 80))
                    .foregroundColor(.white)
                
                Text("How many days?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 30) {
                // Days slider
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text("\(planSettings.days)")
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(.white)
                        Text("days")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.top, 20)
                    }
                    
                    Slider(value: Binding(
                        get: { Double(planSettings.days) },
                        set: { planSettings.days = Int($0) }
                    ), in: 3...7, step: 1)
                    .tint(.white)
                    
                    HStack {
                        Text("3")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                        Text("7")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal, 40)
                
                Button(action: onNext) {
                    HStack {
                        Text("Next")
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 40)
            }
            
            Spacer()
        }
    }
}

// MARK: - Meal Type Selection View
struct MealTypeSelectionView: View {
    @Binding var planSettings: PlanSettings
    let onNext: () -> Void
    
    let mealTypes = [
        ("breakfast", "Breakfast", "☀️", "Start your day right"),
        ("lunch", "Lunch", "🌤", "Midday fuel"),
        ("dinner", "Dinner", "🌙", "Evening meal"),
        ("snack", "Snacks", "🍿", "Between meals")
    ]
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 20) {
                Text("Which meals?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Select all you want to plan")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            VStack(spacing: 12) {
                ForEach(mealTypes, id: \.0) { meal in
                    Button(action: {
                        if planSettings.meals.contains(meal.0) {
                            planSettings.meals.remove(meal.0)
                        } else {
                            planSettings.meals.insert(meal.0)
                        }
                    }) {
                        HStack {
                            Text(meal.2)
                                .font(.largeTitle)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(meal.1)
                                    .font(.headline)
                                Text(meal.3)
                                    .font(.caption)
                                    .opacity(0.8)
                            }
                            
                            Spacer()
                            
                            if planSettings.meals.contains(meal.0) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                            }
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            planSettings.meals.contains(meal.0) ?
                            Color.white.opacity(0.25) : Color.white.opacity(0.1)
                        )
                        .cornerRadius(15)
                    }
                }
            }
            .padding(.horizontal, 40)
            
            Button(action: onNext) {
                HStack {
                    Text("Next")
                    Image(systemName: "arrow.right.circle.fill")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    planSettings.meals.isEmpty ?
                    Color.white.opacity(0.3) : Color.black.opacity(0.2)
                )
                .cornerRadius(12)
            }
            .disabled(planSettings.meals.isEmpty)
            .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

// MARK: - Mood Tags View
struct MoodTagsView: View {
    @Binding var planSettings: PlanSettings
    let onNext: () -> Void
    @State private var customTagInput = ""
    @FocusState private var isFocused: Bool
    
    let cuisineTags = [
        "🍕 Pizza", "🌮 Tacos", "🍔 Burgers", "🥗 Salads",
        "🍝 Italian", "🥘 Indian", "🍜 Chinese", "🍱 Japanese",
        "🌯 Mexican", "🍖 BBQ", "🥙 Mediterranean", "🍲 Thai"
    ]
    
    var body: some View {
        VStack(spacing: 30) {
            VStack(spacing: 20) {
                Image(systemName: "sparkles")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                
                Text("What are you craving?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Select cuisines or add specific dishes")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(.top, 20)
            
            // Custom dish input
            VStack(alignment: .leading, spacing: 8) {
                Text("Looking for something specific?")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                
                HStack {
                    ZStack(alignment: .leading) {
                        if customTagInput.isEmpty {
                            Text("e.g., eggplant parmesan")
                                .foregroundColor(.black.opacity(0.4))
                                .padding(.horizontal, 13)
                        }
                        TextField("", text: $customTagInput)
                            .textFieldStyle(.plain)
                            .foregroundColor(.black)
                            .tint(.orange)
                            .padding()
                            .background(Color.white.opacity(0.95))
                            .cornerRadius(12)
                            .focused($isFocused)
                            .onSubmit {
                                if !customTagInput.isEmpty {
                                    let emoji = generateFoodEmoji(for: customTagInput)
                                    planSettings.customTags.append("\(emoji) \(customTagInput)")
                                    customTagInput = ""
                                }
                            }
                    }
                    
                    Button(action: {
                        if !customTagInput.isEmpty {
                            let emoji = generateFoodEmoji(for: customTagInput)
                            planSettings.customTags.append("\(emoji) \(customTagInput)")
                            customTagInput = ""
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
                
                // Show all selected tags (both custom and cuisine)
                let allTags = planSettings.customTags + planSettings.moodTags
                if !allTags.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your selections:")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(allTags, id: \.self) { tag in
                                    HStack {
                                        Text(tag)
                                        Button(action: {
                                            planSettings.customTags.removeAll { $0 == tag }
                                            planSettings.moodTags.removeAll { $0 == tag }
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.caption)
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.purple.opacity(0.3))
                                    .cornerRadius(20)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 40)
            
            // Cuisine tags
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Popular cuisines")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 40)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(cuisineTags.filter { !planSettings.moodTags.contains($0) }, id: \.self) { tag in
                            Button(action: {
                                planSettings.moodTags.append(tag)
                            }) {
                                Text(tag)
                                    .font(.body)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 12)
                                    .background(Color.white.opacity(0.15))
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                }
            }
            
            Button(action: onNext) {
                HStack {
                    Text("Start Getting Suggestions")
                    Image(systemName: "arrow.right.circle.fill")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green.opacity(0.3))
                .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.bottom)
        }
        .onTapGesture {
            isFocused = false
        }
    }
}

// MARK: - Voting Flow
struct VotingFlow: View {
    @Binding var mealPlan: MealPlan?
    let currentGroup: Group?
    let userProfile: UserProfile
    let planSettings: PlanSettings
    let onComplete: () -> Void
    let onBack: () -> Void
    
    @State private var currentMealIndex = 0
    @State private var suggestedMeals: [Meal] = []
    @State private var votes: [String: [UUID: VoteType]] = [:] // mealId -> userId -> vote
    @State private var approvedMeals: [Meal] = []
    @State private var rejectedMealIds: Set<String> = []
    @State private var isLoadingMeals = false
    @State private var loadingError: String?
    
    // Generate initial meals based on settings
    var totalMealsNeeded: Int {
        planSettings.days * planSettings.meals.count
    }
    
    // Adapt meal names based on dietary restrictions
    func adaptMealForDiet(_ meal: Meal, restrictions: Set<String>) -> Meal {
        var adaptedMeal = meal
        var modifiedName = meal.name
        
        // Check for vegan/vegetarian restrictions
        let isVegan = restrictions.contains("vegan")
        let isVegetarian = restrictions.contains("vegetarian")
        
        if isVegan || isVegetarian {
            // Replace meat-based meals with plant-based versions
            if meal.name.lowercased().contains("chicken") {
                modifiedName = modifiedName.replacingOccurrences(of: "Chicken", with: "Plant-Based Chicken")
                modifiedName = modifiedName.replacingOccurrences(of: "chicken", with: "plant-based chicken")
            }
            if meal.name.lowercased().contains("beef") {
                modifiedName = modifiedName.replacingOccurrences(of: "Beef", with: "Plant-Based Beef")
                modifiedName = modifiedName.replacingOccurrences(of: "beef", with: "plant-based beef")
            }
            if meal.name.lowercased().contains("pork") || meal.name.lowercased().contains("bacon") {
                modifiedName = modifiedName.replacingOccurrences(of: "Pork", with: "Plant-Based")
                modifiedName = modifiedName.replacingOccurrences(of: "Bacon", with: "Tempeh Bacon")
            }
            if meal.name.lowercased().contains("steak") {
                modifiedName = modifiedName.replacingOccurrences(of: "Steak", with: "Plant-Based Steak")
            }
            if meal.name.lowercased().contains("ribs") {
                modifiedName = "BBQ Jackfruit 'Ribs'"
            }
            if meal.name.lowercased().contains("fish") && isVegan {
                modifiedName = modifiedName.replacingOccurrences(of: "Fish", with: "Tofu")
            }
            if meal.name.lowercased().contains("gyros") {
                modifiedName = "Falafel Gyros"
            }
        }
        
        // Check for gluten-free
        if restrictions.contains("gluten-free") {
            if meal.name.lowercased().contains("pasta") {
                modifiedName = modifiedName.replacingOccurrences(of: "Pasta", with: "Gluten-Free Pasta")
            }
            if meal.name.lowercased().contains("pizza") {
                modifiedName = modifiedName + " (Gluten-Free Crust)"
            }
            if meal.name.lowercased().contains("bread") || meal.name.lowercased().contains("sandwich") {
                modifiedName = modifiedName + " (GF Bread)"
            }
        }
        
        // Check for dairy-free
        if restrictions.contains("dairy-free") || isVegan {
            if meal.name.lowercased().contains("cheese") || meal.name.lowercased().contains("parmesan") {
                modifiedName = modifiedName + " (Dairy-Free)"
            }
        }
        
        adaptedMeal.name = modifiedName
        return adaptedMeal
    }
    
    // Base meal suggestions (will be adapted based on diet)
    let baseMealSuggestions = [
        Meal(name: "Chicken Parmesan", emoji: "🍗", tags: ["Italian", "Comfort"], matchScore: 0.9),
        Meal(name: "Beef Tacos", emoji: "🌮", tags: ["Mexican", "Quick"], matchScore: 0.85),
        Meal(name: "Pad Thai", emoji: "🍜", tags: ["Thai", "Noodles"], matchScore: 0.8),
        Meal(name: "Caesar Salad", emoji: "🥗", tags: ["Healthy", "Light"], matchScore: 0.75),
        Meal(name: "BBQ Ribs", emoji: "🍖", tags: ["BBQ", "American"], matchScore: 0.7),
        Meal(name: "Vegetable Sushi Rolls", emoji: "🍱", tags: ["Japanese", "Light"], matchScore: 0.88),
        Meal(name: "Margherita Pizza", emoji: "🍕", tags: ["Italian", "Pizza"], matchScore: 0.92),
        Meal(name: "Chickpea Curry", emoji: "🍛", tags: ["Indian", "Spicy"], matchScore: 0.78),
        Meal(name: "Greek Gyros", emoji: "🥙", tags: ["Mediterranean", "Greek"], matchScore: 0.76),
        Meal(name: "Fish & Chips", emoji: "🐟", tags: ["British", "Seafood"], matchScore: 0.72),
        Meal(name: "Miso Ramen", emoji: "🍜", tags: ["Japanese", "Soup"], matchScore: 0.84),
        Meal(name: "Burrito Bowl", emoji: "🌯", tags: ["Mexican", "Rice"], matchScore: 0.81),
        Meal(name: "Steak Frites", emoji: "🥩", tags: ["French", "Meat"], matchScore: 0.87),
        Meal(name: "Falafel Wrap", emoji: "🧆", tags: ["Mediterranean", "Vegetarian"], matchScore: 0.73),
        Meal(name: "Vegetable Pho", emoji: "🍲", tags: ["Vietnamese", "Soup"], matchScore: 0.79),
        Meal(name: "Mushroom Risotto", emoji: "🍄", tags: ["Italian", "Vegetarian"], matchScore: 0.82),
        Meal(name: "Thai Green Curry", emoji: "🥘", tags: ["Thai", "Spicy"], matchScore: 0.85),
        Meal(name: "Quinoa Buddha Bowl", emoji: "🥙", tags: ["Healthy", "Vegetarian"], matchScore: 0.77),
        Meal(name: "Eggplant Parmesan", emoji: "🍆", tags: ["Italian", "Vegetarian"], matchScore: 0.83),
        Meal(name: "Lentil Soup", emoji: "🍲", tags: ["Healthy", "Vegetarian"], matchScore: 0.71)
    ]
    
    var currentMeal: Meal? {
        guard currentMealIndex < suggestedMeals.count else { return nil }
        return suggestedMeals[currentMealIndex]
    }
    
    var votingMembers: [GroupMember] {
        // Only members 13+ can vote
        currentGroup?.members.filter { member in
            if let age = member.age {
                return age >= 13
            }
            return true // App users assumed to be 13+
        } ?? []
    }
    
    var voteStatus: String {
        guard let meal = currentMeal else { return "none" }
        let mealVotes = votes[meal.name] ?? [:]
        
        // Check if all voting members have voted
        let allVoted = votingMembers.allSatisfy { member in
            mealVotes[member.id] != nil
        }
        
        if !allVoted { return "voting" }
        
        // Count vote types
        let upVotes = mealVotes.values.filter { $0 == .thumbsUp }.count
        let downVotes = mealVotes.values.filter { $0 == .thumbsDown }.count
        let neutralVotes = mealVotes.values.filter { $0 == .neutral }.count
        
        // Voting logic:
        // - If anyone votes no, it's rejected
        // - If all vote neutral, it's approved (no strong opinions)
        // - Otherwise if there are any yes votes, it's approved
        if downVotes > 0 {
            return "rejected"
        } else if upVotes > 0 || neutralVotes == votingMembers.count {
            return "approved"
        } else {
            return "voting" // Shouldn't happen but safe fallback
        }
    }
    
    var body: some View {
        VStack {
            // Header
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text("Vote on Meals")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Color.clear.frame(width: 30, height: 30)
            }
            .padding()
            .padding(.top, 40)
            
            // Progress indicator
            VStack(spacing: 4) {
                Text("Meal \(currentMealIndex + 1) of \(totalMealsNeeded)")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                
                HStack(spacing: 4) {
                    Text("\(approvedMeals.count) approved")
                        .font(.caption2)
                        .foregroundColor(.green)
                    Text("•")
                        .foregroundColor(.white.opacity(0.5))
                    Text("\(rejectedMealIds.count) rejected")
                        .font(.caption2)
                        .foregroundColor(.red)
                    Text("•")
                        .foregroundColor(.white.opacity(0.5))
                    Text("\(totalMealsNeeded - currentMealIndex - 1) remaining")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(.bottom, 20)
            
            if isLoadingMeals {
                // Loading state
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    
                    Text("AI is creating personalized meal suggestions...")
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("Considering all dietary restrictions and preferences")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                Spacer()
            } else if let meal = currentMeal {
                ScrollView {
                    VStack(spacing: 20) {
                        // Meal card
                        VStack(spacing: 16) {
                            Text(meal.emoji)
                                .font(.system(size: 80))
                            
                            Text(meal.name)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            // Tags
                            HStack {
                                ForEach(meal.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.white.opacity(0.2))
                                        .cornerRadius(15)
                                }
                            }
                            
                            // Match score
                            VStack(spacing: 8) {
                                HStack(spacing: 2) {
                                    ForEach(0..<5) { i in
                                        Image(systemName: "star.fill")
                                            .font(.caption)
                                            .foregroundColor(i < Int(meal.matchScore * 5) ? .yellow : .white.opacity(0.3))
                                    }
                                }
                                Text("\(Int(meal.matchScore * 100))% match")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.7))
                                
                                if meal.matchScore > 0.8 {
                                    Text("✨ Excellent match!")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                } else if meal.matchScore >= 0.6 {
                                    Text("👍 Good match")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                } else {
                                    Text("🍽️ General suggestion")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(20)
                        
                        // Voting info
                        VStack(spacing: 4) {
                            Text("Each person votes 👍, 👎, or 🤷 • One thumbs down = new suggestion")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                                .multilineTextAlignment(.center)
                            
                            // Show if there are children being considered
                            let childrenCount = (currentGroup?.members ?? []).filter { member in
                                if let age = member.age {
                                    return age < 13
                                }
                                return false
                            }.count
                            
                            if childrenCount > 0 {
                                Text("Considering preferences for \(childrenCount) child\(childrenCount == 1 ? "" : "ren") under 13")
                                    .font(.caption2)
                                    .foregroundColor(.blue.opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Member voting (only show voting members)
                        VStack(spacing: 12) {
                            ForEach(votingMembers, id: \.id) { member in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(member.name)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        if let age = member.age {
                                            Text("\(age) years old")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.6))
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    HStack(spacing: 8) {
                                        Button(action: { handleVote(member.id, .thumbsUp) }) {
                                            Image(systemName: "hand.thumbsup.fill")
                                                .font(.title3)
                                                .foregroundColor(.white)
                                                .frame(width: 44, height: 44)
                                                .background(
                                                    votes[meal.name]?[member.id] == .thumbsUp ?
                                                    Color.green : Color.white.opacity(0.2)
                                                )
                                                .clipShape(Circle())
                                        }
                                        
                                        Button(action: { handleVote(member.id, .neutral) }) {
                                            Image(systemName: "minus.circle.fill")
                                                .font(.title3)
                                                .foregroundColor(.white)
                                                .frame(width: 44, height: 44)
                                                .background(
                                                    votes[meal.name]?[member.id] == .neutral ?
                                                    Color.gray : Color.white.opacity(0.2)
                                                )
                                                .clipShape(Circle())
                                        }
                                        
                                        Button(action: { handleVote(member.id, .thumbsDown) }) {
                                            Image(systemName: "hand.thumbsdown.fill")
                                                .font(.title3)
                                                .foregroundColor(.white)
                                                .frame(width: 44, height: 44)
                                                .background(
                                                    votes[meal.name]?[member.id] == .thumbsDown ?
                                                    Color.red : Color.white.opacity(0.2)
                                                )
                                                .clipShape(Circle())
                                        }
                                    }
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Vote status
                        if voteStatus == "approved" {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Approved! Added to meal plan.")
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.green.opacity(0.3))
                            .cornerRadius(12)
                            .padding(.horizontal)
                            
                            Button(action: moveToNextMeal) {
                                HStack {
                                    Text("Next Meal")
                                    Image(systemName: "arrow.right.circle.fill")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.black.opacity(0.2))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        } else if voteStatus == "rejected" {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red)
                                    Text("Rejected. Finding alternative...")
                                        .fontWeight(.medium)
                                }
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.red.opacity(0.3))
                                .cornerRadius(12)
                                
                                Button(action: replaceRejectedMeal) {
                                    Text("Get New Suggestion")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue.opacity(0.3))
                                        .cornerRadius(12)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            } else {
                // All meals voted on
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                    
                    Text("All meals selected!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("\(approvedMeals.count) meals approved")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Button(action: {
                        mealPlan = MealPlan(settings: planSettings)
                        mealPlan?.meals = approvedMeals
                        onComplete()
                    }) {
                        HStack {
                            Text("View Schedule")
                            Image(systemName: "calendar")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green.opacity(0.3))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                }
                .padding()
            }
        }
        .onAppear {
            generateInitialMeals()
        }
    }
    
    private func generateInitialMeals() {
        isLoadingMeals = true
        loadingError = nil
        
        // Combine all group members' dietary restrictions
        var allRestrictions = userProfile.restrictions
        var allAvoidIngredients = userProfile.avoidIngredients
        var allBannedIngredients = userProfile.bannedIngredients
        
        // Add restrictions from all group members
        if let group = currentGroup {
            for member in group.members {
                allRestrictions = allRestrictions.union(member.restrictions)
                allAvoidIngredients.append(contentsOf: member.avoidIngredients)
                allBannedIngredients.append(contentsOf: member.bannedIngredients)
            }
        }
        
        // Check if there are children
        let hasChildren = currentGroup?.members.contains { member in
            if let age = member.age {
                return age < 13
            }
            return false
        } ?? false
        
        // Prepare request for Groq
        let request = GroqService.MealSuggestionRequest(
            restrictions: allRestrictions,
            preferences: planSettings.customTags,
            avoidIngredients: allAvoidIngredients,
            bannedIngredients: allBannedIngredients,
            moodTags: planSettings.moodTags,
            numberOfMeals: totalMealsNeeded + 10, // Get extra for replacements
            excludedMeals: [],
            groupSize: (currentGroup?.members.count ?? 1) + 1, // +1 for main user
            hasChildren: hasChildren
        )
        
        // Try to get AI suggestions
        Task {
            do {
                let aiMeals = try await GroqService.shared.generateMealSuggestions(request: request)
                
                await MainActor.run {
                    if !aiMeals.isEmpty {
                        suggestedMeals = Array(aiMeals.prefix(totalMealsNeeded))
                    } else {
                        // Fallback to local suggestions
                        generateFallbackMeals()
                    }
                    isLoadingMeals = false
                }
            } catch {
                await MainActor.run {
                    print("Groq API error: \(error.localizedDescription)")
                    // Fallback to local suggestions
                    generateFallbackMeals()
                    isLoadingMeals = false
                }
            }
        }
    }
    
    private func generateFallbackMeals() {
        // Use the existing local meal generation logic
        var allRestrictions = userProfile.restrictions
        var allBannedIngredients = userProfile.bannedIngredients
        
        if let group = currentGroup {
            for member in group.members {
                allRestrictions = allRestrictions.union(member.restrictions)
                allBannedIngredients.append(contentsOf: member.bannedIngredients)
            }
        }
        
        var availableMeals: [Meal] = []
        
        for baseMeal in baseMealSuggestions {
            var shouldSkip = false
            for banned in allBannedIngredients {
                if baseMeal.name.lowercased().contains(banned.lowercased()) {
                    shouldSkip = true
                    break
                }
            }
            
            if !shouldSkip {
                let adaptedMeal = adaptMealForDiet(baseMeal, restrictions: allRestrictions)
                var matchScore = 0.5
                
                for tag in planSettings.moodTags {
                    let cleanTag = tag.replacingOccurrences(of: #"^[^\s]+ "#, with: "", options: .regularExpression)
                    if adaptedMeal.name.lowercased().contains(cleanTag.lowercased()) ||
                       adaptedMeal.tags.contains(where: { $0.lowercased().contains(cleanTag.lowercased()) }) {
                        matchScore += 0.2
                    }
                }
                
                var scoredMeal = adaptedMeal
                scoredMeal.matchScore = min(matchScore, 1.0)
                availableMeals.append(scoredMeal)
            }
        }
        
        availableMeals.sort { $0.matchScore > $1.matchScore }
        
        var meals: [Meal] = []
        for i in 0..<min(totalMealsNeeded, availableMeals.count) {
            meals.append(availableMeals[i])
        }
        
        suggestedMeals = meals
    }
    
    private func handleVote(_ userId: UUID, _ vote: VoteType) {
        guard let meal = currentMeal else { return }
        
        // Only accept votes from eligible members
        guard votingMembers.contains(where: { $0.id == userId }) else { return }
        
        if votes[meal.name] == nil {
            votes[meal.name] = [:]
        }
        votes[meal.name]?[userId] = vote
    }
    
    private func moveToNextMeal() {
        if let meal = currentMeal {
            approvedMeals.append(meal)
        }
        currentMealIndex += 1
    }
    
    private func replaceRejectedMeal() {
        guard let meal = currentMeal else { return }
        rejectedMealIds.insert(meal.name)
        
        // Combine all dietary restrictions
        var allRestrictions = userProfile.restrictions
        var allAvoidIngredients = userProfile.avoidIngredients
        var allBannedIngredients = userProfile.bannedIngredients
        
        if let group = currentGroup {
            for member in group.members {
                allRestrictions = allRestrictions.union(member.restrictions)
                allAvoidIngredients.append(contentsOf: member.avoidIngredients)
                allBannedIngredients.append(contentsOf: member.bannedIngredients)
            }
        }
        
        // Check if there are children
        let hasChildren = currentGroup?.members.contains { member in
            if let age = member.age {
                return age < 13
            }
            return false
        } ?? false
        
        // Prepare list of already used/rejected meals
        var excludedMeals = Array(rejectedMealIds)
        excludedMeals.append(contentsOf: suggestedMeals.map { $0.name })
        excludedMeals.append(contentsOf: approvedMeals.map { $0.name })
        
        // Try to get a replacement from Groq
        let request = GroqService.MealSuggestionRequest(
            restrictions: allRestrictions,
            preferences: planSettings.customTags,
            avoidIngredients: allAvoidIngredients,
            bannedIngredients: allBannedIngredients,
            moodTags: planSettings.moodTags,
            numberOfMeals: 3, // Get a few options
            excludedMeals: excludedMeals,
            groupSize: (currentGroup?.members.count ?? 1) + 1,
            hasChildren: hasChildren
        )
        
        Task {
            do {
                let replacements = try await GroqService.shared.generateMealSuggestions(request: request)
                
                await MainActor.run {
                    if let newMeal = replacements.first {
                        suggestedMeals[currentMealIndex] = newMeal
                        votes[meal.name] = nil // Clear votes for old meal
                    } else {
                        // Try fallback
                        findFallbackReplacement()
                    }
                }
            } catch {
                await MainActor.run {
                    // Use fallback
                    findFallbackReplacement()
                }
            }
        }
    }
    
    private func findFallbackReplacement() {
        guard let meal = currentMeal else { return }
        
        var allRestrictions = userProfile.restrictions
        if let group = currentGroup {
            for member in group.members {
                allRestrictions = allRestrictions.union(member.restrictions)
            }
        }
        
        // Find a replacement meal not already suggested or rejected
        for baseMeal in baseMealSuggestions {
            let adaptedMeal = adaptMealForDiet(baseMeal, restrictions: allRestrictions)
            
            if !suggestedMeals.contains(where: { $0.name == adaptedMeal.name }) &&
               !rejectedMealIds.contains(adaptedMeal.name) &&
               !approvedMeals.contains(where: { $0.name == adaptedMeal.name }) {
                suggestedMeals[currentMealIndex] = adaptedMeal
                votes[meal.name] = nil // Clear votes for old meal
                return
            }
        }
        
        // No replacement found, move to next
        currentMealIndex += 1
    }
    
}

// MARK: - Schedule View
struct ScheduleView: View {
    let mealPlan: MealPlan?
    let onGenerateList: () -> Void
    let onBack: () -> Void
    
    // Calculate which meal goes in which slot
    func getMeal(for day: Int, mealType: String) -> Meal? {
        guard let plan = mealPlan else { return nil }
        let mealsPerDay = plan.settings.meals.count
        let mealTypeIndex = Array(plan.settings.meals).sorted().firstIndex(of: mealType) ?? 0
        let overallIndex = (day * mealsPerDay) + mealTypeIndex
        
        guard overallIndex < plan.meals.count else { return nil }
        return plan.meals[overallIndex]
    }
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text("Your Meal Plan")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: onGenerateList) {
                    Image(systemName: "cart.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            .padding()
            .padding(.top, 40)
            
            if let plan = mealPlan, !plan.meals.isEmpty {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(0..<plan.settings.days, id: \.self) { day in
                            VStack(spacing: 8) {
                                HStack {
                                    Text(dayName(for: day))
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    Text(dayDate(for: day))
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Spacer()
                                }
                                
                                ForEach(Array(plan.settings.meals).sorted(), id: \.self) { mealType in
                                    HStack {
                                        Image(systemName: mealIcon(for: mealType))
                                            .foregroundColor(.white.opacity(0.7))
                                        
                                        Text(mealType.capitalized)
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.7))
                                            .frame(width: 60, alignment: .leading)
                                        
                                        Spacer()
                                        
                                        if let meal = getMeal(for: day, mealType: mealType) {
                                            Text(meal.emoji)
                                                .font(.title2)
                                            
                                            Text(meal.name)
                                                .foregroundColor(.white)
                                                .lineLimit(1)
                                        } else {
                                            Text("No meal selected")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.5))
                                        }
                                    }
                                    .padding(.vertical, 8)
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            } else {
                // Empty state
                VStack(spacing: 20) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text("No meals scheduled yet")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("Create a meal plan to see your schedule")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding()
                
                Spacer()
            }
        }
    }
    
    private func dayName(for index: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        let date = Calendar.current.date(byAdding: .day, value: index, to: Date()) ?? Date()
        return formatter.string(from: date)
    }
    
    private func dayDate(for index: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let date = Calendar.current.date(byAdding: .day, value: index, to: Date()) ?? Date()
        return formatter.string(from: date)
    }
    
    private func mealIcon(for mealType: String) -> String {
        switch mealType.lowercased() {
        case "breakfast": return "sun.max.fill"
        case "lunch": return "sun.min.fill"
        case "dinner": return "moon.fill"
        case "snack": return "leaf.fill"
        default: return "fork.knife"
        }
    }
}

// MARK: - Shopping List View
struct ShoppingListView: View {
    let mealPlan: MealPlan?
    let onBack: () -> Void
    
    @State private var checkedItems: Set<String> = []
    let items = [
        "Pasta", "Tomato Sauce", "Ground Beef", "Onions",
        "Garlic", "Olive Oil", "Parmesan", "Basil",
        "Chicken Breast", "Rice", "Bell Peppers", "Soy Sauce"
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text("Shopping List")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            .padding()
            .padding(.top, 40)
            
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(items, id: \.self) { item in
                        HStack {
                            Button(action: {
                                if checkedItems.contains(item) {
                                    checkedItems.remove(item)
                                } else {
                                    checkedItems.insert(item)
                                }
                            }) {
                                Image(systemName: checkedItems.contains(item) ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundColor(checkedItems.contains(item) ? .green : .white)
                            }
                            
                            Text(item)
                                .font(.body)
                                .foregroundColor(.white)
                                .strikethrough(checkedItems.contains(item))
                                .opacity(checkedItems.contains(item) ? 0.6 : 1)
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            
            // Progress
            VStack(spacing: 8) {
                Text("\(checkedItems.count) of \(items.count) items")
                    .font(.headline)
                    .foregroundColor(.white)
                
                ProgressView(value: Double(checkedItems.count), total: Double(items.count))
                    .tint(.green)
                    .scaleEffect(y: 2)
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .padding()
        }
    }
}