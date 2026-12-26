import CoreGraphics
import Foundation
// ui move x y | click x y | dbl x y | rclick x y | drag x1 y1 x2 y2 [opt]（opt = 按住 Option）
let a = CommandLine.arguments, n = { (i: Int) in CGFloat(Double(a[i])!) }
let src = CGEventSource(stateID: .hidSystemState)
func ev(_ t: CGEventType, _ p: CGPoint, _ b: CGMouseButton = .left, _ f: CGEventFlags = [], _ c: Int64 = 1) {
  let e = CGEvent(mouseEventSource: src, mouseType: t, mouseCursorPosition: p, mouseButton: b)!
  e.flags = f; e.setIntegerValueField(.mouseEventClickState, value: c); e.post(tap: .cghidEventTap); usleep(60000)
}
let p = CGPoint(x: n(2), y: n(3))
switch a[1] {
case "move": ev(.mouseMoved, p)
case "click": ev(.mouseMoved, p); ev(.leftMouseDown, p); ev(.leftMouseUp, p)
case "dbl": ev(.mouseMoved, p); ev(.leftMouseDown, p); ev(.leftMouseUp, p); ev(.leftMouseDown, p, .left, [], 2); ev(.leftMouseUp, p, .left, [], 2)
case "rclick": ev(.mouseMoved, p); ev(.rightMouseDown, p, .right); ev(.rightMouseUp, p, .right)
case "drag":
  let q = CGPoint(x: n(4), y: n(5)), f: CGEventFlags = a.count > 6 ? .maskAlternate : []
  if a.count > 6 { CGEvent(keyboardEventSource: src, virtualKey: 58, keyDown: true)!.post(tap: .cghidEventTap) }
  ev(.mouseMoved, p); ev(.leftMouseDown, p); usleep(400000)
  for i in 1...30 { let t = CGFloat(i) / 30; ev(.leftMouseDragged, CGPoint(x: p.x + (q.x - p.x) * t, y: p.y + (q.y - p.y) * t), .left, f) }
  usleep(900000); ev(.leftMouseUp, q, .left, f); usleep(300000)
  if a.count > 6 { CGEvent(keyboardEventSource: src, virtualKey: 58, keyDown: false)!.post(tap: .cghidEventTap) }
default: break
}
