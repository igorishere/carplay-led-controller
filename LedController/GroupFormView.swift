import SwiftUI

struct GroupFormView: View {
    var group: StripGroup?
    private let leds = LedManager.shared

    @State private var name = ""
    @State private var memberIDs: Set<UUID> = []

    var body: some View {
        EditSheet(
            title: group == nil ? "Adicionar Grupo" : "Editar Grupo",
            canSave: !name.trimmed.isEmpty && !memberIDs.isEmpty,
            onSave: save
        ) {
            Section("Nome") {
                TextField("Ex.: Sala", text: $name)
            }
            Section("Fitas") {
                ForEach(leds.strips) { strip in
                    Toggle(strip.name, isOn: Binding(
                        get: { memberIDs.contains(strip.id) },
                        set: { isMember in
                            if isMember { memberIDs.insert(strip.id) } else { memberIDs.remove(strip.id) }
                        }
                    ))
                }
                if leds.strips.isEmpty {
                    Text("Adicione fitas antes de criar um grupo").foregroundStyle(.secondary)
                }
            }
        }
        .onAppear {
            guard let group else { return }
            name = group.name
            memberIDs = Set(group.memberIDs)
        }
    }

    private func save() {
        let ordered = leds.strips.map(\.id).filter(memberIDs.contains)
        if var group {
            group.name = name.trimmed
            group.memberIDs = ordered
            leds.updateGroup(group)
        } else {
            leds.addGroup(name: name.trimmed, memberIDs: ordered)
        }
    }
}
