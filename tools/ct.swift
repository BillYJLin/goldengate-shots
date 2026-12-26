import CoreGraphics
import Foundation
// 按住 ⌘ 再按 Tab，趁切換列還在時拍照
let s = CGEventSource(stateID: .hidSystemState)
func k(_ c: CGKeyCode, _ d: Bool, _ f: CGEventFlags) { let e = CGEvent(keyboardEventSource: s, virtualKey: c, keyDown: d)!; e.flags = f; e.post(tap: .cghidEventTap); usleep(120000) }
k(55, true, .maskCommand); k(48, true, .maskCommand); k(48, false, .maskCommand); sleep(1)
let p = Process(); p.launchPath = "/usr/sbin/screencapture"; p.arguments = ["-x", CommandLine.arguments[1]]; p.launch(); p.waitUntilExit()
k(53, true, .maskCommand); k(53, false, .maskCommand); k(55, false, [])
