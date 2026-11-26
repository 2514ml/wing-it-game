import Foundation
import StoreKit

@MainActor
final class StoreManager: ObservableObject {
    @Published private(set) var products: [Product] = []
    // Replace with product identifiers created in App Store Connect.
    private let productIDs: Set<String> = [
        "uk.yourcompany.wingit.removeads",
        "uk.yourcompany.wingit.stars500"
    ]

    func loadProducts() async {
        do {
            products = try await Product.products(for: productIDs)
        } catch {
            print("StoreKit product load failed: \(error)")
        }
    }

    func purchase(_ product: Product) async throws -> Transaction? {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                await transaction.finish()
                return transaction
            case .unverified:
                return nil
            }
        case .pending, .userCancelled:
            return nil
        @unknown default:
            return nil
        }
    }
}
