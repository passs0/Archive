import AppKit
import UniformTypeIdentifiers

/// Registers Archive as the Finder handler for the archive types it declares with the Default rank.
@MainActor
enum DefaultArchiveHandler {
    private static var types: [UTType] {
        let declared = Bundle.main.object(forInfoDictionaryKey: "CFBundleDocumentTypes") as? [[String: Any]] ?? []
        let defaults = declared.first { ($0["LSHandlerRank"] as? String) == "Default" }
        let identifiers = defaults?["LSItemContentTypes"] as? [String] ?? []
        return identifiers.compactMap { UTType($0) }
    }

    static var isDefault: Bool {
        // Zip and RAR stand in for the whole set; a few exotic types may never be claimable.
        [UTType.zip, UTType("com.rarlab.rar-archive")].allSatisfy { type in
            type.flatMap { NSWorkspace.shared.urlForApplication(toOpen: $0) } == Bundle.main.bundleURL
        }
    }

    static func makeDefault() async {
        for type in types {
            try? await NSWorkspace.shared.setDefaultApplication(at: Bundle.main.bundleURL, toOpen: type)
        }
    }
}
