import AVFoundation
import Combine

/// Moteur audio : génère le son en temps réel avec AVAudioEngine.
/// Aucun fichier audio embarqué, donc app très légère et aucun contenu à maintenir.
final class NoiseEngine: ObservableObject {
    @Published private(set) var current: SoundType?
    @Published var volume: Float = 0.7 {
        didSet { engine.mainMixerNode.outputVolume = volume }
    }
    /// Secondes restantes du minuteur de sommeil, nil si inactif.
    @Published private(set) var timerRemaining: Int?

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var sleepTimer: Timer?

    var isPlaying: Bool { current != nil }

    func toggle(_ type: SoundType) {
        if current == type {
            stop()
        } else {
            play(type)
        }
    }

    func play(_ type: SoundType) {
        stopSource()

        let format = engine.outputNode.outputFormat(forBus: 0)
        let node = makeSourceNode(for: type, sampleRate: format.sampleRate)
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode,
                       format: AVAudioFormat(standardFormatWithSampleRate: format.sampleRate, channels: 1))
        engine.mainMixerNode.outputVolume = volume

        do {
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            sourceNode = node
            current = type
        } catch {
            engine.detach(node)
            current = nil
        }
    }

    func stop() {
        stopSource()
        cancelTimer()
        current = nil
    }

    func startTimer(minutes: Int) {
        cancelTimer()
        timerRemaining = minutes * 60
        sleepTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let remaining = self.timerRemaining else { return }
            if remaining <= 1 {
                self.stop()
            } else {
                self.timerRemaining = remaining - 1
            }
        }
    }

    func cancelTimer() {
        sleepTimer?.invalidate()
        sleepTimer = nil
        timerRemaining = nil
    }

    private func stopSource() {
        if let node = sourceNode {
            engine.stop()
            engine.detach(node)
            sourceNode = nil
        }
    }

    // MARK: - Synthèse

    private func makeSourceNode(for type: SoundType, sampleRate: Double) -> AVAudioSourceNode {
        // Générateur pseudo-aléatoire rapide (xorshift64), sans allocation,
        // sûr pour le thread audio temps réel.
        var rngState: UInt64 = 0x9E3779B97F4A7C15

        func white() -> Double {
            rngState ^= rngState << 13
            rngState ^= rngState >> 7
            rngState ^= rngState << 17
            return Double(Int64(bitPattern: rngState)) / Double(Int64.max)
        }

        // États des filtres, capturés par la closure (un jeu d'états par lecture).
        var b0 = 0.0, b1 = 0.0, b2 = 0.0, b3 = 0.0, b4 = 0.0, b5 = 0.0, b6 = 0.0
        var brownState = 0.0
        var lowpass = 0.0
        var lfoPhase = 0.0
        let lfoIncrement = 2.0 * Double.pi * 0.12 / sampleRate // vagues ~8 s

        return AVAudioSourceNode { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let w = white()
                var sample: Double

                switch type {
                case .white:
                    sample = w * 0.30

                case .pink:
                    // Filtre de Paul Kellet : approximation du bruit rose.
                    b0 = 0.99886 * b0 + w * 0.0555179
                    b1 = 0.99332 * b1 + w * 0.0750759
                    b2 = 0.96900 * b2 + w * 0.1538520
                    b3 = 0.86650 * b3 + w * 0.3104856
                    b4 = 0.55000 * b4 + w * 0.5329522
                    b5 = -0.7616 * b5 - w * 0.0168980
                    sample = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362) * 0.06
                    b6 = w * 0.115926

                case .brown:
                    brownState = (brownState + 0.02 * w) / 1.02
                    sample = brownState * 1.2

                case .rain:
                    // Bruit blanc passé en passe-haut : crépitement d'averse.
                    lowpass += 0.15 * (w - lowpass)
                    sample = (w - lowpass) * 0.28

                case .fan:
                    // Bruit blanc fortement passé en passe-bas : souffle régulier.
                    lowpass += 0.04 * (w - lowpass)
                    sample = lowpass * 2.4

                case .ocean:
                    // Bruit brun modulé lentement en amplitude : vagues.
                    brownState = (brownState + 0.02 * w) / 1.02
                    lfoPhase += lfoIncrement
                    if lfoPhase > 2.0 * Double.pi { lfoPhase -= 2.0 * Double.pi }
                    let swell = 0.55 + 0.45 * sin(lfoPhase)
                    sample = brownState * 1.2 * swell
                }

                sample = max(-1.0, min(1.0, sample))
                for buffer in buffers {
                    let out = buffer.mData!.assumingMemoryBound(to: Float.self)
                    out[frame] = Float(sample)
                }
            }
            return noErr
        }
    }
}
