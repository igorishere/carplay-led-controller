import SwiftUI

struct TargetDetailView: View {
    let target: LedTarget
    private let leds = LedManager.shared

    @State private var showsSliders = false
    @State private var isEditing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                colorCard
                BrightnessBar(value: settings.brightness) { leds.apply(LedChange(brightness: $0), to: target) }
                if !members.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Fitas do grupo").font(.subheadline).foregroundStyle(.secondary)
                        ForEach(members) { strip in
                            BrightnessBar(title: strip.name, value: leds.settings(for: strip.id).brightness) {
                                leds.apply(LedChange(brightness: $0), to: .strip(strip.id))
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .background(Theme.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            PowerButton(size: .large, isOn: settings.isOn) { leds.togglePower(target) }
                .padding(.bottom, 8)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Editar", systemImage: "pencil") { isEditing = true }
        }
        .sheet(isPresented: $isEditing) { editor }
    }

    private var settings: StripSettings { leds.settings(for: target) }

    private var colorCard: some View {
        VStack(spacing: 24) {
            HStack {
                Button {
                    showsSliders.toggle()
                } label: {
                    Image(systemName: showsSliders ? "circle.circle" : "slider.horizontal.3")
                        .frame(width: 40, height: 40)
                        .background(Theme.control, in: RoundedRectangle(cornerRadius: 8))
                }
                Text("R:\(settings.color.red) G:\(settings.color.green) B:\(settings.color.blue)")
                    .monospacedDigit()
                Spacer()
            }

            if showsSliders {
                RGBSliders(color: settings.color) { leds.choose($0, for: target, fromPalette: false) }
            } else {
                ColorWheel(color: settings.color) { leds.choose($0, for: target, fromPalette: false) }
                    .padding(.horizontal, 16)
            }

            HStack {
                ForEach(0..<LedManager.paletteLimit, id: \.self) { index in
                    paletteSlot(index)
                    if index < LedManager.paletteLimit - 1 { Spacer() }
                }
            }
        }
        .padding()
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
    }

    @ViewBuilder
    private func paletteSlot(_ index: Int) -> some View {
        let palette = leds.palette(for: target)
        if index < palette.count {
            let color = palette[index]
            Button {
                leds.choose(color, for: target, fromPalette: true)
            } label: {
                ColorSwatch(color: color, size: 44)
            }
            .buttonStyle(.plain)
        } else {
            Circle().strokeBorder(.secondary.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [4]))
                .frame(width: 44, height: 44)
        }
    }

    private var members: [KnownStrip] {
        guard case let .group(id) = target, let group = leds.group(id) else { return [] }
        return leds.strips.filter { group.memberIDs.contains($0.id) }
    }

    private var title: String {
        guard case let .strip(id) = target, !leds.isReady(id) else { return leds.name(for: target) }
        return leds.name(for: target) + " (Desconectado)"
    }

    @ViewBuilder
    private var editor: some View {
        switch target {
        case let .group(id): GroupFormView(group: leds.group(id))
        case let .strip(id): StripRenameView(strip: leds.strip(id))
        }
    }
}
