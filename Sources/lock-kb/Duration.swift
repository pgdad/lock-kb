import Foundation

/// Parses duration strings like "30", "60", "10m" into seconds
struct Duration {
    let seconds: Int

    static let minimum = 5
    static let maximum = 3600  // 1 hour

    init?(from string: String) {
        let trimmed = string.trimmingCharacters(in: .whitespaces).lowercased()

        if trimmed.hasSuffix("m") {
            // Minutes format: "10m"
            let numberPart = String(trimmed.dropLast())
            guard let minutes = Int(numberPart), minutes > 0 else {
                return nil
            }
            self.seconds = minutes * 60
        } else {
            // Seconds format: "30"
            guard let secs = Int(trimmed), secs > 0 else {
                return nil
            }
            self.seconds = secs
        }

        // Validate bounds
        guard self.seconds >= Duration.minimum && self.seconds <= Duration.maximum else {
            return nil
        }
    }

    /// Format seconds as MM:SS
    static func format(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
