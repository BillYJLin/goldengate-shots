import Carbon
// 加入注音輸入法，等同在設定裡按「＋」
let all = TISCreateInputSourceList(nil, true).takeRetainedValue() as! [TISInputSource]
for s in all { let id = Unmanaged<CFString>.fromOpaque(TISGetInputSourceProperty(s, kTISPropertyInputSourceID)).takeUnretainedValue() as String
  if id == "com.apple.inputmethod.TCIM" || id == "com.apple.inputmethod.TCIM.Zhuyin" || id == "com.apple.keylayout.ABC" { print(id, TISEnableInputSource(s)) } }
