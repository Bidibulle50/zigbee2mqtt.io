import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var engine: NoiseEngine
    @EnvironmentObject private var store: PremiumStore
    @State private var showPaywall = false

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(SoundType.allCases) { sound in
                            SoundCard(
                                sound: sound,
                                isActive: engine.current == sound,
                                isLocked: !sound.isFree && !store.isPremium
                            ) {
                                if sound.isFree || store.isPremium {
                                    engine.toggle(sound)
                                } else {
                                    showPaywall = true
                                }
                            }
                        }
                    }

                    controls
                }
                .padding()
            }
            .navigationTitle("Serein")
            .toolbar {
                if !store.isPremium {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showPaywall = true
                        } label: {
                            Label("Premium", systemImage: "sparkles")
                        }
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 18) {
            HStack {
                Image(systemName: "speaker.fill")
                    .foregroundStyle(.secondary)
                Slider(value: $engine.volume, in: 0...1)
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundStyle(.secondary)
            }

            HStack {
                if let remaining = engine.timerRemaining {
                    Label(formatted(remaining), systemImage: "timer")
                        .monospacedDigit()
                    Spacer()
                    Button("Annuler", role: .destructive) {
                        engine.cancelTimer()
                    }
                } else {
                    Menu {
                        ForEach([15, 30, 60, 120], id: \.self) { minutes in
                            Button("\(minutes) min") {
                                engine.startTimer(minutes: minutes)
                            }
                        }
                    } label: {
                        Label("Minuteur de sommeil", systemImage: "timer")
                    }
                    Spacer()
                }
            }

            if engine.isPlaying {
                Button {
                    engine.stop()
                } label: {
                    Label("Arrêter", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func formatted(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

struct SoundCard: View {
    let sound: SoundType
    let isActive: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: sound.symbol)
                        .font(.title2)
                    Spacer()
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                    } else if isActive {
                        Image(systemName: "waveform")
                            .symbolEffect(.variableColor.iterative, options: .repeating)
                            .foregroundStyle(.tint)
                    }
                }
                Text(sound.title)
                    .font(.headline)
                Text(sound.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isActive ? Color.accentColor.opacity(0.25) : Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(isActive ? Color.accentColor : .clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .opacity(isLocked ? 0.55 : 1)
    }
}

#Preview {
    ContentView()
        .environmentObject(NoiseEngine())
        .environmentObject(PremiumStore())
}
