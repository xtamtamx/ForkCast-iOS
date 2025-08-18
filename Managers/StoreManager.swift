import StoreKit
import SwiftUI

@MainActor
class StoreManager: NSObject, ObservableObject {
    static let shared = StoreManager()
    
    @Published var products: [Product] = []
    @Published var purchasedProductIDs: Set<String> = []
    @Published var hasRemovedAds = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var updates: Task<Void, Never>?
    
    // Product IDs
    enum ProductID: String, CaseIterable {
        case removeAds = "com.forkcast.removeads"
        case tipSmall = "com.forkcast.tip.small"
        case tipMedium = "com.forkcast.tip.medium"
        case tipLarge = "com.forkcast.tip.large"
        
        var displayName: String {
            switch self {
            case .removeAds:
                return "Remove Ads Forever"
            case .tipSmall:
                return "Small Tip"
            case .tipMedium:
                return "Medium Tip"
            case .tipLarge:
                return "Large Tip"
            }
        }
        
        var description: String {
            switch self {
            case .removeAds:
                return "One-time purchase to remove all ads"
            case .tipSmall:
                return "Buy us a coffee"
            case .tipMedium:
                return "Buy us lunch"
            case .tipLarge:
                return "Buy us dinner"
            }
        }
    }
    
    override init() {
        super.init()
        
        // Start listening for transactions
        updates = Task {
            await listenForTransactions()
        }
        
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }
    
    deinit {
        updates?.cancel()
    }
    
    // MARK: - Load Products
    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let productIDs = ProductID.allCases.map { $0.rawValue }
            products = try await Product.products(for: productIDs)
            print("Loaded \(products.count) products")
        } catch {
            errorMessage = "Failed to load products: \(error.localizedDescription)"
            print("Product load error: \(error)")
        }
    }
    
    // MARK: - Purchase Product
    func purchase(_ product: Product) async throws -> Transaction? {
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            
            // Update purchased products
            await updatePurchasedProducts()
            
            // Finish the transaction
            await transaction.finish()
            
            return transaction
            
        case .userCancelled:
            return nil
            
        case .pending:
            // Transaction is pending (e.g., waiting for parental approval)
            return nil
            
        @unknown default:
            return nil
        }
    }
    
    func purchase(productID: ProductID) async {
        guard let product = products.first(where: { $0.id == productID.rawValue }) else {
            errorMessage = "Product not found"
            return
        }
        
        do {
            if let transaction = try await purchase(product) {
                print("Purchase successful: \(transaction.productID)")
                
                // Handle specific purchases
                if transaction.productID == ProductID.removeAds.rawValue {
                    hasRemovedAds = true
                    saveAdRemovalStatus(true)
                }
            }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
            print("Purchase error: \(error)")
        }
    }
    
    // MARK: - Restore Purchases
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            errorMessage = "Failed to restore purchases: \(error.localizedDescription)"
            print("Restore error: \(error)")
        }
    }
    
    // MARK: - Transaction Listening
    private func listenForTransactions() async {
        for await result in Transaction.updates {
            do {
                let transaction = try checkVerified(result)
                
                // Update purchased products
                await updatePurchasedProducts()
                
                // Finish the transaction
                await transaction.finish()
            } catch {
                print("Transaction failed verification: \(error)")
            }
        }
    }
    
    // MARK: - Update Purchased Products
    private func updatePurchasedProducts() async {
        var purchased: Set<String> = []
        
        // Check all current entitlements
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                purchased.insert(transaction.productID)
                
                // Check for ad removal
                if transaction.productID == ProductID.removeAds.rawValue {
                    hasRemovedAds = true
                    saveAdRemovalStatus(true)
                }
            } catch {
                print("Transaction verification failed: \(error)")
            }
        }
        
        purchasedProductIDs = purchased
    }
    
    // MARK: - Verification
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
    
    // MARK: - Ad Removal Status
    private func saveAdRemovalStatus(_ removed: Bool) {
        UserDefaults.standard.set(removed, forKey: "hasRemovedAds")
    }
    
    func loadAdRemovalStatus() {
        hasRemovedAds = UserDefaults.standard.bool(forKey: "hasRemovedAds")
    }
    
    // MARK: - Price Formatting
    func priceString(for product: Product) -> String {
        product.displayPrice
    }
}

// MARK: - Store Error
enum StoreError: Error {
    case failedVerification
    case productNotFound
}

// MARK: - Store View
struct StoreView: View {
    @StateObject private var store = StoreManager.shared
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text("Support ForkCast")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Remove ads and support development")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    if store.isLoading {
                        ProgressView()
                            .padding()
                    } else if store.products.isEmpty {
                        Text("Products not available")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        // Products
                        VStack(spacing: 12) {
                            ForEach(store.products, id: \.id) { product in
                                ProductRow(product: product) {
                                    Task {
                                        if let productID = StoreManager.ProductID(rawValue: product.id) {
                                            await store.purchase(productID: productID)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Restore button
                    Button(action: {
                        Task {
                            await store.restorePurchases()
                        }
                    }) {
                        Text("Restore Purchases")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    
                    if let error = store.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("Store")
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

struct ProductRow: View {
    let product: Product
    let action: () -> Void
    @StateObject private var store = StoreManager.shared
    
    private var productInfo: (name: String, description: String) {
        if let productID = StoreManager.ProductID(rawValue: product.id) {
            return (productID.displayName, productID.description)
        }
        return (product.displayName, product.description)
    }
    
    private var isPurchased: Bool {
        store.purchasedProductIDs.contains(product.id)
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(productInfo.name)
                            .font(.headline)
                        
                        if product.id == StoreManager.ProductID.removeAds.rawValue {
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
                    
                    Text(productInfo.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isPurchased {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else {
                    Text(product.displayPrice)
                        .font(.title3)
                        .fontWeight(.semibold)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(isPurchased)
    }
}

#Preview {
    StoreView()
}