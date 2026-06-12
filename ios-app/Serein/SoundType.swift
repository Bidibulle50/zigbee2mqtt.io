import Foundation

/// Les sons disponibles. Tous sont générés mathématiquement sur l'appareil :
/// aucun fichier audio, aucun téléchargement, aucun serveur.
enum SoundType: String, CaseIterable, Identifiable {
    case white
    case pink
    case brown
    case rain
    case fan
    case ocean

    var id: String { rawValue }

    var title: String {
        switch self {
        case .white: return "Bruit blanc"
        case .pink: return "Bruit rose"
        case .brown: return "Bruit brun"
        case .rain: return "Pluie"
        case .fan: return "Ventilateur"
        case .ocean: return "Océan"
        }
    }

    var subtitle: String {
        switch self {
        case .white: return "Masque les bruits ambiants"
        case .pink: return "Plus doux, idéal sommeil"
        case .brown: return "Grave et profond"
        case .rain: return "Averse régulière"
        case .fan: return "Souffle constant"
        case .ocean: return "Vagues lentes"
        }
    }

    var symbol: String {
        switch self {
        case .white: return "waveform"
        case .pink: return "moon.zzz.fill"
        case .brown: return "speaker.wave.3.fill"
        case .rain: return "cloud.rain.fill"
        case .fan: return "fan.fill"
        case .ocean: return "water.waves"
        }
    }

    /// Bruit blanc et rose sont gratuits ; le reste est débloqué par l'achat unique.
    var isFree: Bool {
        self == .white || self == .pink
    }
}
