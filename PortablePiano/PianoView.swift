import SwiftUI

struct PianoView: View {
    @ObservedObject var appState: AppState
    @ObservedObject private var shortcutSettings: ShortcutSettings
    @ObservedObject private var pianoLayout: PianoLayoutSettings

    init(appState: AppState) {
        self.appState = appState
        shortcutSettings = appState.shortcutSettings
        pianoLayout = appState.pianoLayout
    }

    var body: some View {
        ZStack {
            VStack(spacing: 18) {
                header
                PianoKeyboard(appState: appState, pianoLayout: pianoLayout)
                footer
            }
            .padding(22)

            if appState.isInstrumentFinderPresented {
                overlayScrim
                InstrumentFinder(appState: appState)
                    .transition(.scale(scale: 0.96).combined(with: .opacity))
            }

            if appState.isSettingsPresented {
                overlayScrim
                SettingsPanel(
                    appState: appState,
                    shortcutSettings: shortcutSettings,
                    pianoLayout: pianoLayout
                )
                    .transition(.scale(scale: 0.96).combined(with: .opacity))
            }
        }
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(.ultraThinMaterial)
                LinearGradient(
                    colors: [
                        Color.indigo.opacity(0.26),
                        Color.cyan.opacity(0.12),
                        Color.purple.opacity(0.20)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(.white.opacity(0.24), lineWidth: 1)
            }
        }
        .padding(18)
        .frame(width: 860, height: 410)
        .animation(.easeOut(duration: 0.16), value: appState.isInstrumentFinderPresented)
        .animation(.easeOut(duration: 0.16), value: appState.isSettingsPresented)
    }

    private var overlayScrim: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(.black.opacity(0.35))
            .padding(18)
            .onTapGesture { appState.closeOverlays() }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "pianokeys")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))

            VStack(alignment: .leading, spacing: 2) {
                Text("Portable Piano")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                Text("Play with your keyboard")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            instrumentButton
            octaveControl
            recordingButton

            Button { appState.openSettings() } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 30, height: 30)
                    .background(.white.opacity(0.10), in: Circle())
            }
            .buttonStyle(.plain)
            .focusable(false)
            .help("Keyboard settings")

            Button {
                appState.stopAllNotes()
                appState.panelWindowProvider?()?.orderOut(nil)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .frame(width: 30, height: 30)
                    .background(.white.opacity(0.10), in: Circle())
            }
            .buttonStyle(.plain)
            .focusable(false)
            .help("Hide piano. Press Command-Shift-P to show it again.")
        }
        .foregroundStyle(.white)
    }

    private var instrumentButton: some View {
        Button { appState.openInstrumentFinder() } label: {
            HStack(spacing: 7) {
                Image(systemName: appState.instrument.symbol)
                Text(appState.instrument.name)
                    .lineLimit(1)
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 10, weight: .semibold))
                    .opacity(0.55)
            }
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background(.white.opacity(0.11), in: Capsule())
        }
        .buttonStyle(.plain)
        .focusable(false)
        .help("Find an instrument (\(shortcutSettings.binding(for: .findInstrument).displayText))")
        .fixedSize()
    }

    private var octaveControl: some View {
        HStack(spacing: 3) {
            Button { appState.changeOctave(by: -1) } label: {
                Image(systemName: "minus")
            }
            .focusable(false)
            Text("C\(appState.octave)")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .frame(minWidth: 28)
            Button { appState.changeOctave(by: 1) } label: {
                Image(systemName: "plus")
            }
            .focusable(false)
        }
        .buttonStyle(HeaderIconButtonStyle())
        .padding(3)
        .background(.white.opacity(0.11), in: Capsule())
    }

    private var recordingButton: some View {
        Button { appState.toggleRecording() } label: {
            HStack(spacing: 7) {
                Circle()
                    .fill(appState.isRecording ? Color.white : Color.red)
                    .frame(width: 8, height: 8)
                Text(appState.isRecording ? durationText : "Record")
                    .monospacedDigit()
            }
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .padding(.horizontal, 13)
            .frame(height: 34)
            .background(
                appState.isRecording ? Color.red.opacity(0.80) : Color.white.opacity(0.11),
                in: Capsule()
            )
        }
        .buttonStyle(.plain)
        .focusable(false)
        .help("Record this window and Portable Piano audio")
    }

    private var footer: some View {
        HStack {
            Label(shortcutSettings.binding(for: .showPiano).displayText, systemImage: "keyboard")
            Spacer()
            if let message = appState.message {
                Text(message)
                    .foregroundStyle(.white)
                    .transition(.opacity)
            } else {
                Text("\(shortcutSettings.binding(for: .octaveDown).displayText) \(shortcutSettings.binding(for: .octaveUp).displayText) change octave  •  \(shortcutSettings.binding(for: .hidePiano).displayText) hides")
            }
        }
        .font(.system(size: 11, weight: .medium, design: .rounded))
        .foregroundStyle(.white.opacity(0.62))
        .padding(.horizontal, 3)
        .animation(.easeInOut(duration: 0.2), value: appState.message)
    }

    private var durationText: String {
        let totalSeconds = Int(appState.recordingDuration)
        return String(format: "%d:%02d", totalSeconds / 60, totalSeconds % 60)
    }
}

