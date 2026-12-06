import Foundation
import AppKit

// MARK: - LED queue

// LED updates run on a background queue so they never block the main run loop (where HID
// reports are delivered); blocking the main loop was causing scroll to pause then resume.
let ledQueue = DispatchQueue(label: "com.powermate.agent.led", qos: .utility)

// MARK: - LED mode

// The LED's resting behavior, chosen in the LED submenu. Mirrors the options of Griffin's
// original PowerMate software: Off, Resting Brightness, Track System Volume, Pulse.
//
// - off:         LED stays dark.
// - alwaysOn:    steady at the chosen brightness. Turning-throb, button flash, mode-change flash
//                and the VU meter only run in this mode, exactly as they did before LED modes.
// - trackVolume: brightness follows the system output volume alone (0% = dark, 100% = full,
//                as Griffin's original did; issue #53); muted = dark. Brightness doesn't apply. Transient effects are suppressed so they don't fight the volume.
// - pulse:       the device's own hardware pulse ("breathing"), at the chosen pulse speed.
enum LEDMode: String, CaseIterable {
    case off, alwaysOn, trackVolume, pulse

    var title: String {
        switch self {
        case .off:         return "Off"
        case .alwaysOn:    return "Resting Brightness"
        case .trackVolume: return "Track System Volume"
        case .pulse:       return "Pulse"
        }
    }
}

/// Brightness steps offered in the menu. `low` (80) is the level the app has always used.
enum LEDBrightness: UInt8, CaseIterable {
    case min = 20, low = 80, medium = 140, high = 200, max = 255

    var title: String {
        switch self {
        case .min:    return "Min"
        case .low:    return "Low"
        case .medium: return "Medium"
        case .high:   return "High"
        case .max:    return "Max"
        }
    }
}

/// Pulse speed, mapped onto the device's pulse-mode command (op 0 = slower by arg,
/// op 1 = normal, op 2 = faster by arg; see PowerMateLEDSetPulseMode).
enum LEDPulseSpeed: String, CaseIterable {
    case slowest, slower, normal, faster

    var title: String {
        switch self {
        case .slowest: return "Slowest"
        case .slower:  return "Slower"
        case .normal:  return "Normal"
        case .faster:  return "Faster"
        }
    }

    var command: (op: UInt8, arg: UInt8) {
        switch self {
        case .slowest: return (0, 8)
        case .slower:  return (0, 3)
        case .normal:  return (1, 0)
        case .faster:  return (2, 3)
        }
    }
}

// MARK: - LED persistent state

let kLEDMode       = "ledMode"
let kLEDBrightness = "ledBrightness"
let kLEDPulseSpeed = "ledPulseSpeed"

// Migrates the 1.0.21 "LED Light" checkmark (kLEDEnabled): unchecked becomes Off, else Always On.
var ledMode: LEDMode = {
    if let raw = defaults.string(forKey: kLEDMode), let mode = LEDMode(rawValue: raw) { return mode }
    let legacyEnabled = defaults.object(forKey: kLEDEnabled) == nil ? true : defaults.bool(forKey: kLEDEnabled)
    return legacyEnabled ? .alwaysOn : .off
}()

var ledBrightness: LEDBrightness =
    LEDBrightness(rawValue: UInt8(clamping: defaults.object(forKey: kLEDBrightness) as? Int ?? 80)) ?? .low

var ledPulseSpeed: LEDPulseSpeed =
    defaults.string(forKey: kLEDPulseSpeed).flatMap(LEDPulseSpeed.init(rawValue:)) ?? .normal

/// Kept for existing call sites: true unless the LED is Off.
var ledEnabled: Bool { ledMode != .off }

func setLEDMode(_ mode: LEDMode) {
    ledMode = mode
    defaults.set(mode.rawValue, forKey: kLEDMode)
    // Keep the 1.0.21 key in sync so downgrading still honors "off".
    defaults.set(mode != .off, forKey: kLEDEnabled)
    restLED()
}

func setLEDBrightnessLevel(_ level: LEDBrightness) {
    ledBrightness = level
    defaults.set(Int(level.rawValue), forKey: kLEDBrightness)
    restLED()
}

func setLEDPulseSpeed(_ speed: LEDPulseSpeed) {
    ledPulseSpeed = speed
    defaults.set(speed.rawValue, forKey: kLEDPulseSpeed)
    restLED()
}

// MARK: - Sending LED values

