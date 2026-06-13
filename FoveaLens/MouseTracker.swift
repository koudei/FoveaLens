// MouseTracker.swift
import Cocoa
import SwiftUI

@Observable
class MouseTracker {
    var mouseLocation: CGPoint = .zero
    private var monitor: Any?

    init() {
        // グローバルなマウス移動イベントを監視
        monitor = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            guard let self = self, let screen = NSScreen.main else { return }
            
            let location = NSEvent.mouseLocation
            // AppKit(左下原点)からSwiftUI(左上原点)への座標変換
            self.mouseLocation = CGPoint(x: location.x, y: screen.frame.height - location.y)
        }
    }
    
    deinit {
        if let monitor = monitor {
            NSEvent.removeMonitor(monitor)
        }
    }
}