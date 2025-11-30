import Foundation
import ArgumentParser

struct LockKB: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "lock-kb",
        abstract: "Lock keyboard and trackpad for cleaning",
        discussion: """
            Temporarily disables the built-in keyboard and trackpad so you can
            safely clean them. External USB/Bluetooth devices will still work.

            Duration format:
              30     - 30 seconds (default)
              60     - 60 seconds
              10m    - 10 minutes

            Duration must be between 5 seconds and 1 hour (3600 seconds).

            Note: Requires Accessibility permissions. On first run, you may need
            to grant permission in System Settings > Privacy & Security > Accessibility.
            """,
        version: "1.0.0"
    )

    @Argument(help: "Lock duration (e.g., 30, 60, 10m). Default: 30 seconds")
    var duration: String = "30"

    mutating func run() throws {
        // Parse duration
        guard let dur = Duration(from: duration) else {
            throw ValidationError(
                "Invalid duration '\(duration)'. Use seconds (e.g., 30) or minutes (e.g., 10m). " +
                "Must be between \(Duration.minimum) seconds and \(Duration.maximum) seconds."
            )
        }

        // Check Accessibility permissions
        if !InputBlocker.hasAccessibilityPermissions() {
            print("Accessibility permissions required.")
            print("")
            print("Please grant permission:")
            print("  1. Open System Settings")
            print("  2. Go to Privacy & Security > Accessibility")
            print("  3. Enable access for Terminal (or your terminal app)")
            print("")
            print("Opening System Settings...")
            InputBlocker.requestAccessibilityPermissions()
            throw ExitCode.failure
        }

        let blocker = InputBlocker()

        // Pre-lock countdown
        print("Keyboard and trackpad will be locked for \(Duration.format(dur.seconds))")
        print("External USB/Bluetooth devices will still work.")
        print("")
        print("Starting in...")

        for i in (1...3).reversed() {
            print("  \(i)...")
            Thread.sleep(forTimeInterval: 1.0)
        }

        // Start blocking
        guard blocker.start() else {
            print("Failed to create event tap. Check Accessibility permissions.")
            throw ExitCode.failure
        }

        print("")
        print("LOCKED - Clean your keyboard now!")
        print("")

        // Countdown display
        var remaining = dur.seconds
        while remaining > 0 {
            // Clear line and print remaining time
            print("\r\u{1B}[K  Time remaining: \(Duration.format(remaining))", terminator: "")
            fflush(stdout)

            // Process events for 1 second (needed for event tap to work)
            let deadline = Date().addingTimeInterval(1.0)
            while Date() < deadline {
                CFRunLoopRunInMode(.defaultMode, 0.1, false)
            }

            remaining -= 1
        }

        // Stop blocking
        blocker.stop()

        print("\r\u{1B}[K  Time remaining: 00:00")
        print("")
        print("UNLOCKED - Keyboard and trackpad restored!")
    }
}

LockKB.main()