private struct InstrumentFinder: View {
    @ObservedObject var appState: AppState
    @State private var query = ""
    @State private var selectedInstrumentID: UInt8?
    @FocusState private var searchIsFocused: Bool

    private var results: [Instrument] {
        let cleanedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedQuery.isEmpty else { return Instrument.all }
        return Instrument.all.filter {
            $0.name.localizedCaseInsensitiveContains(cleanedQuery) ||
            $0.category.localizedCaseInsensitiveContains(cleanedQuery)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.white.opacity(0.58))
                TextField("Search instruments", text: $query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .focused($searchIsFocused)
                    .onSubmit { selectHighlightedInstrument() }
                Text("esc")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
            }
            .padding(.horizontal, 14)
            .frame(height: 46)
            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))

            if results.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "music.note.list")
                        .font(.system(size: 24))
                    Text("No instruments found")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.white.opacity(0.55))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 5) {
                            ForEach(results) { instrument in
                                Button { appState.selectInstrument(instrument) } label: {
                                    HStack(spacing: 11) {
                                        Image(systemName: instrument.symbol)
                                            .frame(width: 24)
                                            .foregroundStyle(.cyan.opacity(0.85))
                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(instrument.name)
                                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                            Text(instrument.category)
                                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                                .foregroundStyle(.white.opacity(0.45))
                                        }
                                        Spacer()
                                        if instrument == appState.instrument {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(.cyan)
                                        }
                                    }
                                    .padding(.horizontal, 12)
                                    .frame(height: 46)
                                    .contentShape(RoundedRectangle(cornerRadius: 11))
                                    .background(rowBackground(for: instrument), in: RoundedRectangle(cornerRadius: 11))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 11)
                                            .strokeBorder(
                                                selectedInstrumentID == instrument.id
                                                    ? Color.cyan.opacity(0.55)
                                                    : Color.clear,
                                                lineWidth: 1
                                            )
                                    }
                                }
                                .buttonStyle(.plain)
                                .focusable(false)
                                .id(instrument.id)
                                .onHover { isHovering in
                                    if isHovering { selectedInstrumentID = instrument.id }
                                }
                            }
                        }
                    }
                    .onReceive(NotificationCenter.default.publisher(for: .instrumentFinderMoveUp)) { _ in
                        moveSelection(by: -1, proxy: proxy)
                    }
                    .onReceive(NotificationCenter.default.publisher(for: .instrumentFinderMoveDown)) { _ in
                        moveSelection(by: 1, proxy: proxy)
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .padding(16)
        .frame(width: 520, height: 320)
        .foregroundStyle(.white)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.18), lineWidth: 1)
        }
        .onAppear {
            selectedInstrumentID = appState.instrument.id
            DispatchQueue.main.async { searchIsFocused = true }
        }
        .onChange(of: query) { _, _ in
            selectedInstrumentID = results.first?.id
        }
        .onReceive(NotificationCenter.default.publisher(for: .instrumentFinderSelect)) { _ in
            selectHighlightedInstrument()
        }
    }

    private func moveSelection(by amount: Int, proxy: ScrollViewProxy) {
        guard !results.isEmpty else { return }
        let currentIndex = results.firstIndex { $0.id == selectedInstrumentID } ?? (amount > 0 ? -1 : 0)
        let nextIndex = (currentIndex + amount + results.count) % results.count
        let nextInstrument = results[nextIndex]
        selectedInstrumentID = nextInstrument.id
        withAnimation(.easeOut(duration: 0.12)) {
            proxy.scrollTo(nextInstrument.id, anchor: .center)
        }
    }

    private func selectHighlightedInstrument() {
        let selected = results.first { $0.id == selectedInstrumentID } ?? results.first
        if let selected { appState.selectInstrument(selected) }
    }

    private func rowBackground(for instrument: Instrument) -> Color {
        if selectedInstrumentID == instrument.id { return .cyan.opacity(0.14) }
        if instrument == appState.instrument { return .white.opacity(0.10) }
        return .white.opacity(0.045)
    }
}

