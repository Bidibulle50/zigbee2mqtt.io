import Foundation
import StoreKit

/// Gestion de l'achat unique « Serein Premium » avec StoreKit 2.
/// Un achat non consommable : payé une fois, restaurable, validé par Apple.
@MainActor
final class PremiumStore: ObservableObject {
    /// ⚠️ À faire correspondre exactement au produit créé dans App Store Connect.
    static let premiumProductID = "com.votreentreprise.serein.premium"

    @Published private(set) var isPremium = false
    @Published private(set) var product: Product?
    @Published private(set) var purchaseInProgress = false

    private var transactionListener: Task<Void, Never>?

    init() {
        transactionListener = Task { await listenForTransactions() }
        Task {
            await loadProduct()
            await refreshEntitlements()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    var formattedPrice: String {
        product?.displayPrice ?? "…"
    }

    func loadProduct() async {
        do {
            product = try await Product.products(for: [Self.premiumProductID]).first
        } catch {
            product = nil
        }
    }

    func purchase() async {
        guard let product, !purchaseInProgress else { return }
        purchaseInProgress = true
        defer { purchaseInProgress = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    isPremium = true
                    await transaction.finish()
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            // L'achat a échoué ; l'utilisateur peut réessayer.
        }
    }

    func restorePurchases() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    func refreshEntitlements() async {
        var owned = false
        for await entitlement in Transaction.currentEntitlements {
            if case .verified(let transaction) = entitlement,
               transaction.productID == Self.premiumProductID,
               transaction.revocationDate == nil {
                owned = true
            }
        }
        isPremium = owned
    }

    private func listenForTransactions() async {
        for await update in Transaction.updates {
            if case .verified(let transaction) = update {
                if transaction.productID == Self.premiumProductID {
                    isPremium = transaction.revocationDate == nil
                }
                await transaction.finish()
            }
        }
    }
}
