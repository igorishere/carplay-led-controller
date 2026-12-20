import SwiftUI

extension View {
    func themedScreen() -> some View {
        scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
    }

    func themedCard() -> some View {
        listRowBackground(RoundedRectangle(cornerRadius: Theme.cornerRadius).fill(Theme.card))
            .listRowSeparator(.hidden)
    }
}