private struct SettingsPanel: View {
    private enum Section: String, CaseIterable {
        case shortcuts = "Shortcuts"
        case pianoKeys = "Piano Keys"
    }

    @ObservedObject var appState: AppState
    @ObservedObject var shortcutSettings: ShortcutSettings
    @ObservedObject var pianoLayout: PianoLayoutSettings
    @State private var selectedSection = Section.shortcuts

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Settings")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text(selectedSection == .shortcuts
                         ? "Select a shortcut, then press a new key combination."
                         : "Type the keys that you want to use for each row.")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.48))
                }
                Spacer()
                Button { appState.closeOverlays() } label: {
                    Image(systemName: "xmark")
                        .frame(width: 28, height: 28)
                        .background(.white.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
                .focusable(false)
            }

            HStack(spacing: 4) {
                ForEach(Section.allCases, id: \.self) { section in
                    Button {
                        appState.shortcutCaptureCommand = nil
                        selectedSection = section
                    } label: {
                        Text(section.rawValue)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .frame(height: 29)
                            .background(
                                selectedSection == section
                                    ? Color.white.opacity(0.13)
                                    : Color.clear,
                                in: RoundedRectangle(cornerRadius: 8)
                            )
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                }
            }
            .padding(3)
            .background(.black.opacity(0.14), in: RoundedRectangle(cornerRadius: 11))

            if selectedSection == .shortcuts {
                shortcutRows
            } else {
                pianoKeyEditor
            }

            HStack {
                Text(footerMessage)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                Spacer()
                Button("Reset Defaults") {
                    if selectedSection == .shortcuts {
                        shortcutSettings.reset()
                    } else {
                        pianoLayout.reset()
                    }
                }
                    .buttonStyle(.plain)
                    .focusable(false)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.cyan.opacity(0.85))
            }
        }
        .padding(17)
        .frame(width: 550, height: 360)
        .foregroundStyle(.white)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.18), lineWidth: 1)
        }
    }

    private var shortcutRows: some View {
        VStack(spacing: 4) {
            ForEach(ShortcutCommand.allCases) { command in
                HStack(spacing: 10) {
                    Image(systemName: command.systemImage)
                        .frame(width: 22)
                        .foregroundStyle(.cyan.opacity(0.82))
                    Text(command.title)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                    if command.isGlobal {
                        Text("GLOBAL")
                            .font(.system(size: 8, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.38))
                    }
                    Spacer()
                    Button { appState.beginShortcutCapture(command) } label: {
                        Text(
                            appState.shortcutCaptureCommand == command
                                ? "Press keys…"
                                : shortcutSettings.binding(for: command).displayText
                        )
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(appState.shortcutCaptureCommand == command ? .cyan : .white)
                        .frame(minWidth: 82)
                        .padding(.horizontal, 10)
                        .frame(height: 28)
                        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 9))
                        .overlay {
                            RoundedRectangle(cornerRadius: 9)
                                .strokeBorder(
                                    appState.shortcutCaptureCommand == command
                                        ? Color.cyan.opacity(0.8)
                                        : Color.clear,
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                }
                .padding(.horizontal, 10)
                .frame(height: 38)
                .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    private var pianoKeyEditor: some View {
        VStack(spacing: 10) {
            keyEntry(
                title: "White keys",
                detail: "One key for each white piano key",
                text: Binding(
                    get: { pianoLayout.whiteKeyText },
                    set: { pianoLayout.updateWhiteKeys($0) }
                )
            )
            keyEntry(
                title: "Black keys",
                detail: "Keys are assigned to the available sharps",
                text: Binding(
                    get: { pianoLayout.blackKeyText },
                    set: { pianoLayout.updateBlackKeys($0) }
                )
            )

            HStack(spacing: 6) {
                Text("Preview")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.42))
                Spacer()
                ForEach(pianoLayout.whiteKeys) { key in
                    Text(key.keyboardLabel)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .frame(width: 25, height: 25)
                        .foregroundStyle(.black.opacity(0.62))
                        .background(.white.opacity(0.86), in: RoundedRectangle(cornerRadius: 6))
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 41)
            .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
        }
        .frame(maxHeight: .infinity)
    }

    private func keyEntry(title: String, detail: String, text: Binding<String>) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                Text(detail)
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.40))
            }
            Spacer()
            TextField("Keys", text: text)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .frame(width: 170, height: 34)
                .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 9))
        }
        .padding(.horizontal, 11)
        .frame(height: 59)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 11))
    }

    private var footerMessage: String {
        if let message = appState.message { return message }
        return selectedSection == .shortcuts
            ? "Global shortcuts need Command, Option, or Control."
            : "Letters, numbers, and common punctuation are supported."
    }
}

