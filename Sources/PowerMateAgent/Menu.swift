import Foundation
import AppKit

// MARK: - MenuHandler

final class MenuHandler: NSObject, NSMenuDelegate {
    var reverseScrollItem: NSMenuItem!
    var fineScrollItem: NSMenuItem!
    var scrollAxesSwappedItem: NSMenuItem!
    var audioStepSwappedItem: NSMenuItem!
    var scrollModeItem: NSMenuItem!
    var audioControlItem: NSMenuItem!
    var keypressModeItem: NSMenuItem!
    var clickLeftClickItem: NSMenuItem!
    var clickRightClickItem: NSMenuItem!
    var clickMuteMicrophoneItem: NSMenuItem!
    var clickMutePlaybackItem: NSMenuItem!
    var clickMuteMicrophoneAndPlaybackItem: NSMenuItem!
    var clickMuteMenuItem: NSMenuItem!
    var clickPlayPauseItem: NSMenuItem!
    var clickCustomItem: NSMenuItem!
    var doubleClickNoneItem: NSMenuItem!
    var doubleClickLeftClickItem: NSMenuItem!
    var doubleClickRightClickItem: NSMenuItem!
    var doubleClickMuteMicrophoneItem: NSMenuItem!
    var doubleClickMutePlaybackItem: NSMenuItem!
    var doubleClickMuteMicrophoneAndPlaybackItem: NSMenuItem!
    var doubleClickMuteMenuItem: NSMenuItem!
    var doubleClickPlayPauseItem: NSMenuItem!
    var doubleClickCustomItem: NSMenuItem!
    var vuMeterItem: NSMenuItem!
    var ledVUMeterItem: NSMenuItem!
    var ledModeItems: [LEDMode: NSMenuItem] = [:]
    var ledBrightnessItems: [LEDBrightness: NSMenuItem] = [:]
    var ledPulseSpeedItems: [LEDPulseSpeed: NSMenuItem] = [:]
    var longPressRightItem: NSMenuItem!
    var longPressLeftItem: NSMenuItem!
    var longPressDoubleItem: NSMenuItem!
    var longPressMuteMicrophoneItem: NSMenuItem!
    var longPressMutePlaybackItem: NSMenuItem!
    var longPressMuteMicrophoneAndPlaybackItem: NSMenuItem!
    var longPressToggleAudioScrollItem: NSMenuItem!
    var longPressToggleAudioKeypressItem: NSMenuItem!
    var longPressToggleScrollKeypressItem: NSMenuItem!
    var longPressToggleModeItem: NSMenuItem!
    var longPressFineScrollItem: NSMenuItem!
    var longPressRunScriptItem: NSMenuItem!
    var longPressCustomItem: NSMenuItem!
    var holdKeyCaptureItem: NSMenuItem!
    var pressTurnOnceItem: NSMenuItem!

