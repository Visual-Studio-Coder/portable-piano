import AppKit
import Combine
import SwiftUI

@main
struct PortablePianoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Portable Piano Settings…") {
                    NotificationCenter.default.post(
                        name: .showPortablePianoSettings,
                        object: nil
                    )
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}

extension Notification.Name {
    static let showPortablePianoSettings = Notification.Name("showPortablePianoSettings")
    static let instrumentFinderMoveUp = Notification.Name("instrumentFinderMoveUp")
    static let instrumentFinderMoveDown = Notification.Name("instrumentFinderMoveDown")
    static let instrumentFinderSelect = Notification.Name("instrumentFinderSelect")
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let appState = AppState()
    private var panelController: FloatingPanelController?
    private var showPianoHotKey: GlobalHotKey?
    private var findInstrumentHotKey: GlobalHotKey?
    private var cancellables: Set<AnyCancellable> = []
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let panelController = FloatingPanelController(appState: appState)
        self.panelController = panelController
        appState.panelWindowProvider = { [weak panelController] in panelController?.panel }

        configureGlobalHotKeys()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(showSettingsFromCommand),
            name: .showPortablePianoSettings,
            object: nil
        )
        appState.shortcutSettings.$bindings
            .dropFirst()
            .sink { [weak self] _ in self?.configureGlobalHotKeys() }
            .store(in: &cancellables)

        installMenuBarItem()
        panelController.show()
    }

    func applicationWillTerminate(_ notification: Notification) {
        appState.stopAllNotes()
        appState.stopRecordingIfNeeded()
    }

    private func togglePanel() {
        guard let panelController else { return }
        if panelController.panel.isVisible {
            panelController.hide()
        } else {
            panelController.show()
        }
    }

    private func showInstrumentFinder() {
        panelController?.show()
        appState.openInstrumentFinder()
    }

    private func configureGlobalHotKeys() {
        showPianoHotKey = nil
        findInstrumentHotKey = nil

        showPianoHotKey = GlobalHotKey(
            identifier: 1,
            binding: appState.shortcutSettings.binding(for: .showPiano)
        ) { [weak self] in
            Task { @MainActor in self?.togglePanel() }
        }
        findInstrumentHotKey = GlobalHotKey(
            identifier: 2,
            binding: appState.shortcutSettings.binding(for: .findInstrument)
        ) { [weak self] in
            Task { @MainActor in self?.showInstrumentFinder() }
        }
    }

    private func installMenuBarItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "pianokeys", accessibilityDescription: "Portable Piano")

        let menu = NSMenu()
        menu.addItem(withTitle: "Show Portable Piano", action: #selector(showPiano), keyEquivalent: "")
        menu.addItem(withTitle: "Hide Portable Piano", action: #selector(hidePiano), keyEquivalent: "")
        menu.addItem(withTitle: "Find Instrument", action: #selector(findInstrument), keyEquivalent: "")
        menu.addItem(withTitle: "Keyboard Settings", action: #selector(showSettings), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Portable Piano", action: #selector(quit), keyEquivalent: "q")
        menu.items.forEach { $0.target = self }
        item.menu = menu
        statusItem = item
    }

    @objc private func showPiano() { panelController?.show() }
    @objc private func hidePiano() { panelController?.hide() }
    @objc private func findInstrument() { showInstrumentFinder() }
    @objc private func showSettings() {
        panelController?.show()
        appState.openSettings()
    }
    @objc private func showSettingsFromCommand() { showSettings() }
    @objc private func quit() { NSApp.terminate(nil) }
}
