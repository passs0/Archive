import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let viewModel = ArchiveViewModel()
    private let launchTime = ProcessInfo.processInfo.systemUptime

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = self
        NSUpdateDynamicServices()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        // An open event right after launch with nothing on screen means Finder started us just for this.
        let launchedForThisOnly = ProcessInfo.processInfo.systemUptime - launchTime < 5
            && viewModel.selectedItems.isEmpty && !viewModel.isProcessing
        viewModel.handleFinderOpen(urls, launchedForThisOnly: launchedForThisOnly)
    }

    @objc func compressWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        let shouldAutoTerminate = !NSApp.windows.contains { $0.isVisible && $0.title == "Archive" }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        NSApp.windows.first?.makeKeyAndOrderFront(nil)
        viewModel.performQuickCompression(urls: urls, terminateWhenDone: shouldAutoTerminate)
    }

    @objc func extractWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        let shouldAutoTerminate = !NSApp.windows.contains { $0.isVisible && $0.title == "Archive" }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        NSApp.windows.first?.makeKeyAndOrderFront(nil)
        viewModel.performQuickExtraction(urls: urls, terminateWhenDone: shouldAutoTerminate)
    }

    @objc func selectiveExtractWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        NSApp.windows.first?.makeKeyAndOrderFront(nil)
        viewModel.handleIncomingURLs(urls, forcedMode: .decompress, action: .selectiveExtract)
    }

    private func extractURLs(from pboard: NSPasteboard) -> [URL] {
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL],
           !urls.isEmpty {
            return urls
        }
        let legacyType = NSPasteboard.PasteboardType("NSFilenamesPboardType")
        if let paths = pboard.propertyList(forType: legacyType) as? [String] {
            return paths.map { URL(fileURLWithPath: $0) }
        }
        return []
    }
}

@main
struct ArchiveApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Window("Archive", id: "main") {
            ContentView(viewModel: appDelegate.viewModel)
        }
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Files…") {
                    appDelegate.viewModel.openFilePanel()
                }
                .keyboardShortcut("o", modifiers: .command)

                Divider()

                Button("Clear Selection") {
                    appDelegate.viewModel.clearSelection()
                }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(appDelegate.viewModel.selectedItems.isEmpty || appDelegate.viewModel.isProcessing)
            }
        }

        Settings {
            SettingsView(viewModel: appDelegate.viewModel)
        }
    }
}
