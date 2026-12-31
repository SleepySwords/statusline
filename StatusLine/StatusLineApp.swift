import AppKit
import Network
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {

    private let socketPath: String = "/tmp/status_bar.sock"

    private var listener: NWListener?
    private var status: [String: NSStatusItem] = [:]

    private func setupSocket() {
        unlink(socketPath)

        let parameters = NWParameters(tls: nil, tcp: .init())
        parameters.requiredLocalEndpoint = NWEndpoint.unix(path: socketPath)

        do {
            listener = try NWListener(using: parameters)

            listener?.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    print("Socket listening")
                case .failed(let error):
                    print("Listener failed: \(error)")
                default:
                    break
                }
            }

            listener?.newConnectionHandler = { connection in
                connection.start(queue: .main)
                connection.receiveMessage { content, contentContext, isComplete, error in
                    if let content,
                        let message = String(data: content, encoding: String.Encoding.utf8)
                    {
                        handleMessage(conenction: connection, message: message)
                    }

                    connection.cancel()
                }
            }

            listener?.start(queue: .main)
        } catch {
            print("Failed to create listener: \(error)")
        }
    }

    private func handleMessage(conenction: NWConnection, message: String) {
        switch message.first {
        case "c":
            let messageSplit = message.trimmingCharacters(
                in: CharacterSet.whitespacesAndNewlines
            ).dropFirst().split(separator: "\0")
            self.updateTitle(
                id: String(messageSplit[0]), title: String(messageSplit[1]))
        case "i":
            let messageSplit = message.trimmingCharacters(
                in: CharacterSet.whitespacesAndNewlines
            ).dropFirst().split(separator: "\0")
            self.updateImage(
                id: String(messageSplit[0]), image: String(messageSplit[1]))
        default:
            self.sendMessage(
                connection: connection, message: "Unknown message type\n")
        }

    }

    private func sendMessage(connection: NWConnection, message: String) {
        connection.send(
            content: Data(message.utf8),
            completion: .contentProcessed { error in
                if let error {
                    print("Send failed: \(error)")
                    return
                }
            })
    }

    private func createStatus(id: String) -> NSStatusItem {
        let statusItem = NSStatusBar.system.statusItem(
            withLength: NSStatusItem.variableLength
        )
        statusItem.menu = NSMenu(title: "Status Line App")
        let menu = NSMenu()
        menu.addItem(
            NSMenuItem(
                title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
        status[id] = statusItem

        return statusItem
    }

    private func updateTitle(id: String, title: String) {
        let status = status[id] ?? createStatus(id: id)

        status.button?.title = title
    }

    private func updateImage(id: String, image: String) {
        let status = status[id] ?? createStatus(id: id)

        status.button?.image = NSImage(
            systemSymbolName: image,
            accessibilityDescription: image
        )
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupSocket()
    }
}

struct StatusLineApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self)
    var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
