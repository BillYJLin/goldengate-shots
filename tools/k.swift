import CoreGraphics
import Foundation
// k 鍵碼 [cmd] [opt] [ctrl] [shift] [fn]
let a = CommandLine.arguments, s = CGEventSource(stateID: .hidSystemState); var f: CGEventFlags = []
let m: [String: (CGEventFlags, CGKeyCode)] = ["cmd": (.maskCommand, 55), "opt": (.maskAlternate, 58), "ctrl": (.maskControl, 59), "shift": (.maskShift, 56), "fn": (.maskSecondaryFn, 63)]
func post(_ c: CGKeyCode, _ d: Bool) { let e = CGEvent(keyboardEventSource: s, virtualKey: c, keyDown: d)!; e.flags = f; e.post(tap: .cghidEventTap); usleep(60000) }
for x in a.dropFirst(2) { f.insert(m[x]!.0); post(m[x]!.1, true) }
post(CGKeyCode(Int(a[1])!), true); post(CGKeyCode(Int(a[1])!), false)
for x in a.dropFirst(2).reversed() { f.remove(m[x]!.0); post(m[x]!.1, false) }
