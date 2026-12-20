import SwiftUI

struct StripRenameView: View {
    let strip: KnownStrip?
    private let leds = LedManager.shared
    @State private var name = ""

    var body: some View {
        EditSheet(title: "Editar Fita", canSave: !name.trimmed.isEmpty, onSave: save) {
            Section("Nome") { TextField("Nome da fita", text: $name) }
        }
        .onAppear { name = strip?.name ?? "" }
    }

    private func save() {
        guard let strip else { return }
        leds.renameStrip(strip.id, to: name.trimmed)
    }
}
