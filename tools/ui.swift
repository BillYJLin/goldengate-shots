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
case "scroll":
  ev(.mouseMoved, p); for _ in 1...Int(n(5)) { CGEvent(scrollWheelEvent2Source: src, units: .pixel, wheelCount: 1, wheel1: Int32(n(4)), wheel2: 0, wheel3: 0)!.post(tap: .cghidEventTap); usleep(20000) }
case "drag":
  let q = CGPoint(x: n(4), y: n(5)), f: CGEventFlags = a.count > 6 ? .maskAlternate : []
  if a.count > 6 { CGEvent(keyboardEventSource: src, virtualKey: 58, keyDown: true)!.post(tap: .cghidEventTap) }
  ev(.mouseMoved, p); ev(.leftMouseDown, p); usleep(700000)
  var last = p
  for i in 1...45 { // 帶上位移量，Finder 才認得是拖曳
    let t = CGFloat(i) / 45, c = CGPoint(x: p.x + (q.x - p.x) * t, y: p.y + (q.y - p.y) * t)
    let e = CGEvent(mouseEventSource: src, mouseType: .leftMouseDragged, mouseCursorPosition: c, mouseButton: .left)!
    e.flags = f; e.setIntegerValueField(.mouseEventDeltaX, value: Int64(c.x - last.x)); e.setIntegerValueField(.mouseEventDeltaY, value: Int64(c.y - last.y)); e.setDoubleValueField(.mouseEventPressure, value: 1); e.post(tap: .cghidEventTap); usleep(25000); last = c
  }
  usleep(900000); ev(.leftMouseUp, q, .left, f); usleep(300000)
  if a.count > 6 { CGEvent(keyboardEventSource: src, virtualKey: 58, keyDown: false)!.post(tap: .cghidEventTap) }
default: break
}
