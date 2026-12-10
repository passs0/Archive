import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    weak var viewModel: ArchiveViewModel?

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        viewModel?.handleIncomingURLs(urls, openedFromFinder: true)
    }
}

@main
struct ArchiveApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var viewModel = ArchiveViewModel()

    var body: some Scene {
        WindowGroup("Archive") {
            ContentView(viewModel: viewModel)
                .onAppear {
                    appDelegate.viewModel = viewModel
                }
        }
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Files…") {
                    viewModel.openFilePanel()
                }
                .keyboardShortcut("o", modifiers: .command)

                Divider()

                Button("Clear Selection") {
                    viewModel.clearSelection()
                }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(viewModel.selectedItems.isEmpty || viewModel.isProcessing)
            }
        }

        Settings {
            SettingsView(viewModel: viewModel)
        }
    }
}
