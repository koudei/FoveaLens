import MetalKit
import CoreMedia
import VideoToolbox

class LensRenderer: NSObject, MTKViewDelegate {
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    var pipelineState: MTLRenderPipelineState!
    var textureCache: CVMetalTextureCache!
    
    var currentTexture: MTLTexture?
    var mouseLocation: CGPoint = .zero
    var lensRadius: Float = 200.0
    var lensZoom: Float = 1.5
    
    override init() {
        self.device = MTLCreateSystemDefaultDevice()!
        self.commandQueue = device.makeCommandQueue()!
        super.init()
        
        // テクスチャキャッシュの初期化（ゼロコピー変換用）
        CVMetalTextureCacheCreate(kCFAllocatorDefault, nil, device, nil, &textureCache)
        
        // パイプラインの構築
        let library = device.makeDefaultLibrary()!
        let desc = MTLRenderPipelineDescriptor()
        desc.vertexFunction = library.makeFunction(name: "vertexMain")
        desc.fragmentFunction = library.makeFunction(name: "fragmentMain")
        desc.colorAttachments[0].pixelFormat = .bgra8Unorm // ScreenCaptureKitの出力に合わせる
        
        pipelineState = try! device.makeRenderPipelineState(descriptor: desc)
    }
    
    // ScreenCaptureManagerのデリゲートから呼ばれるメソッド
    func updateTexture(from sampleBuffer: CMSampleBuffer) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        
        var cvTextureOut: CVMetalTexture?
        CVMetalTextureCacheCreateTextureFromImage(kCFAllocatorDefault, textureCache, pixelBuffer, nil, .bgra8Unorm, width, height, 0, &cvTextureOut)
        
        guard let cvTex = cvTextureOut, let texture = CVMetalTextureGetTexture(cvTex) else { return }
        self.currentTexture = texture
    }
    
    func draw(in view: MTKView) {
        guard let texture = currentTexture,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: view.currentRenderPassDescriptor!) else { return }
        
        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentTexture(texture, index: 0)
        
        // パラメータをバッファとしてGPUへ渡す
        var mousePos = SIMD2<Float>(Float(mouseLocation.x), Float(mouseLocation.y))
        var r = lensRadius
        var z = lensZoom
        
        encoder.setFragmentBytes(&mousePos, length: MemoryLayout<SIMD2<Float>>.stride, index: 0)
        encoder.setFragmentBytes(&r, length: MemoryLayout<Float>.stride, index: 1)
        encoder.setFragmentBytes(&z, length: MemoryLayout<Float>.stride, index: 2)
        
        // TriangleStripでクアッド（四角形）を描画
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
    
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
}