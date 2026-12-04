import SwiftUI
import CoreData

struct EditBagView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var bag: Bag
    /// Deletes the bag the way the screen behind the sheet needs. Without it, the sheet has no Delete Bag.
    var onDelete: (() -> Void)?

    @State private var bagName: String
    @State private var maxWeight: Double
    @State private var bagWeight: Double
    @State private var confirmingDelete = false

    init(bag: Bag, onDelete: (() -> Void)? = nil) {
        self.bag = bag
        self.onDelete = onDelete
        self._bagName = State(initialValue: bag.name)
        self._maxWeight = State(initialValue: bag.maxWeight)
        self._bagWeight = State(initialValue: bag.bagWeight)
    }

    var body: some View {
        NavigationView {
            List {
                Section {
                    TextField("Bag Name", text: $bagName)
                    SaveHint(text: isNameEmpty ? "Give the bag a name to save it." : nil)
                }

                BagWeightSection(bagWeight: $bagWeight, maxWeight: $maxWeight)

                if !bag.isGone {
                    Section(header: Text("With what's in it").solidSectionHeader()) {
                        // Follows the sliders, so the limit can be tried against the real contents before saving.
                        WeightGauge(bagWeight: bagWeight, itemsWeight: bag.itemsWeight, maxWeight: maxWeight)
                            .padding(.vertical, 6)
                    }
                }

                if onDelete != nil {
                    Section {
                        ListGlassButton(title: "Delete Bag", systemImage: "trash", role: .destructive) {
                            confirmingDelete = true
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Edit Bag")
            .navigationBarTitleDisplayMode(.inline)
            .editSheetToolbar(hasChanges: hasChanges, canSave: !isNameEmpty, onSave: saveBag)
        }
        .plainFormSheet()
        .alert("Delete Bag", isPresented: $confirmingDelete) {
            Button("Delete", role: .destructive) {
                dismiss()
                onDelete?()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete \"\(bag.isGone ? bagName : bag.name)\" and everything in it? This action cannot be undone.")
        }
    }

    private var isNameEmpty: Bool {
        bagName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var hasChanges: Bool {
        guard !bag.isGone else { return false }
        return bagName != bag.name || maxWeight != bag.maxWeight || bagWeight != bag.bagWeight
    }

    private func saveBag() {
        withAnimation {
            bag.name = bagName.trimmingCharacters(in: .whitespacesAndNewlines)
            bag.maxWeight = maxWeight
            bag.bagWeight = bagWeight

            do {
                try viewContext.save()
                dismiss()
            } catch {
                print("Failed to save bag changes: \(error)")
            }
        }
    }
}

#Preview {
    EditBagView(bag: {
        let context = CoreDataManager.shared.context
        let bag = Bag(context: context)
        bag.id = UUID()
        bag.name = "Sample Bag"
        bag.maxWeight = 20.0
        bag.currentWeight = 5.0
        return bag
    }())
    .environment(\.managedObjectContext, CoreDataManager.shared.context)
}
