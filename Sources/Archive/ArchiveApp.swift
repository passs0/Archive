import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    weak var viewModel: ArchiveViewModel? {
        didSet {
            if let viewModel, !pendingURLs.isEmpty {
                let urls = pendingURLs
                let mode = pendingForcedMode
                let action = pendingAction
                pendingURLs = []
                pendingForcedMode = nil
                pendingAction = .standard
                viewModel.handleIncomingURLs(urls, openedFromFinder: true, forcedMode: mode, action: action)
            }
        }
    }

    private var pendingURLs: [URL] = []
    private var pendingForcedMode: OperationMode?
    private var pendingAction: IncomingAction = .standard

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = self
        NSUpdateDynamicServices()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        deliver(urls: urls, forcedMode: nil)
    }

    @objc func compressWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        NSApp.activate(ignoringOtherApps: true)
        deliver(urls: urls, forcedMode: .compress)
    }

    @objc func extractWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        NSApp.activate(ignoringOtherApps: true)
        deliver(urls: urls, forcedMode: .decompress, action: .quickExtract)
    }

    @objc func selectiveExtractWithArchive(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let urls = extractURLs(from: pboard)
        guard !urls.isEmpty else { return }
        NSApp.activate(ignoringOtherApps: true)
        deliver(urls: urls, forcedMode: .decompress, action: .selectiveExtract)
    }

    private func deliver(urls: [URL], forcedMode: OperationMode?, action: IncomingAction = .standard) {
        if let viewModel {
            viewModel.handleIncomingURLs(urls, openedFromFinder: true, forcedMode: forcedMode, action: action)
        } else {
            pendingURLs = urls
            pendingForcedMode = forcedMode
            pendingAction = action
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
    @State private var viewModel = ArchiveViewModel()

    var body: some Scene {
        WindowGroup("Archive") {
            ContentView(viewModel: viewModel)
                .onAppear {
                    appDelegate.viewModel = viewModel
                }
        }
        .windowResizability(.contentSize)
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
