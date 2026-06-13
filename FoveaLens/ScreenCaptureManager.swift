import Cocoa
import ScreenCaptureKit
import CoreMedia
import VideoToolbox

@Observable
class ScreenCaptureManager: NSObject, SCStreamOutput {
    var currentFrame: CGImage?
    private var stream: SCStream?
    
    func startCapture() async {
        do {
            // 取得可能なディスプレイやウィンドウの情報を取得（ここで初回はOSの画面収録許可ダイアログが出ます）
            let availableContent = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
            
            // メインディスプレイを取得
            guard let display = availableContent.displays.first else { return }
            
            // フィルターの作成（ディスプレイ全体を対象）
            let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
            
            // ストリーム設定
            let config = SCStreamConfiguration()
            config.width = display.width
            config.height = display.height
            config.showsCursor = false // キャプチャ映像内のカーソルを非表示（本物のカーソルと二重になるのを防ぐ）
            config.pixelFormat = kCVPixelFormatType_32BGRA
            config.minimumFrameInterval = CMTime(value: 1, timescale: 60) // 60fpsを目指す
            config.queueDepth = 3
            
            stream = SCStream(filter: filter, configuration: config, delegate: nil)
            
            // サンプルバッファ（映像フレーム）を受け取る専用のキュー
            let videoQueue = DispatchQueue(label: "com.transparentdemo.videocapture")
            try stream?.addStreamOutput(self, type: .screen, sampleHandlerQueue: videoQueue)
            
            try await stream?.startCapture()
            
        } catch {
            print("画面キャプチャの初期化に失敗しました: \(error.localizedDescription)")
        }
    }
    
    // SCStreamOutput デリゲートメソッド (毎フレーム呼ばれる)
    nonisolated func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        // CVPixelBuffer から CGImage への高速変換
        var cgImage: CGImage?
        VTCreateCGImageFromCVPixelBuffer(pixelBuffer, options: nil, imageOut: &cgImage)
        
        if let cgImage = cgImage {
            // UIの更新はメインスレッドで行う
            Task { @MainActor in
                self.currentFrame = cgImage
            }
        }
    }
}