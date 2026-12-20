import SwiftUI

struct ContentView: View {
    private let leds = LedManager.shared

    @State private var isSearching = false
    @State private var isAddingGroup = false

    var body: some View {
        NavigationStack {
            List {
                if !leds.pending.isEmpty {
                    Section("Novas fitas encontradas") {
                        ForEach(leds.pending) { strip in
                            PendingStripRow(strip: strip)
                                .themedCard()
                        }
                    }
                }

                if !leds.groups.isEmpty {
                    Section("Grupo") {
                        ForEach(leds.groups) { group in
                            NavigationLink(value: LedTarget.group(group.id)) {
                                HStack {
                                    Text(group.name)
                                    Text("(\(group.memberIDs.count) dispositivo(s))").foregroundStyle(.secondary)
                                    Spacer()
                                    PowerButton(isOn: group.settings.isOn) {
                                        leds.togglePower(.group(group.id))
                                    }
                                }
                                .padding(.vertical, 8)
                            }
                            .themedCard()
                        }
                        .onDelete { offsets in
                            offsets.map { leds.groups[$0].id }.forEach(leds.deleteGroup)
                        }
                    }
                }

                Section("RGB 3 Canais") {
                    ForEach(leds.strips) { strip in
                        NavigationLink(value: LedTarget.strip(strip.id)) {
                            StripRow(strip: strip)
                                .padding(.vertical, 8)
                        }
                        .themedCard()
                    }
                    .onDelete { offsets in
                        offsets.map { leds.strips[$0].id }.forEach(leds.removeStrip)
                    }
                    if leds.strips.isEmpty {
                        Text("Nenhuma fita adicionada").foregroundStyle(.secondary).themedCard()
                    }
                }

                Section { Text(leds.status).font(.footnote).foregroundStyle(.secondary) }
                    .listRowBackground(Color.clear)
            }
            .listRowSpacing(12)
            .themedScreen()
            .navigationTitle("Meus Dispositivos")
            .navigationDestination(for: LedTarget.self) { TargetDetailView(target: $0) }
            .toolbar {
                Menu {
                    Button("Adicionar Dispositivo", systemImage: "lightbulb") { isSearching = true }
                    Button("Adicionar Grupo", systemImage: "square.on.square") { isAddingGroup = true }
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $isSearching) { DeviceSearchView() }
            .sheet(isPresented: $isAddingGroup) { GroupFormView() }
        }
    }
}

#Preview {
    ContentView()
}