private struct PianoKeyboard: View {
    @ObservedObject var appState: AppState
    @ObservedObject var pianoLayout: PianoLayoutSettings

    var body: some View {
        GeometryReader { proxy in
            let whiteWidth = proxy.size.width / CGFloat(max(1, pianoLayout.whiteKeys.count))
            ZStack(alignment: .topLeading) {
                HStack(spacing: 3) {
                    ForEach(pianoLayout.whiteKeys) { key in
                        PianoKeyView(
                            key: key,
                            isPressed: appState.pressedKeyIDs.contains(key.id),
                            action: { isDown in
                                isDown ? appState.press(key) : appState.release(key)
                            }
                        )
                    }
                }

                ForEach(pianoLayout.blackKeys) { key in
                    let boundary = (key.positionAfterWhiteIndex ?? 0) + 1
                    PianoKeyView(
                        key: key,
                        isPressed: appState.pressedKeyIDs.contains(key.id),
                        action: { isDown in
                            isDown ? appState.press(key) : appState.release(key)
                        }
                    )
                    .frame(width: whiteWidth * 0.61, height: proxy.size.height * 0.62)
                    .offset(x: CGFloat(boundary) * whiteWidth - whiteWidth * 0.305)
                }
            }
        }
        .frame(height: 225)
    }
}

private struct PianoKeyView: View {
    let key: PianoKey
    let isPressed: Bool
    let action: (Bool) -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: key.isBlack ? 9 : 12, style: .continuous)
                .fill(keyFill)
                .overlay {
                    RoundedRectangle(cornerRadius: key.isBlack ? 9 : 12, style: .continuous)
                        .strokeBorder(key.isBlack ? .white.opacity(0.12) : .black.opacity(0.08), lineWidth: 1)
                }
                .shadow(color: .black.opacity(key.isBlack ? 0.34 : 0.14), radius: 5, y: 3)

            if !key.keyboardLabel.isEmpty {
                Text(key.keyboardLabel)
                    .font(.system(size: key.isBlack ? 11 : 12, weight: .bold, design: .rounded))
                    .foregroundStyle(key.isBlack ? .white.opacity(0.78) : .black.opacity(0.56))
                    .frame(width: 28, height: 28)
                    .background(
                        (key.isBlack ? Color.white.opacity(0.10) : Color.black.opacity(0.055)),
                        in: RoundedRectangle(cornerRadius: 8)
                    )
                    .padding(.bottom, 10)
            }
        }
        .contentShape(Rectangle())
        .scaleEffect(y: isPressed ? 0.985 : 1, anchor: .top)
        .animation(.easeOut(duration: 0.06), value: isPressed)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in action(true) }
                .onEnded { _ in action(false) }
        )
    }

    private var keyFill: some ShapeStyle {
        if key.isBlack {
            return AnyShapeStyle(
                LinearGradient(
                    colors: isPressed
                        ? [Color.indigo.opacity(0.96), Color.black.opacity(0.90)]
                        : [Color(white: 0.20), Color(white: 0.045)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        return AnyShapeStyle(
            LinearGradient(
                colors: isPressed
                    ? [Color.cyan.opacity(0.42), Color.white.opacity(0.90)]
                    : [Color.white, Color(white: 0.88)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

private struct HeaderIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 10, weight: .bold))
            .frame(width: 25, height: 25)
            .background(.white.opacity(configuration.isPressed ? 0.14 : 0), in: Circle())
            .contentShape(Circle())
    }
}
