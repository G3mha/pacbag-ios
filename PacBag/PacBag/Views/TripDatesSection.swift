import SwiftUI

/// A trip's start date, end date and length as a section of a list.
struct TripDatesSection: View {
    @Binding var startDate: Date
    @Binding var endDate: Date

    private var nights: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }

    var body: some View {
        Section(header: Text("Dates").solidSectionHeader()) {
            DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                .onChange(of: startDate) { _, newValue in
                    // Ensure end date is after start date
                    if endDate <= newValue {
                        endDate = Calendar.current.date(byAdding: .day, value: 1, to: newValue) ?? newValue.addingTimeInterval(86400)
                    }
                }

            DatePicker("End Date", selection: $endDate, in: startDate.addingTimeInterval(86400)..., displayedComponents: .date)

            Equation(
                left: .init(value: Self.shortDate(startDate), caption: "start"), sign: "→",
                right: .init(value: Self.shortDate(endDate), caption: "end"),
                result: .init(value: "\(nights)", caption: nights == 1 ? "night" : "nights", maxWidth: 88),
                spokenText: "From \(Self.shortDate(startDate)) to \(Self.shortDate(endDate)), \(Self.nightsText(nights))"
            )
        }
    }

    private static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated))
    }

    /// A trip's length as the trip page and its forms say it.
    static func nightsText(_ nights: Int) -> String {
        switch nights {
        case ..<1: return "day trip"
        case 1: return "1 night"
        default: return "\(nights) nights"
        }
    }
}