    func updateMenuState() {
        reverseScrollItem.state       = defaultSettings.scrollReversed ? .on : .off
        fineScrollItem.state          = defaultSettings.fineScrollEnabled ? .on : .off
        scrollAxesSwappedItem.state   = defaultSettings.scrollAxesSwapped ? .on : .off
        audioStepSwappedItem.state    = defaultSettings.audioStepSwapped ? .on : .off
        scrollModeItem.state          = defaultSettings.mode == .scroll ? .on : .off
        audioControlItem.state        = defaultSettings.mode == .audio ? .on : .off
        keypressModeItem.state        = defaultSettings.mode == .keypress ? .on : .off
        clickLeftClickItem.state      = (defaultSettings.clickAction == .leftClick) ? .on : .off
        clickRightClickItem.state     = (defaultSettings.clickAction == .rightClick) ? .on : .off
        clickMuteMicrophoneItem.state = (defaultSettings.clickAction == .muteMicrophone) ? .on : .off
        clickMutePlaybackItem.state = (defaultSettings.clickAction == .mutePlayback) ? .on : .off
        clickMuteMicrophoneAndPlaybackItem.state = (defaultSettings.clickAction == .muteMicrophoneAndPlayback) ? .on : .off
        clickMuteMenuItem.state = [
            .muteMicrophone, .mutePlayback, .muteMicrophoneAndPlayback
        ].contains(defaultSettings.clickAction) ? .on : .off
        clickPlayPauseItem.state      = (defaultSettings.clickAction == .playPause) ? .on : .off
        clickCustomItem.state         = (defaultSettings.clickAction.customBinding != nil) ? .on : .off
        clickCustomItem.title         = customKeypressTitle(defaultSettings.clickAction.customBinding)
        doubleClickNoneItem.state      = (defaultSettings.doubleClickAction == .none) ? .on : .off
        doubleClickLeftClickItem.state = (defaultSettings.doubleClickAction == .leftClick) ? .on : .off
        doubleClickRightClickItem.state = (defaultSettings.doubleClickAction == .rightClick) ? .on : .off
        doubleClickMuteMicrophoneItem.state = (defaultSettings.doubleClickAction == .muteMicrophone) ? .on : .off
        doubleClickMutePlaybackItem.state = (defaultSettings.doubleClickAction == .mutePlayback) ? .on : .off
        doubleClickMuteMicrophoneAndPlaybackItem.state = (defaultSettings.doubleClickAction == .muteMicrophoneAndPlayback) ? .on : .off
        doubleClickMuteMenuItem.state = [
            .muteMicrophone, .mutePlayback, .muteMicrophoneAndPlayback
        ].contains(defaultSettings.doubleClickAction) ? .on : .off
        doubleClickPlayPauseItem.state = (defaultSettings.doubleClickAction == .playPause) ? .on : .off
        doubleClickCustomItem.state    = (defaultSettings.doubleClickAction.customBinding != nil) ? .on : .off
        doubleClickCustomItem.title    = customKeypressTitle(defaultSettings.doubleClickAction.customBinding)
        vuMeterItem.state             = vuMeterEnabled ? .on : .off
        ledVUMeterItem.state          = vuMeterEnabled ? .on : .off
        // LED submenu: the active mode is checked, and inside Resting Brightness / Pulse only the
        // active mode's setting is checked, so one glance shows exactly what the light is doing.
        for (mode, item) in ledModeItems { item.state = (mode == ledMode) ? .on : .off }
        for (level, item) in ledBrightnessItems {
            item.state = (ledMode == .alwaysOn && level == ledBrightness) ? .on : .off
        }
        for (speed, item) in ledPulseSpeedItems {
            item.state = (ledMode == .pulse && speed == ledPulseSpeed) ? .on : .off
        }
        // Hold Key lives in this same menu but is a separate field (holdKey), not one more
        // LongPressAction case — so its checkmark and every other item's checkmark here are
        // kept mutually exclusive by hand: none of the other actions show as checked while a
        // hold key is set, matching how choosing one of them clears holdKey (setLongPressAction).
        let noHoldKey = defaultSettings.holdKey == nil
        longPressRightItem.state               = (noHoldKey && defaultSettings.longPressAction == .rightClick) ? .on : .off
        longPressLeftItem.state                = (noHoldKey && defaultSettings.longPressAction == .leftClick) ? .on : .off
        longPressDoubleItem.state              = (noHoldKey && defaultSettings.longPressAction == .doubleClick) ? .on : .off
        longPressMuteMicrophoneItem.state = (noHoldKey && defaultSettings.longPressAction == .muteMicrophone) ? .on : .off
        longPressMutePlaybackItem.state = (noHoldKey && defaultSettings.longPressAction == .mutePlayback) ? .on : .off
        longPressMuteMicrophoneAndPlaybackItem.state = (noHoldKey && defaultSettings.longPressAction == .muteMicrophoneAndPlayback) ? .on : .off
        longPressToggleAudioScrollItem.state    = (noHoldKey && defaultSettings.longPressAction == .toggleMode(.audioScroll)) ? .on : .off
        longPressToggleAudioKeypressItem.state  = (noHoldKey && defaultSettings.longPressAction == .toggleMode(.audioKeypress)) ? .on : .off
        longPressToggleScrollKeypressItem.state = (noHoldKey && defaultSettings.longPressAction == .toggleMode(.scrollKeypress)) ? .on : .off
        longPressToggleModeItem.title           = defaultSettings.longPressAction.togglePair.map { "Toggle Mode: \($0.title)" } ?? "Toggle Mode"
        longPressFineScrollItem.state           = (noHoldKey && defaultSettings.longPressAction == .toggleFineScroll) ? .on : .off
        longPressRunScriptItem.state            = (noHoldKey && defaultSettings.longPressAction == .runScript) ? .on : .off
        longPressCustomItem.state               = (noHoldKey && defaultSettings.longPressAction.customBinding != nil) ? .on : .off
        longPressCustomItem.title               = customKeypressTitle(defaultSettings.longPressAction.customBinding)

        holdKeyCaptureItem.state = (defaultSettings.holdKey != nil) ? .on : .off
        holdKeyCaptureItem.title = holdKeyTitle(defaultSettings.holdKey)
        pressTurnOnceItem.state  = defaultSettings.pressTurnOncePerPress ? .on : .off
        updateStatusIcon()
        updateDockIcon()
    }

    func menuWillOpen(_ menu: NSMenu) {
        updateMenuState()
    }

    // MARK: - Toggle actions

