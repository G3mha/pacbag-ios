import SwiftUI

extension View {
    /// The Cancel and Save buttons of an edit sheet. With unsaved changes, Cancel asks before throwing
    /// them away, and the sheet can't be swiped down by accident.
    func editSheetToolbar(hasChanges: Bool, canSave: Bool, onSave: @escaping () -> Void) -> some View {
        modifier(EditSheetToolbar(hasChanges: hasChanges, canSave: canSave, onSave: onSave))
    }
}

private struct EditSheetToolbar: ViewModifier {
    let hasChanges: Bool
    let canSave: Bool
    let onSave: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var confirmingDiscard = false

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", systemImage: "xmark") {
                        if hasChanges { confirmingDiscard = true } else { dismiss() }
                    }
                    .confirmationDialog("Discard your changes?", isPresented: $confirmingDiscard, titleVisibility: .visible) {
                        Button("Discard Changes", role: .destructive) { dismiss() }
                        Button("Keep Editing", role: .cancel) {}
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save", systemImage: "checkmark", action: onSave)
                        .disabled(!canSave)
                }
            }
            .interactiveDismissDisabled(hasChanges)
    }
}

/// Says what's missing while Save is greyed out, so the button isn't a puzzle.
struct SaveHint: View {
    let text: String?

    var body: some View {
        if let text {
            // Not a Label: a list row gives a Label's icon a wide column of its own.
            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                Text(text)
            }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .listRowSeparator(.hidden)
        }
    }
}
