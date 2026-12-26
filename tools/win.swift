import CoreGraphics
import Foundation
// 列出畫面上的視窗：id、App、標題、位置、圖層
let l = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as! [[String: Any]]
for w in l {
  let b = w[kCGWindowBounds as String] as! [String: Any]
  let f = { (k: String) in Int((b[k] as! NSNumber).doubleValue) }
  print("\(w[kCGWindowNumber as String]!)\t\(w[kCGWindowOwnerName as String] ?? "")\t\(w[kCGWindowName as String] ?? "")\t\(f("X")),\(f("Y")),\(f("Width")),\(f("Height"))\t\(w[kCGWindowLayer as String]!)")
}