    @objc func toggleScrollReversed() {
        defaultSettings.scrollReversed.toggle()
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func toggleFineScroll() {
        defaultSettings.fineScrollEnabled.toggle()
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func toggleScrollAxesSwapped() {
        defaultSettings.scrollAxesSwapped.toggle()
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func toggleAudioStepSwapped() {
        defaultSettings.audioStepSwapped.toggle()
        saveDefaultSettings()
        updateMenuState()
    }

    /// Switches the default mode. Scroll/Audio/Keypress are mutually exclusive, so entering
    /// one leaves whichever of the others was active (stopping the audio meter if it was on).
    private func setDefaultMode(_ mode: RotationMode) {
        guard defaultSettings.mode != mode else { return }
        if defaultSettings.mode == .audio { stopAudioMeter() }
        defaultSettings.mode = mode
        if mode == .audio, #available(macOS 14.2, *) { startAudioMeter() }
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func selectScrollMode() {
        let wasAudio = defaultSettings.mode == .audio
        setDefaultMode(.scroll)
        if wasAudio { signalModeChange(toAudio: false) }
    }

    @objc func toggleAudioControl() {
        let goingToAudio = defaultSettings.mode != .audio
        setDefaultMode(goingToAudio ? .audio : .scroll)
        signalModeChange(toAudio: goingToAudio)
    }

    @objc func toggleKeypressMode() {
        setDefaultMode(defaultSettings.mode == .keypress ? .scroll : .keypress)
    }

    @objc func configureKeypressMode() {
        if let updated = showConfigureKeypressMode(for: defaultSettings) {
            defaultSettings = updated
            saveDefaultSettings()
        }
    }

    @objc func configureApplications() {
        showAppOverridesWindow()
    }

    private func setClickAction(_ action: ClickAction) {
        defaultSettings.clickAction = action
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func setClickLeftClick()  { setClickAction(.leftClick) }
    @objc func setClickRightClick() { setClickAction(.rightClick) }
    @objc func setClickMuteMicrophone()            { setClickAction(.muteMicrophone) }
    @objc func setClickMutePlayback()              { setClickAction(.mutePlayback) }
    @objc func setClickMuteMicrophoneAndPlayback() { setClickAction(.muteMicrophoneAndPlayback) }
    @objc func setClickPlayPause()  { setClickAction(.playPause) }

    @objc func setClickCustom() {
        if let binding = showCaptureCustomKeypress(current: defaultSettings.clickAction.customBinding) {
            setClickAction(.custom(binding))
        }
    }

    private func setDoubleClickAction(_ action: ClickAction) {
        defaultSettings.doubleClickAction = action
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func setDoubleClickNone()       { setDoubleClickAction(.none) }
    @objc func setDoubleClickLeftClick()  { setDoubleClickAction(.leftClick) }
    @objc func setDoubleClickRightClick() { setDoubleClickAction(.rightClick) }
    @objc func setDoubleClickMuteMicrophone()            { setDoubleClickAction(.muteMicrophone) }
    @objc func setDoubleClickMutePlayback()              { setDoubleClickAction(.mutePlayback) }
    @objc func setDoubleClickMuteMicrophoneAndPlayback() { setDoubleClickAction(.muteMicrophoneAndPlayback) }
    @objc func setDoubleClickPlayPause()  { setDoubleClickAction(.playPause) }

    @objc func setDoubleClickCustom() {
        if let binding = showCaptureCustomKeypress(current: defaultSettings.doubleClickAction.customBinding) {
            setDoubleClickAction(.custom(binding))
        }
    }

    @objc func toggleVUMeter() {
        vuMeterEnabled.toggle()
        defaults.set(vuMeterEnabled, forKey: kVUMeter)
        if defaultSettings.mode == .audio {
            if vuMeterEnabled {
                if #available(macOS 14.2, *) { startAudioMeter() }
            } else {
                stopAudioMeter()
                restLED()
            }
        }
        updateMenuState()
    }

    // Menu items carry their enum's raw value in representedObject.
    @objc func selectLEDMode(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let mode = LEDMode(rawValue: raw) else { return }
        setLEDMode(mode)
        updateMenuState()
    }

    @objc func selectLEDBrightness(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? Int,
              let level = LEDBrightness(rawValue: UInt8(clamping: raw)) else { return }
        setLEDBrightnessLevel(level)
        setLEDMode(.alwaysOn)
        updateMenuState()
    }

    @objc func selectLEDPulseSpeed(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let speed = LEDPulseSpeed(rawValue: raw) else { return }
        setLEDPulseSpeed(speed)
        setLEDMode(.pulse)
        updateMenuState()
    }

    private func setLongPressAction(_ action: LongPressAction) {
        defaultSettings.longPressAction = action
        // Choosing an actual Long-press action means Hold Key isn't in effect anymore --
        // clears it so its checkmark (and the "Hold Key While Pressed: <key>" title) don't
        // linger next to whichever action is now checked.
        defaultSettings.holdKey = nil
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func setLongPressRightClick()          { setLongPressAction(.rightClick) }
    @objc func setLongPressLeftClick()           { setLongPressAction(.leftClick) }
    @objc func setLongPressDoubleClick()         { setLongPressAction(.doubleClick) }
    @objc func setLongPressMuteMicrophone()            { setLongPressAction(.muteMicrophone) }
    @objc func setLongPressMutePlayback()              { setLongPressAction(.mutePlayback) }
    @objc func setLongPressMuteMicrophoneAndPlayback() { setLongPressAction(.muteMicrophoneAndPlayback) }
    @objc func setLongPressToggleAudioScroll()    { setLongPressAction(.toggleMode(.audioScroll)) }
    @objc func setLongPressToggleAudioKeypress()  { setLongPressAction(.toggleMode(.audioKeypress)) }
    @objc func setLongPressToggleScrollKeypress() { setLongPressAction(.toggleMode(.scrollKeypress)) }
    @objc func setLongPressFineScroll()          { setLongPressAction(.toggleFineScroll) }
    @objc func setLongPressRunScript()           { setLongPressAction(.runScript) }

    @objc func setLongPressCustom() {
        if let binding = showCaptureCustomKeypress(current: defaultSettings.longPressAction.customBinding) {
            setLongPressAction(.custom(binding))
        }
    }

    private func setHoldKey(_ binding: KeyBinding?) {
        defaultSettings.holdKey = binding
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func togglePressTurnOncePerPress() {
        defaultSettings.pressTurnOncePerPress.toggle()
        saveDefaultSettings()
        updateMenuState()
    }

    @objc func setHoldKeyCapture() {
        if let binding = showCaptureHoldKey(current: defaultSettings.holdKey) {
            setHoldKey(binding)
        }
    }

    @objc func configureScripts() {
        showConfigureScripts()
    }

    @objc func openReleasesPage() {
        if let url = URL(string: "https://github.com/jameslockman/Griffin-PowerMate-Driver/releases") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Help dialog

    @objc func showHelp() {
        let lines: [(String, String)] = [
            ("", "PowerMate Agent runs in the background and turns the PowerMate into a scroll wheel or volume control. It can also run scripts.\n"),
            ("Scroll mode, Audio mode, Keypress mode", " – Mutually exclusive: pick one to set what turning the PowerMate does by default."),
            ("VU Meter", " – Pulse the blue LED in time with your audio stream when in Audio mode and a Resting Brightness is selected. Resting Brightness > Off disables the LED, including the VU Meter."),
            ("Prefer Fine volume in audio mode", " – Swap normal and fine volume steps in audio mode."),
            ("Reverse scroll direction", " – Reverses the scroll direction in scroll mode."),
            ("Prefer Fine scrolling", " – Scroll by single-pixel increments instead of the default coarse step for precise control."),
            ("Keypress mode", " – Turning sends a configured keystroke instead of scrolling (disables Audio mode). Configure the keys, including Shift/Option/Command/Press variants, via \"Configure Keypress Mode...\"."),
            ("Press + Turn Fires Once Per Press", " – Turns Press + Turn into a flick: hold the button, one nudge left or right, release, one keypress — instead of repeating per detent. Applies wherever Press + Turn sends a key: in Keypress mode, or in any mode once a hold key is set. Useful for toggling something such as a quick-note window, which repeating would undo. Configurable per app in \"Configure Applications...\", alongside Long press.\n"),
            ("Click / Double-click", " – Set what the button does on a click or double-click: Left-click, Right-click, Mute microphone, Mute playback, Mute microphone and playback, Play/Pause, or a Custom Keypress you record. Applies the same in every mode. Double-click defaults to None (no detection delay added to clicks) until you configure one. For Mute playback or Play/Pause, hold Shift to use the other action."),
            ("Long press", " – Right-click, left-click, double-click, mute the microphone, mute playback, mute both, toggle between two modes (Audio/Scroll, Audio/Keypress, or Scroll/Keypress), toggle fine/coarse scrolling, run a script, or a Custom Keypress. Configurable per app in \"Configure Applications...\"."),
            ("Hold key", " – In the Long press menu: holds a single key down for exactly as long as the PowerMate button is held, for push-to-talk dictation and anything else that reacts to a key being held. A bare modifier such as Fn can be recorded. A short tap still performs the Click action (and a double-click its action, if one is set); the key engages once the button has been held for 0.2 s. With Click and Double-click both None it engages immediately. Long press does nothing while a hold key is set. Press + Turn sends the Keypress-mode \"Press + Turn\" key in every mode (instead of skipping tracks) and cancels the hold, so you can step through just-dictated text. Configurable per app in \"Configure Applications...\", same as the other Long press options.\n"),
            ("Modifiers:", ""),
            ("Fn + turn", " – Momentarily toggle between scroll and audio mode."),
            ("Shift + turn (audio mode)", " – Fine volume step (like Shift+Option+Volume keys)."),
            ("Shift + turn (scroll mode)", " – Scroll horizontally instead of vertically (swapped when \"Default to horizontal scroll\" is on)."),
            ("Option + turn (scroll mode)", " – Toggle between fine and coarse scrolling."),
            ("Shift + Option + turn (scroll mode)", " – Scroll on the alternate axis in fine mode."),
            ("Press + turn (audio or scroll mode)", " – Skip to next or previous track in the current media player."),
            ("Shift + click/double-click", " – When set to Mute/Unmute or Play/Pause, alternates to the other action instead.\n"),
            ("LED", " – Choose how the light behaves: Resting Brightness (Off or a selected brightness), VU Meter, Track System Volume (brighter as volume goes up, dark when muted) or Pulse. Resting Brightness > Off completely disables the LED, including the VU Meter, button and mode-change flashes, and turning effects. The VU Meter switch is also available above the LED menu. Choose a brightness under Resting Brightness and a speed under Pulse.\n"),
            ("Configure Scripts", " – Sets shell commands for long press (and Shift+long press).\n"),
            ("Configure Applications", " – Override the mode and its settings for specific apps, independent of the defaults above. Add an app, then set its mode (Scroll/Audio/Keypress) and behavior.\n"),
            ("Feedback/bug report", " - Let us know if you have any issues or suggestions."),
        ]

        let normalFont = NSFont.systemFont(ofSize: NSFont.smallSystemFontSize)
        let boldFont   = NSFont.boldSystemFont(ofSize: NSFont.smallSystemFontSize)
        let result     = NSMutableAttributedString()

        let centeredStyle = NSMutableParagraphStyle()
        centeredStyle.alignment = .center
        centeredStyle.paragraphSpacing = 12
        result.append(NSAttributedString(string: "PowerMate Agent\n", attributes: [
            .font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize),
            .paragraphStyle: centeredStyle,
        ]))
        let versionStyle = NSMutableParagraphStyle()
        versionStyle.alignment = .center
        versionStyle.paragraphSpacing = 6
        result.append(NSAttributedString(string: "Version \(kCurrentVersion)\n", attributes: [
            .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
            .foregroundColor: NSColor.secondaryLabelColor,
            .paragraphStyle: versionStyle,
        ]))

        for (bold, plain) in lines {
            if !bold.isEmpty {
                result.append(NSAttributedString(string: bold, attributes: [.font: boldFont]))
            }
            if !plain.isEmpty {
                result.append(NSAttributedString(string: plain, attributes: [.font: normalFont]))
            }
            result.append(NSAttributedString(string: "\n", attributes: [.font: normalFont]))
        }

        // Make "Feedback/bug report" a clickable link.
        let full = result.string as NSString
        let linkRange = full.range(of: "Feedback/bug report")
        result.addAttribute(.link,
            value: "https://github.com/jameslockman/Griffin-PowerMate-Driver/issues",
            range: linkRange)

        let alert = NSAlert()
        alert.messageText = ""
        alert.informativeText = ""
        alert.addButton(withTitle: "OK")

        let tvWidth: CGFloat  = 450
        let tvHeight: CGFloat = 400
        alert.accessoryView = {
            let container = NSView(frame: NSRect(x: 0, y: 0, width: tvWidth, height: tvHeight))
            let sv = NSScrollView(frame: NSRect(x: 0, y: 0, width: tvWidth, height: tvHeight))
            sv.hasVerticalScroller = true
            sv.autohidesScrollers  = true
            sv.borderType          = .noBorder
            sv.drawsBackground     = false
            let contentWidth = sv.contentSize.width
            let tv = NSTextView(frame: NSRect(x: 0, y: 0, width: contentWidth, height: tvHeight))
            tv.minSize                            = NSSize(width: 0, height: tvHeight)
            tv.maxSize                            = NSSize(width: contentWidth, height: .greatestFiniteMagnitude)
            tv.isVerticallyResizable              = true
            tv.isHorizontallyResizable            = false
            tv.autoresizingMask                   = .width
            tv.textContainer?.containerSize       = NSSize(width: contentWidth, height: .greatestFiniteMagnitude)
            tv.textContainer?.widthTracksTextView = true
            tv.textStorage?.setAttributedString(result)
            tv.isEditable      = false
            tv.isSelectable    = true
            tv.drawsBackground = false
            sv.documentView = tv
            container.addSubview(sv)
            return container
        }()

        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}

// MARK: - Status item and menu

let menuHandler = MenuHandler()
let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
let menu = NSMenu()
let updateAvailableItem: NSMenuItem = {
    let item = NSMenuItem(title: "Update available", action: #selector(MenuHandler.openReleasesPage), keyEquivalent: "")
    item.target = menuHandler
    item.isHidden = true
    return item
}()

// MARK: - Menu construction

func buildMenu() {
    if let button = statusItem.button {
        button.toolTip = "PowerMate Agent — Audio and scroll controls"
    }
    updateStatusIcon()
    menu.delegate = menuHandler

    let audioItem = NSMenuItem(title: "Audio mode", action: #selector(MenuHandler.toggleAudioControl), keyEquivalent: "")
    audioItem.target = menuHandler
    menuHandler.audioControlItem = audioItem
    menu.addItem(audioItem)

    let vuMeterItem = NSMenuItem(title: "VU Meter", action: #selector(MenuHandler.toggleVUMeter), keyEquivalent: "")
    vuMeterItem.target = menuHandler
    menuHandler.vuMeterItem = vuMeterItem
    menu.addItem(vuMeterItem)

    let audioStepSwappedItem = NSMenuItem(title: "Prefer Fine volume in audio mode", action: #selector(MenuHandler.toggleAudioStepSwapped), keyEquivalent: "")
    audioStepSwappedItem.target = menuHandler
    menuHandler.audioStepSwappedItem = audioStepSwappedItem
    menu.addItem(audioStepSwappedItem)

    menu.addItem(NSMenuItem.separator())

    let keypressModeItem = NSMenuItem(title: "Keypress mode", action: #selector(MenuHandler.toggleKeypressMode), keyEquivalent: "")
    keypressModeItem.target = menuHandler
    menuHandler.keypressModeItem = keypressModeItem
    menu.addItem(keypressModeItem)

    let configKeypressItem = NSMenuItem(title: "Configure Keypress Mode...", action: #selector(MenuHandler.configureKeypressMode), keyEquivalent: "")
    configKeypressItem.target = menuHandler
    menu.addItem(configKeypressItem)

    let pressTurnOnceItem = NSMenuItem(title: "Press + Turn Fires Once Per Press", action: #selector(MenuHandler.togglePressTurnOncePerPress), keyEquivalent: "")
    pressTurnOnceItem.target = menuHandler
    menuHandler.pressTurnOnceItem = pressTurnOnceItem
    menu.addItem(pressTurnOnceItem)

    menu.addItem(NSMenuItem.separator())

    let scrollModeItem = NSMenuItem(title: "Scroll mode", action: #selector(MenuHandler.selectScrollMode), keyEquivalent: "")
    scrollModeItem.target = menuHandler
    menuHandler.scrollModeItem = scrollModeItem
    menu.addItem(scrollModeItem)

    let reverseItem = NSMenuItem(title: "Reverse scroll direction", action: #selector(MenuHandler.toggleScrollReversed), keyEquivalent: "")
    reverseItem.target = menuHandler
    menuHandler.reverseScrollItem = reverseItem
    menu.addItem(reverseItem)

    let fineScrollItem = NSMenuItem(title: "Prefer Fine scrolling", action: #selector(MenuHandler.toggleFineScroll), keyEquivalent: "")
    fineScrollItem.target = menuHandler
    menuHandler.fineScrollItem = fineScrollItem
    menu.addItem(fineScrollItem)

    let scrollAxesSwappedItem = NSMenuItem(title: "Default to horizontal scroll", action: #selector(MenuHandler.toggleScrollAxesSwapped), keyEquivalent: "")
    scrollAxesSwappedItem.target = menuHandler
    menuHandler.scrollAxesSwappedItem = scrollAxesSwappedItem
    menu.addItem(scrollAxesSwappedItem)

    menu.addItem(NSMenuItem.separator())

    // Click, Double-click, and Long press are grouped together: all three are independent of
    // rotation mode and configure what the button itself does.
    let clickMenu = NSMenu()
    let clickLeftClickItem = NSMenuItem(title: "Left-click", action: #selector(MenuHandler.setClickLeftClick), keyEquivalent: "")
    clickLeftClickItem.target = menuHandler
    menuHandler.clickLeftClickItem = clickLeftClickItem
    clickMenu.addItem(clickLeftClickItem)
    let clickRightClickItem = NSMenuItem(title: "Right-click", action: #selector(MenuHandler.setClickRightClick), keyEquivalent: "")
    clickRightClickItem.target = menuHandler
    menuHandler.clickRightClickItem = clickRightClickItem
    clickMenu.addItem(clickRightClickItem)
    clickMenu.addItem(.separator())
    let clickMuteMenu = NSMenu()
    let clickMuteMicrophoneItem = NSMenuItem(title: "Mute microphone", action: #selector(MenuHandler.setClickMuteMicrophone), keyEquivalent: "")
    clickMuteMicrophoneItem.target = menuHandler
    menuHandler.clickMuteMicrophoneItem = clickMuteMicrophoneItem
    clickMuteMenu.addItem(clickMuteMicrophoneItem)
    let clickMutePlaybackItem = NSMenuItem(title: "Mute playback", action: #selector(MenuHandler.setClickMutePlayback), keyEquivalent: "")
    clickMutePlaybackItem.target = menuHandler
    menuHandler.clickMutePlaybackItem = clickMutePlaybackItem
    clickMuteMenu.addItem(clickMutePlaybackItem)
    let clickMuteMicrophoneAndPlaybackItem = NSMenuItem(title: "Mute microphone and playback", action: #selector(MenuHandler.setClickMuteMicrophoneAndPlayback), keyEquivalent: "")
    clickMuteMicrophoneAndPlaybackItem.target = menuHandler
    menuHandler.clickMuteMicrophoneAndPlaybackItem = clickMuteMicrophoneAndPlaybackItem
    clickMuteMenu.addItem(clickMuteMicrophoneAndPlaybackItem)
    let clickMuteSub = NSMenuItem(title: "Mute", action: nil, keyEquivalent: "")
    clickMuteSub.submenu = clickMuteMenu
    menuHandler.clickMuteMenuItem = clickMuteSub
    clickMenu.addItem(clickMuteSub)
    clickMenu.addItem(.separator())
    let clickPlayPauseItem = NSMenuItem(title: "Play/Pause", action: #selector(MenuHandler.setClickPlayPause), keyEquivalent: "")
    clickPlayPauseItem.target = menuHandler
    menuHandler.clickPlayPauseItem = clickPlayPauseItem
    clickMenu.addItem(clickPlayPauseItem)
    let clickCustomItem = NSMenuItem(title: "Custom Keypress...", action: #selector(MenuHandler.setClickCustom), keyEquivalent: "")
    clickCustomItem.target = menuHandler
    menuHandler.clickCustomItem = clickCustomItem
    clickMenu.addItem(clickCustomItem)
    let clickSub = NSMenuItem(title: "Click", action: nil, keyEquivalent: "")
    clickSub.submenu = clickMenu
    menu.addItem(clickSub)

    let doubleClickMenu = NSMenu()
    let doubleClickNoneItem = NSMenuItem(title: "None", action: #selector(MenuHandler.setDoubleClickNone), keyEquivalent: "")
    doubleClickNoneItem.target = menuHandler
    menuHandler.doubleClickNoneItem = doubleClickNoneItem
    doubleClickMenu.addItem(doubleClickNoneItem)
    let doubleClickLeftClickItem = NSMenuItem(title: "Left-click", action: #selector(MenuHandler.setDoubleClickLeftClick), keyEquivalent: "")
    doubleClickLeftClickItem.target = menuHandler
    menuHandler.doubleClickLeftClickItem = doubleClickLeftClickItem
    doubleClickMenu.addItem(doubleClickLeftClickItem)
    let doubleClickRightClickItem = NSMenuItem(title: "Right-click", action: #selector(MenuHandler.setDoubleClickRightClick), keyEquivalent: "")
    doubleClickRightClickItem.target = menuHandler
    menuHandler.doubleClickRightClickItem = doubleClickRightClickItem
    doubleClickMenu.addItem(doubleClickRightClickItem)
    doubleClickMenu.addItem(.separator())
    let doubleClickMuteMenu = NSMenu()
    let doubleClickMuteMicrophoneItem = NSMenuItem(title: "Mute microphone", action: #selector(MenuHandler.setDoubleClickMuteMicrophone), keyEquivalent: "")
    doubleClickMuteMicrophoneItem.target = menuHandler
    menuHandler.doubleClickMuteMicrophoneItem = doubleClickMuteMicrophoneItem
    doubleClickMuteMenu.addItem(doubleClickMuteMicrophoneItem)
    let doubleClickMutePlaybackItem = NSMenuItem(title: "Mute playback", action: #selector(MenuHandler.setDoubleClickMutePlayback), keyEquivalent: "")
    doubleClickMutePlaybackItem.target = menuHandler
    menuHandler.doubleClickMutePlaybackItem = doubleClickMutePlaybackItem
    doubleClickMuteMenu.addItem(doubleClickMutePlaybackItem)
    let doubleClickMuteMicrophoneAndPlaybackItem = NSMenuItem(title: "Mute microphone and playback", action: #selector(MenuHandler.setDoubleClickMuteMicrophoneAndPlayback), keyEquivalent: "")
    doubleClickMuteMicrophoneAndPlaybackItem.target = menuHandler
    menuHandler.doubleClickMuteMicrophoneAndPlaybackItem = doubleClickMuteMicrophoneAndPlaybackItem
    doubleClickMuteMenu.addItem(doubleClickMuteMicrophoneAndPlaybackItem)
    let doubleClickMuteSub = NSMenuItem(title: "Mute", action: nil, keyEquivalent: "")
    doubleClickMuteSub.submenu = doubleClickMuteMenu
    menuHandler.doubleClickMuteMenuItem = doubleClickMuteSub
    doubleClickMenu.addItem(doubleClickMuteSub)
    doubleClickMenu.addItem(.separator())
    let doubleClickPlayPauseItem = NSMenuItem(title: "Play/Pause", action: #selector(MenuHandler.setDoubleClickPlayPause), keyEquivalent: "")
    doubleClickPlayPauseItem.target = menuHandler
    menuHandler.doubleClickPlayPauseItem = doubleClickPlayPauseItem
    doubleClickMenu.addItem(doubleClickPlayPauseItem)
    let doubleClickCustomItem = NSMenuItem(title: "Custom Keypress...", action: #selector(MenuHandler.setDoubleClickCustom), keyEquivalent: "")
    doubleClickCustomItem.target = menuHandler
    menuHandler.doubleClickCustomItem = doubleClickCustomItem
    doubleClickMenu.addItem(doubleClickCustomItem)
    let doubleClickSub = NSMenuItem(title: "Double-click", action: nil, keyEquivalent: "")
    doubleClickSub.submenu = doubleClickMenu
    menu.addItem(doubleClickSub)

    let longPressMenu = NSMenu()
    let longPressRightItem = NSMenuItem(title: "Right-click", action: #selector(MenuHandler.setLongPressRightClick), keyEquivalent: "")
    longPressRightItem.target = menuHandler
    menuHandler.longPressRightItem = longPressRightItem
    longPressMenu.addItem(longPressRightItem)
    let longPressLeftItem = NSMenuItem(title: "Left-click", action: #selector(MenuHandler.setLongPressLeftClick), keyEquivalent: "")
    longPressLeftItem.target = menuHandler
    menuHandler.longPressLeftItem = longPressLeftItem
    longPressMenu.addItem(longPressLeftItem)
    let longPressDoubleItem = NSMenuItem(title: "Double-click", action: #selector(MenuHandler.setLongPressDoubleClick), keyEquivalent: "")
    longPressDoubleItem.target = menuHandler
    menuHandler.longPressDoubleItem = longPressDoubleItem
    longPressMenu.addItem(longPressDoubleItem)
    longPressMenu.addItem(.separator())
    let longPressMuteMicrophoneItem = NSMenuItem(title: "Mute microphone", action: #selector(MenuHandler.setLongPressMuteMicrophone), keyEquivalent: "")
    longPressMuteMicrophoneItem.target = menuHandler
    menuHandler.longPressMuteMicrophoneItem = longPressMuteMicrophoneItem
    longPressMenu.addItem(longPressMuteMicrophoneItem)
    let longPressMutePlaybackItem = NSMenuItem(title: "Mute playback", action: #selector(MenuHandler.setLongPressMutePlayback), keyEquivalent: "")
    longPressMutePlaybackItem.target = menuHandler
    menuHandler.longPressMutePlaybackItem = longPressMutePlaybackItem
    longPressMenu.addItem(longPressMutePlaybackItem)
    let longPressMuteMicrophoneAndPlaybackItem = NSMenuItem(title: "Mute microphone and playback", action: #selector(MenuHandler.setLongPressMuteMicrophoneAndPlayback), keyEquivalent: "")
    longPressMuteMicrophoneAndPlaybackItem.target = menuHandler
    menuHandler.longPressMuteMicrophoneAndPlaybackItem = longPressMuteMicrophoneAndPlaybackItem
    longPressMenu.addItem(longPressMuteMicrophoneAndPlaybackItem)
    longPressMenu.addItem(.separator())

    let toggleModeMenu = NSMenu()
    let toggleAudioScrollItem = NSMenuItem(title: ModeTogglePair.audioScroll.title, action: #selector(MenuHandler.setLongPressToggleAudioScroll), keyEquivalent: "")
    toggleAudioScrollItem.target = menuHandler
    menuHandler.longPressToggleAudioScrollItem = toggleAudioScrollItem
    toggleModeMenu.addItem(toggleAudioScrollItem)
    let toggleAudioKeypressItem = NSMenuItem(title: ModeTogglePair.audioKeypress.title, action: #selector(MenuHandler.setLongPressToggleAudioKeypress), keyEquivalent: "")
    toggleAudioKeypressItem.target = menuHandler
    menuHandler.longPressToggleAudioKeypressItem = toggleAudioKeypressItem
    toggleModeMenu.addItem(toggleAudioKeypressItem)
    let toggleScrollKeypressItem = NSMenuItem(title: ModeTogglePair.scrollKeypress.title, action: #selector(MenuHandler.setLongPressToggleScrollKeypress), keyEquivalent: "")
    toggleScrollKeypressItem.target = menuHandler
    menuHandler.longPressToggleScrollKeypressItem = toggleScrollKeypressItem
    toggleModeMenu.addItem(toggleScrollKeypressItem)
    let toggleModeSub = NSMenuItem(title: "Toggle Mode", action: nil, keyEquivalent: "")
    toggleModeSub.submenu = toggleModeMenu
    menuHandler.longPressToggleModeItem = toggleModeSub
    longPressMenu.addItem(toggleModeSub)

    let longPressFineScrollItem = NSMenuItem(title: "Toggle fine/coarse scrolling", action: #selector(MenuHandler.setLongPressFineScroll), keyEquivalent: "")
    longPressFineScrollItem.target = menuHandler
    menuHandler.longPressFineScrollItem = longPressFineScrollItem
    longPressMenu.addItem(longPressFineScrollItem)
    let longPressRunScriptItem = NSMenuItem(title: "Run script", action: #selector(MenuHandler.setLongPressRunScript), keyEquivalent: "")
    longPressRunScriptItem.target = menuHandler
    menuHandler.longPressRunScriptItem = longPressRunScriptItem
    longPressMenu.addItem(longPressRunScriptItem)
    // Hold Key lives here, not as its own top-level menu, since it preempts Long press
    // entirely (a long press is itself a hold). Choosing any other item in this menu clears
    // it (see setLongPressAction); there's no separate "None" -- picking a different action
    // is how you turn Hold Key back off, same as with Custom Keypress above.
    let holdKeyCaptureItem = NSMenuItem(title: "Hold Key While Pressed...", action: #selector(MenuHandler.setHoldKeyCapture), keyEquivalent: "")
    holdKeyCaptureItem.target = menuHandler
    menuHandler.holdKeyCaptureItem = holdKeyCaptureItem
    longPressMenu.addItem(holdKeyCaptureItem)
    let longPressCustomItem = NSMenuItem(title: "Custom Keypress...", action: #selector(MenuHandler.setLongPressCustom), keyEquivalent: "")
    longPressCustomItem.target = menuHandler
    menuHandler.longPressCustomItem = longPressCustomItem
    longPressMenu.addItem(longPressCustomItem)
    let longPressSub = NSMenuItem(title: "Long press", action: nil, keyEquivalent: "")
    longPressSub.submenu = longPressMenu
    menu.addItem(longPressSub)

    menu.addItem(NSMenuItem.separator())

    // LED submenu, like Griffin's original Light settings. Settings nest under the mode they
    // belong to (Resting Brightness > Off / Brightness, Pulse > Pulse Speed).
    // Track System Volume remains a plain clickable item.
    let ledMenu = NSMenu()
    for mode in LEDMode.allCases {
        let item = NSMenuItem(title: mode.title, action: nil, keyEquivalent: "")
        item.representedObject = mode.rawValue
        switch mode {
        case .alwaysOn:
            let brightnessMenu = NSMenu()
            let offItem = NSMenuItem(title: LEDMode.off.title, action: #selector(MenuHandler.selectLEDMode(_:)), keyEquivalent: "")
            offItem.target = menuHandler
            offItem.representedObject = LEDMode.off.rawValue
            menuHandler.ledModeItems[.off] = offItem
            brightnessMenu.addItem(offItem)
            brightnessMenu.addItem(NSMenuItem.separator())
            for level in LEDBrightness.allCases {
                let sub = NSMenuItem(title: level.title, action: #selector(MenuHandler.selectLEDBrightness(_:)), keyEquivalent: "")
                sub.target = menuHandler
                sub.representedObject = Int(level.rawValue)
                menuHandler.ledBrightnessItems[level] = sub
                brightnessMenu.addItem(sub)
            }
            item.submenu = brightnessMenu
        case .pulse:
            let pulseSpeedMenu = NSMenu()
            for speed in LEDPulseSpeed.allCases {
                let sub = NSMenuItem(title: speed.title, action: #selector(MenuHandler.selectLEDPulseSpeed(_:)), keyEquivalent: "")
                sub.target = menuHandler
                sub.representedObject = speed.rawValue
                menuHandler.ledPulseSpeedItems[speed] = sub
                pulseSpeedMenu.addItem(sub)
            }
            item.submenu = pulseSpeedMenu
        case .off:
            continue
        case .trackVolume:
            item.action = #selector(MenuHandler.selectLEDMode(_:))
            item.target = menuHandler
        }
        menuHandler.ledModeItems[mode] = item
        ledMenu.addItem(item)
        if mode == .alwaysOn {
            let ledVUMeterItem = NSMenuItem(title: "VU Meter", action: #selector(MenuHandler.toggleVUMeter), keyEquivalent: "")
            ledVUMeterItem.target = menuHandler
            menuHandler.ledVUMeterItem = ledVUMeterItem
            ledMenu.addItem(ledVUMeterItem)
        }
    }

    let ledSub = NSMenuItem(title: "LED", action: nil, keyEquivalent: "")
    ledSub.submenu = ledMenu
    menu.addItem(ledSub)

    let configScriptsItem = NSMenuItem(title: "Configure Scripts...", action: #selector(MenuHandler.configureScripts), keyEquivalent: "")
    configScriptsItem.target = menuHandler
    menu.addItem(configScriptsItem)

    let configAppsItem = NSMenuItem(title: "Configure Applications...", action: #selector(MenuHandler.configureApplications), keyEquivalent: "")
    configAppsItem.target = menuHandler
    menu.addItem(configAppsItem)

    menu.addItem(updateAvailableItem)

    menu.addItem(NSMenuItem.separator())

    let helpItem = NSMenuItem(title: "Help...", action: #selector(MenuHandler.showHelp), keyEquivalent: "")
    helpItem.target = menuHandler
    if let helpIcon = NSImage(systemSymbolName: "questionmark.circle", accessibilityDescription: nil) {
        helpItem.image = helpIcon
    }
    menu.addItem(helpItem)

    let quitItem = NSMenuItem(title: "Quit PowerMate Agent", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
    quitItem.target = NSApp
    menu.addItem(quitItem)

    statusItem.menu = menu
    menuHandler.updateMenuState()
}
