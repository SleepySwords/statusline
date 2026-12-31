import SwiftUI
import AppKit

// Filter out Xcode/system launch flags (like -NSDocumentRevisionsDebugMode)
let userArgs = CommandLine.arguments.dropFirst()

if userArgs.contains(where: {a in a.contains("--cli")}) {
    // CLI Mode: Run terminal logic and exit immediately
    runCLI(with: Array(userArgs))
    exit(0)
} else {
    // GUI Mode: Launch the standard SwiftUI/AppKit application
    StatusLineApp.main()
}

func runCLI(with args: [String]) {
    if args.contains("--help") || args.contains("-h") {
        print("Usage: myapp [options]")
        print("  --version    Show app version")
    } else if args.contains("--version") {
        print("1.0.0")
    } else {
        print("Running headless task with arguments: \(args.joined(separator: " "))")
    }
}
