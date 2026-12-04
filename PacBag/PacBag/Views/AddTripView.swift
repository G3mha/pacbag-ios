import SwiftUI
import CoreData

struct AddTripView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var tripName = ""
    @State private var destination = ""
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var tripDescription = ""
    /// The dates the sheet opened with, so a picked date counts as something entered.
    @State private var defaultDates: [Date]

    init() {
        let start = Date()
        let dates = [start, start.addingTimeInterval(86400 * 7)] // 7 days from now
        _startDate = State(initialValue: dates[0])
        _endDate = State(initialValue: dates[1])
        _defaultDates = State(initialValue: dates)
    }

    var body: some View {
        NavigationView {
            List {
                Section {
                    TextField("Trip Name", text: $tripName)

                    DestinationField(destination: $destination)

                    TextField("Description (optional)", text: $tripDescription, axis: .vertical)
                        .lineLimit(2...4)

                    SaveHint(text: saveHint)
                }

                TripDatesSection(startDate: $startDate, endDate: $endDate)
            }
            .listStyle(.plain)
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .editSheetToolbar(hasChanges: hasChanges, canSave: saveHint == nil, onSave: createTrip)
        }
        .plainFormSheet()
    }
    
    /// What's stopping Save, or nil when the trip can be saved.
    private var saveHint: String? {
        if tripName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Give the trip a name to save it." }
        if destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Add a destination to save the trip." }
        if endDate <= startDate { return "The trip has to end after it starts." }
        return nil
    }

    private var hasChanges: Bool {
        !tripName.isEmpty || !destination.isEmpty || !tripDescription.isEmpty || [startDate, endDate] != defaultDates
    }
    
    private func createTrip() {
        withAnimation {
            let newTrip = Trip(context: viewContext)
            newTrip.id = UUID()
            newTrip.name = tripName.trimmingCharacters(in: .whitespacesAndNewlines)
            newTrip.destination = destination.trimmingCharacters(in: .whitespacesAndNewlines)
            newTrip.startDate = startDate
            newTrip.endDate = endDate
            newTrip.tripDescription = tripDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : tripDescription.trimmingCharacters(in: .whitespacesAndNewlines)
            newTrip.isCompleted = false
            
            do {
                try viewContext.save()
                
                // The first trip is when someone gets asked to allow notifications.
                Task {
                    await NotificationManager.shared.applyReminderSetting()
                }
                
                dismiss()
            } catch {
                print("Failed to save new trip: \(error)")
            }
        }
    }
}

#Preview {
    AddTripView()
        .environment(\.managedObjectContext, CoreDataManager.shared.context)
}