/// Transient LED value (throb, button flash, VU meter). Only shown in Always On;
/// Off forces 0; Track System Volume and Pulse ignore it so they aren't overwritten.
func setLEDOffMain(_ value: UInt8) {
    switch ledMode {
    case .off:
        ledQueue.async { _ = driver.setLEDBrightness(0) }
    case .alwaysOn:
        ledQueue.async { _ = driver.setLEDBrightness(value) }
    case .trackVolume, .pulse:
        break
    }
}

/// Puts the LED into its resting state for the current mode. Call wherever the app used to
/// send the fixed idle level (80): on connect, after a throb or button press, on mode changes.
func restLED() {
    stopVolumeTracking()
    guard driver.isConnected else { return }
    switch ledMode {
    case .off:
        ledQueue.async {
            _ = driver.setLEDPulseAwake(false)
            _ = driver.setLEDBrightness(0)
        }
    case .alwaysOn:
        let level = ledBrightness.rawValue
        ledQueue.async {
            _ = driver.setLEDPulseAwake(false)
            _ = driver.setLEDBrightness(level)
        }
    case .trackVolume:
        ledQueue.async { _ = driver.setLEDPulseAwake(false) }
        startVolumeTracking()
    case .pulse:
        let cmd = ledPulseSpeed.command
        ledQueue.async {
            _ = driver.setLEDPulseMode(table: 0, op: cmd.op, arg: cmd.arg)
            _ = driver.setLEDPulseAwake(true)
        }
    }
}

/// Synchronously darkens the LED and stops any hardware pulse. Used before releasing the
/// device on display sleep, so a pulse doesn't keep running with nobody driving it.
func darkenLEDNow() {
    stopVolumeTracking()
    ledQueue.sync {
        _ = driver.setLEDPulseAwake(false)
        _ = driver.setLEDBrightness(0)
    }
}

// MARK: - Track System Volume

// Polls the default output device's volume and mute 5x a second and only writes to the LED
// when the level actually changes. Polling (rather than CoreAudio property listeners) keeps
// it simple across output-device switches; each poll is two cheap property reads.
private var volumeTimer: Timer?
private var lastVolumeLED: Int = -1

private func startVolumeTracking() {
    lastVolumeLED = -1
    updateVolumeLED()
    volumeTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in updateVolumeLED() }
}

private func stopVolumeTracking() {
    volumeTimer?.invalidate()
    volumeTimer = nil
}

private func updateVolumeLED() {
    guard driver.isConnected, ledMode == .trackVolume else { return }
    let volume = currentOutputVolume() ?? 0
    let level: UInt8
    if isOutputMutedForLED() || volume <= 0 {
        level = 0
    } else {
        // Full volume = full brightness, with a small floor so quiet-but-not-muted stays visible.
        let scaled = Double(volume) * 255
        level = UInt8(max(8, min(255, scaled.rounded())))
    }
    guard Int(level) != lastVolumeLED else { return }
    lastVolumeLED = Int(level)
    ledQueue.async { _ = driver.setLEDBrightness(level) }
}

// MARK: - Throb animation

// Optional LED feedback: dim when idle, throb while turning, full brightness when button held.
var throbTimer: DispatchSourceTimer?
var smoothedThrobBrightness: Double = 80
private let throbPeriod: CFTimeInterval = 1.5
private let throbIdleTimeout: CFTimeInterval = 0.5
private let throbTick: CFTimeInterval = 0.025
private let throbSmooth: Double = 0.22

func startThrob() {
    lastRotationTime = CFAbsoluteTimeGetCurrent()
    guard throbTimer == nil, !audioMeterActive, ledMode == .alwaysOn else { return }
    let base = Double(ledBrightness.rawValue)
    smoothedThrobBrightness = base
    throbTimer = DispatchSource.makeTimerSource(queue: .main)
    throbTimer?.schedule(deadline: .now(), repeating: throbTick)
    throbTimer?.setEventHandler {
        guard driver.isConnected, !isButtonDown else { return }
        let now = CFAbsoluteTimeGetCurrent()
        if now - lastRotationTime > throbIdleTimeout {
            throbTimer?.cancel()
            throbTimer = nil
            restLED()
            return
        }
        // Throbs between the chosen resting brightness and full.
        let t = now.truncatingRemainder(dividingBy: throbPeriod) / throbPeriod
        let target = base + (255 - base) * (0.5 + 0.5 * sin(t * 2 * .pi))
        smoothedThrobBrightness += (target - smoothedThrobBrightness) * throbSmooth
        let value = UInt8(max(0, min(255, smoothedThrobBrightness.rounded())))
        setLEDOffMain(value)
    }
    throbTimer?.resume()
}
