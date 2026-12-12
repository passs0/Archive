import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let viewModel = ArchiveViewModel()
    private var launchedForBackgroundService = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = self
        NSUpdateDynamicServices()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        !launchedForBackgroundService
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        viewModel.handleIncomingURLs(urls, openedFromFinder: true, forcedMode: nil)
    }

    @objc func compressWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        runBackgroundService { [self] in
            await self.viewModel.performHeadlessCompression(urls: urls)
        }
    }

    @objc func extractWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        runBackgroundService { [self] in
            await self.viewModel.performHeadlessExtraction(urls: urls)
        }
    }

    @objc func selectiveExtractWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        launchedForBackgroundService = false
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        NSApp.windows.first?.makeKeyAndOrderFront(nil)
        viewModel.handleIncomingURLs(urls, openedFromFinder: true, forcedMode: .decompress, action: .selectiveExtract)
    }

    private func runBackgroundService(_ work: @escaping @MainActor () async -> Void) {
        let hadVisibleWindow = NSApp.windows.contains { $0.isVisible && $0.title == "Archive" }
        if !hadVisibleWindow {
            launchedForBackgroundService = true
            NSApp.setActivationPolicy(.accessory)
            for window in NSApp.windows {
                window.orderOut(nil)
            }
        }

        Task { @MainActor in
            await work()
            if launchedForBackgroundService {
                NSApp.terminate(nil)
            }
        }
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
        WindowGroup("Archive") {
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
