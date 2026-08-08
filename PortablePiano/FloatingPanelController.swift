import AppKit
import SwiftUI

final class PianoPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class FloatingPanelController: NSObject, NSWindowDelegate {
    let panel: PianoPanel

    private let appState: AppState
    private var eventMonitor: Any?
    private var hasSetInitialPosition = false

    init(appState: AppState) {
        self.appState = appState
        panel = PianoPanel(
            contentRect: NSRect(x: 0, y: 0, width: 860, height: 410),
            styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        super.init()

        panel.delegate = self
        panel.title = "Portable Piano"
        panel.isReleasedWhenClosed = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true
        panel.animationBehavior = .utilityWindow
        panel.contentView = NSHostingView(rootView: PianoView(appState: appState))

        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp]) { [weak self] event in
            guard let self, self.panel.isKeyWindow else { return event }
            return self.appState.handleKeyEvent(event) ? nil : event
        }
    }

    deinit {
        if let eventMonitor { NSEvent.removeMonitor(eventMonitor) }
    }

    func show() {
        if !hasSetInitialPosition {
            positionNearBottomOfMainScreen()
            hasSetInitialPosition = true
        }
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
    }

    func hide() {
        appState.stopAllNotes()
        appState.closeOverlays()
        panel.orderOut(nil)
    }

    func windowDidResignKey(_ notification: Notification) {
        appState.stopAllNotes()
    }

    private func positionNearBottomOfMainScreen() {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else {
            panel.center()
            return
        }
        let visibleFrame = screen.visibleFrame
        let origin = NSPoint(
            x: visibleFrame.midX - panel.frame.width / 2,
            y: visibleFrame.minY + 52
        )
        panel.setFrameOrigin(origin)
    }
}
