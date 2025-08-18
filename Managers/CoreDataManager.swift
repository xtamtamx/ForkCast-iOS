import CoreData
import SwiftUI

class CoreDataManager: ObservableObject {
    static let shared = CoreDataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "ForkCast")
        
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                print("Core Data failed to load: \(error), \(error.userInfo)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
    
    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    // MARK: - Save Context
    func save() {
        guard context.hasChanges else { return }
        
        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }
    
    // MARK: - Meal Operations
    func cacheMeal(_ meal: Meal) {
        let cachedMeal = CachedMeal(context: context)
        cachedMeal.id = meal.id
        cachedMeal.name = meal.name
        cachedMeal.details = meal.description
        cachedMeal.cuisine = meal.cuisine
        cachedMeal.cookTime = Int16(meal.cookTime)
        cachedMeal.difficulty = meal.difficulty
        cachedMeal.servings = Int16(meal.servings)
        cachedMeal.ingredients = meal.mainIngredients as NSArray
        cachedMeal.instructions = meal.instructions as NSArray
        cachedMeal.tags = meal.tags as NSArray
        cachedMeal.createdAt = meal.createdAt
        
        save()
    }
    
    func fetchCachedMeals() -> [Meal] {
        let request: NSFetchRequest<CachedMeal> = CachedMeal.fetchRequest()
        
        do {
            let cachedMeals = try context.fetch(request)
            return cachedMeals.compactMap { cached in
                guard let id = cached.id,
                      let name = cached.name,
                      let description = cached.details,
                      let cuisine = cached.cuisine,
                      let difficulty = cached.difficulty else { return nil }
                
                return Meal(
                    id: id,
                    name: name,
                    description: description,
                    cuisine: cuisine,
                    cookTime: Int(cached.cookTime),
                    difficulty: difficulty,
                    servings: Int(cached.servings),
                    mainIngredients: (cached.ingredients as? [String]) ?? [],
                    fullIngredients: [],
                    instructions: (cached.instructions as? [String]) ?? [],
                    nutritionInfo: nil,
                    imageUrl: nil,
                    tags: (cached.tags as? [String]) ?? [],
                    createdAt: cached.createdAt ?? Date()
                )
            }
        } catch {
            print("Failed to fetch cached meals: \(error)")
            return []
        }
    }
    
    // MARK: - Vote Operations
    func cacheVote(mealId: UUID, userId: UUID, vote: Vote) {
        let cachedVote = CachedVote(context: context)
        cachedVote.id = UUID()
        cachedVote.userId = userId
        cachedVote.vote = vote.rawValue
        cachedVote.createdAt = Date()
        
        // Find and link the meal if it exists
        let request: NSFetchRequest<CachedMeal> = CachedMeal.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", mealId as CVarArg)
        
        if let meal = try? context.fetch(request).first {
            cachedVote.meal = meal
        }
        
        save()
    }
    
    // MARK: - Shopping List Operations
    func cacheShoppingItem(_ item: ShoppingItem) {
        let cachedItem = CachedShoppingItem(context: context)
        cachedItem.id = item.id
        cachedItem.name = item.name
        cachedItem.category = item.category.rawValue
        cachedItem.quantity = item.quantity
        cachedItem.isChecked = item.isChecked
        
        save()
    }
    
    func fetchShoppingItems() -> [ShoppingItem] {
        let request: NSFetchRequest<CachedShoppingItem> = CachedShoppingItem.fetchRequest()
        
        do {
            let cachedItems = try context.fetch(request)
            return cachedItems.compactMap { cached in
                guard let id = cached.id,
                      let name = cached.name,
                      let categoryString = cached.category,
                      let category = ShoppingCategory(rawValue: categoryString) else { return nil }
                
                return ShoppingItem(
                    id: id,
                    name: name,
                    category: category,
                    quantity: cached.quantity,
                    isChecked: cached.isChecked
                )
            }
        } catch {
            print("Failed to fetch shopping items: \(error)")
            return []
        }
    }
    
    func updateShoppingItem(_ item: ShoppingItem) {
        let request: NSFetchRequest<CachedShoppingItem> = CachedShoppingItem.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", item.id as CVarArg)
        
        do {
            if let cachedItem = try context.fetch(request).first {
                cachedItem.isChecked = item.isChecked
                save()
            }
        } catch {
            print("Failed to update shopping item: \(error)")
        }
    }
    
    func deleteShoppingItem(_ item: ShoppingItem) {
        let request: NSFetchRequest<CachedShoppingItem> = CachedShoppingItem.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", item.id as CVarArg)
        
        do {
            if let cachedItem = try context.fetch(request).first {
                context.delete(cachedItem)
                save()
            }
        } catch {
            print("Failed to delete shopping item: \(error)")
        }
    }
    
    // MARK: - Preferences Operations
    func cachePreferences(userId: UUID, preferences: UserPreferences) {
        let request: NSFetchRequest<CachedPreference> = CachedPreference.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", userId as CVarArg)
        
        let cachedPref: CachedPreference
        if let existing = try? context.fetch(request).first {
            cachedPref = existing
        } else {
            cachedPref = CachedPreference(context: context)
            cachedPref.id = UUID()
            cachedPref.userId = userId
        }
        
        cachedPref.vegetarian = preferences.vegetarian
        cachedPref.vegan = preferences.vegan
        cachedPref.glutenFree = preferences.glutenFree
        cachedPref.dairyFree = preferences.dairyFree
        cachedPref.nutFree = preferences.nutFree
        cachedPref.maxCookTime = Int16(preferences.maxCookTime)
        cachedPref.skillLevel = preferences.skillLevel
        cachedPref.favoriteCuisines = preferences.favoriteCuisines as NSArray
        cachedPref.allergies = preferences.allergies as NSArray
        cachedPref.avoidIngredients = preferences.avoidIngredients
        
        save()
    }
    
    func fetchPreferences(for userId: UUID) -> UserPreferences? {
        let request: NSFetchRequest<CachedPreference> = CachedPreference.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", userId as CVarArg)
        
        guard let cached = try? context.fetch(request).first else { return nil }
        
        return UserPreferences(
            vegetarian: cached.vegetarian,
            vegan: cached.vegan,
            glutenFree: cached.glutenFree,
            dairyFree: cached.dairyFree,
            nutFree: cached.nutFree,
            maxCookTime: Int(cached.maxCookTime),
            skillLevel: cached.skillLevel ?? "intermediate",
            favoriteCuisines: (cached.favoriteCuisines as? [String]) ?? [],
            allergies: (cached.allergies as? [String]) ?? [],
            avoidIngredients: cached.avoidIngredients ?? ""
        )
    }
}

struct UserPreferences {
    var vegetarian: Bool
    var vegan: Bool
    var glutenFree: Bool
    var dairyFree: Bool
    var nutFree: Bool
    var maxCookTime: Int
    var skillLevel: String
    var favoriteCuisines: [String]
    var allergies: [String]
    var avoidIngredients: String
}