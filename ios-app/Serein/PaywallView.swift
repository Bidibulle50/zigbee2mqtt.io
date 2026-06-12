import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var store: PremiumStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Image(systemName: "sparkles")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                    .padding(.top, 32)

                Text("Serein Premium")
                    .font(.largeTitle.bold())

                VStack(alignment: .leading, spacing: 14) {
                    benefit("speaker.wave.3.fill", "Tous les sons : brun, pluie, ventilateur, océan")
                    benefit("infinity", "Achat unique — pas d'abonnement")
                    benefit("iphone.and.arrow.forward", "Restaurable sur tous vos appareils")
                    benefit("hand.raised.fill", "Aucune pub, aucune collecte de données")
                }
                .padding(.horizontal)

                Spacer()

                Button {
                    Task {
                        await store.purchase()
                        if store.isPremium { dismiss() }
                    }
                } label: {
                    Group {
                        if store.purchaseInProgress {
                            ProgressView()
                        } else {
                            Text("Débloquer pour \(store.formattedPrice)")
                                .font(.headline)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .disabled(store.product == nil || store.purchaseInProgress)

                Button("Restaurer mes achats") {
                    Task {
                        await store.restorePurchases()
                        if store.isPremium { dismiss() }
                    }
                }
                .font(.subheadline)
                .padding(.bottom, 16)
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }

    private func benefit(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(.tint)
                .frame(width: 28)
            Text(text)
        }
    }
}

#Preview {
    PaywallView()
        .environmentObject(PremiumStore())
}
