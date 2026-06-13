import Cocoa

class TransparentWindow: NSWindow {
    
    var windowID: CGWindowID {
        .init(windowNumber)
    }
    override var canBecomeKey: Bool {
        return true
    }
        
        // メインウィンドウになれるようにする
    override var canBecomeMain: Bool {
        return true
    }
    // 透明ウィンドウをよしなに作ってくれる
    init(contentViewController: NSViewController) {
        let contentRect = contentViewController.view.frame
        
        // ① 最初から .borderless を指定する
        let styleMask: NSWindow.StyleMask = [.borderless]
        let backingType: NSWindow.BackingStoreType = .buffered
        
        super.init(contentRect: contentRect, styleMask: styleMask, backing: backingType, defer: false)
        
        self.contentViewController = contentViewController // VCを設定
        self.tabbingMode = .disallowed // タブでなく毎回新規ウィンドウで開く
        self.hasShadow = false // ウィンドウに影をつけない
        self.isOpaque = false // ウィンドウを透明にする
        
        // ② ウィンドウレベルをよりシンプルに指定
        self.level = .statusBar
        
        self.collectionBehavior = [
            .canJoinAllSpaces,      // 全ての仮想デスクトップで表示
            .fullScreenAuxiliary           // Cmd + Tab のアプリケーション切り替えにこのウィンドウを出さない(裏方にする)
        ]
        
        // ③ 背景色を .clear で指定
        self.backgroundColor = .clear
        
        // self.ignoresMouseEvents = true
    }
}
