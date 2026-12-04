import SwiftUI

/// A trigger for `.sensoryFeedback`. It counts each pack or unpack, so packing twice in a row still taps twice.
struct PackingFeedback: Equatable {
    private(set) var packed = false
    private var count = 0

    mutating func play(packed: Bool) {
        self.packed = packed
        count += 1
    }
}

extension SensoryFeedback {
    /// Firmer for packing, softer for unpacking.
    static func packing(_ packed: Bool) -> SensoryFeedback {
        packed ? .success : .impact(flexibility: .soft, intensity: 0.5)
    }
}
