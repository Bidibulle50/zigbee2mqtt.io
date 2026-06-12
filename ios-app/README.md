# Serein — bruit blanc & sons pour dormir (iOS)

Application SwiftUI complète, prête à être assemblée dans Xcode et publiée sur l'App Store.

## ⚠️ À lire d'abord : attentes réalistes

Soyons honnêtes avant tout :

1. **Aucune application n'est « garantie rentable ».** Le code n'est que ~20 % du succès ; le reste, c'est la visibilité (mots-clés App Store, captures d'écran, avis, bouche-à-oreille). La majorité des apps du Store gagnent peu ou rien. Celle-ci est conçue pour maximiser vos chances (marché à demande permanente, coût de fonctionnement nul), mais le revenu dépendra de vos efforts de promotion.
2. **« Zéro maintenance » n'existe pas sur l'App Store**, même si cette app s'en approche au maximum :
   - Compte Apple Developer obligatoire : **99 $/an** (sinon l'app est retirée).
   - Apple exige périodiquement une recompilation avec le dernier SDK iOS (environ une fois par an, ~1 h de travail).
   - Vous devrez remplir les informations fiscales et bancaires dans App Store Connect et déclarer ces revenus.
3. **Ce que cette app élimine comme maintenance** : aucun serveur, aucune base de données, aucune API tierce, aucun SDK publicitaire, aucun contenu à renouveler. Les sons sont générés mathématiquement sur l'appareil. Une fois publiée, elle tourne seule.

## Le concept

App de **bruit blanc / sons d'ambiance** pour le sommeil, la concentration, les bébés et les acouphènes — un marché à demande constante et mondiale.

- 6 sons synthétisés en temps réel : bruit blanc, rose, brun, pluie, ventilateur, océan.
- Lecture en arrière-plan (écran verrouillé) + minuteur de sommeil (15/30/60/120 min).
- **Monétisation** : 2 sons gratuits, le reste débloqué par un **achat unique** (« Serein Premium », recommandé : 3,99 €–5,99 €). Pas d'abonnement à gérer, pas de pub, pas de collecte de données → fiche confidentialité App Store la plus simple possible (« Aucune donnée collectée »), ce qui est aussi un argument de vente.

## Prérequis

- Un **Mac** avec **Xcode 15+** (gratuit sur le Mac App Store).
- Un **compte Apple Developer** (99 $/an) : <https://developer.apple.com/programs/>
- iOS cible : 17.0 ou plus.

## Assembler le projet dans Xcode (≈ 10 minutes)

1. Xcode → **File → New → Project → iOS → App**.
   - Product Name : `Serein` — Interface : **SwiftUI** — Language : **Swift**.
   - Bundle Identifier : par ex. `com.votreentreprise.serein` (notez-le, il servira partout).
2. Supprimez le `ContentView.swift` généré par Xcode, puis **glissez les 5 fichiers** du dossier `Serein/` de ce dépôt dans le projet (cochez « Copy items if needed »).
3. Cible `Serein` → onglet **Signing & Capabilities** :
   - Sélectionnez votre Team.
   - **+ Capability → Background Modes** → cochez **Audio, AirPlay, and Picture in Picture** (indispensable pour jouer écran verrouillé).
   - **+ Capability → In-App Purchase**.
4. Dans `PremiumStore.swift`, remplacez `com.votreentreprise.serein.premium` par votre vrai identifiant de produit (étape suivante).
5. ⌘R : l'app se lance dans le simulateur.

### Tester l'achat sans App Store Connect

Xcode → **File → New → File → StoreKit Configuration File** (`Serein.storekit`) :
ajoutez un produit **Non-Consumable** avec l'ID exact de `PremiumStore.premiumProductID` et un prix.
Puis **Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration** → sélectionnez ce fichier.
L'achat fonctionne alors entièrement en local.

## Configurer la vente dans App Store Connect

1. <https://appstoreconnect.apple.com> → **Mes apps → +** → créez l'app avec votre bundle ID.
2. **Accords, taxes et opérations bancaires** : signez l'accord « Applications payantes » et renseignez RIB + informations fiscales (sans cela, aucun achat ne sera proposé).
3. Dans l'app → **Achats intégrés → +** → type **Non consommable** :
   - ID produit : exactement celui de `PremiumStore.premiumProductID`.
   - Prix conseillé : 3,99 € – 5,99 €. Ajoutez le nom localisé (« Serein Premium ») et une capture d'écran de la paywall pour la review.

## Publier

1. Préparez : icône 1024×1024, captures d'écran (simulateur ⌘S), texte de la fiche.
   - Mots-clés FR/EN : `bruit blanc, sommeil, dormir, bébé, concentration, acouphènes, white noise, sleep sounds, focus`.
2. **Confidentialité** : déclarez « Aucune donnée collectée » (c'est vrai : l'app ne fait aucun réseau). Une URL de politique de confidentialité est exigée — une simple page (GitHub Pages suffit) disant que l'app ne collecte rien.
3. Xcode → **Product → Archive → Distribute App → App Store Connect**.
4. Soumettez à la review (1–3 jours en général). Soumettez l'achat intégré **en même temps** que la première version de l'app.

## Maximiser les revenus (la partie qui compte vraiment)

- **L'ASO d'abord** : le titre et le champ mots-clés pèsent plus que tout. Visez `Serein : bruit blanc & sommeil`.
- Publiez la fiche en **anglais + français** minimum (l'anglais multiplie l'audience).
- Demandez un avis au bon moment (`SKStoreReviewController` après quelques utilisations — ajout facile plus tard).
- Prix : un achat unique 3,99 € convertit mieux qu'un abonnement pour ce type d'app et ne génère aucun support client lié à la facturation récurrente.
- Évolution possible si l'app décolle : mixage de plusieurs sons simultanés, widgets, Apple Watch — mais rien n'est nécessaire au lancement.

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| `Serein/SereinApp.swift` | Point d'entrée, session audio en mode lecture |
| `Serein/SoundType.swift` | Catalogue des 6 sons (gratuits / premium) |
| `Serein/NoiseEngine.swift` | Synthèse audio temps réel (AVAudioEngine), minuteur |
| `Serein/PremiumStore.swift` | Achat unique StoreKit 2 + restauration |
| `Serein/ContentView.swift` | Écran principal (grille de sons, volume, minuteur) |
| `Serein/PaywallView.swift` | Écran d'achat Premium |
