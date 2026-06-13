// ContentView.swift
import SwiftUI

struct ContentView: View {
    @State private var tracker = MouseTracker()
    
    // レンズのパラメータ
    let lensRadius: CGFloat = 200.0
    let lensZoom: CGFloat = 1.5

    var body: some View {
        ZStack {
            Color.clear
            
            // テスト用の背景（実際はここにScreenCaptureKitの映像を流し込みます）
            GridBackground()
            
            // 視認用の中央マーカー（無くても可）
            Circle()
                .stroke(Color.red.opacity(0.5), lineWidth: 2)
                .frame(width: lensRadius * 2, height: lensRadius * 2)
                .position(tracker.mouseLocation)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // iOS 17 / macOS 14 以降で使えるMetalシェーダの直接適用
        .distortionEffect(
            ShaderLibrary.fisheyeLens(
                .float2(tracker.mouseLocation),
                .float(lensRadius),
                .float(lensZoom)
            ),
            maxSampleOffset: .zero
        )
        .ignoresSafeArea()
    }
}

// 効果を確認しやすくするためのテスト用グリッド
struct GridBackground: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let width = geo.size.width
                let height = geo.size.height
                let step: CGFloat = 40
                
                for x in stride(from: 0, through: width, by: step) {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: height))
                }
                for y in stride(from: 0, through: height, by: step) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: width, y: y))
                }
            }
            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        }
    }
}