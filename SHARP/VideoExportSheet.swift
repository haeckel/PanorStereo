import SwiftUI
import StereoStudioCore

struct VideoExportSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var exporter: VideoExporter
    @ObservedObject var perFrame3DExporter: PanorStereoPerFrame3DExporter
    var isPerFrame3DMode: Bool = false
    
    // Binding to WebView signals
    @Binding var exportFrameSignal: Int
    @Binding var exportProgress: Double
    @Binding var exportPreset: String

    private var activeProgress: Double {
        isPerFrame3DMode ? perFrame3DExporter.progress : exporter.progress
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("video_exporting_title")
                    .font(.headline)
                Spacer()
                if isPerFrame3DMode && !perFrame3DExporter.activeEngineName.isEmpty {
                    Text(perFrame3DExporter.activeEngineName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
            
            Divider()
            
            VStack(spacing: 16) {
                ProgressView("video_rendering_msg", value: activeProgress, total: 1.0)
                    .progressViewStyle(.linear)
                
                HStack {
                    Text("\(Int(activeProgress * 100))%")
                        .font(.subheadline.bold())
                    Spacer()
                    if isPerFrame3DMode {
                        Text("\(perFrame3DExporter.currentFrame) / \(perFrame3DExporter.totalFrames) フレーム")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    } else {
                        Text("video_frame_captured")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                if isPerFrame3DMode && perFrame3DExporter.currentFPS > 0.05 {
                    let remainingFrames = max(0, perFrame3DExporter.totalFrames - perFrame3DExporter.currentFrame)
                    let etaSeconds = Int((Double(remainingFrames) / perFrame3DExporter.currentFPS).rounded())
                    HStack {
                        Text(String(format: "処理速度: %.1f fps", perFrame3DExporter.currentFPS))
                        Spacer()
                        Text("残り約 \(etaSeconds) 秒")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
            .padding(32)
            
            Divider()
            
            Button("video_cancel_export") {
                if isPerFrame3DMode {
                    perFrame3DExporter.cancelExport()
                } else {
                    exporter.cancelExport()
                }
                dismiss()
            }
            .padding()
        }
        .frame(width: 380, height: isPerFrame3DMode ? 270 : 250)
        .onAppear {
            guard !isPerFrame3DMode else { return }
            print("[VideoExportSheet] 🎬 Appeared. isExporting=\(exporter.isExporting), progress=\(exportProgress), frameSignal=\(exportFrameSignal)")
            // Safeguard: If first frame notification was lost during sheet presentation, re-kick after 0.5s
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if exporter.isExporting && exportProgress == 0.0 {
                    print("[VideoExportSheet] ⚠️ Re-triggering first frame signal (current: \(exportFrameSignal))")
                    exportFrameSignal += 1
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("FrameCaptured"))) { notification in
            guard !isPerFrame3DMode else { return }
            if let image = notification.object as? NSImage {
                handleFrameCaptured(image: image)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SpatialFrameCaptured"))) { notification in
            guard !isPerFrame3DMode else { return }
            if let images = notification.object as? [NSImage], images.count == 2 {
                handleSpatialFrameCaptured(left: images[0], right: images[1])
            }
        }
    }
    
    // This is called when a frame is captured by MetalSceneView
    func handleFrameCaptured(image: NSImage) {
        if exporter.isExporting {
            exporter.appendFrame(image: image)
            if exporter.isExporting { // If not finished
                triggerNextFrame()
            }
        }
    }
    
    func handleSpatialFrameCaptured(left: NSImage, right: NSImage) {
        if exporter.isExporting {
            exporter.appendSpatialFrame(leftImage: left, rightImage: right)
            if exporter.isExporting { // If not finished
                triggerNextFrame()
            }
        }
    }
    
    private func triggerNextFrame() {
        // exportPreset is already set in Sidebar
        DispatchQueue.main.async {
            self.exportProgress = self.exporter.progress
            self.exportFrameSignal += 1
        }
    }
}

struct SectionView<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundColor(.secondary)
            content
        }
    }
}

struct PerFrame3DPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: NSImage?
    let infoText: String

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Label("フレーム毎 AI 3D 試写プレビュー", systemImage: "eye.fill")
                    .font(.headline)
                Spacer()
                if !infoText.isEmpty {
                    Text(infoText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color.secondary.opacity(0.1))

            Divider()

            if let image {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black)
                    .padding(12)
            } else {
                Spacer()
                Text("プレビュー画像を生成できませんでした。")
                    .foregroundColor(.secondary)
                Spacer()
            }

            Divider()

            HStack {
                Text("※ 選択中の立体視方式・ステレオベース・ウィンドウ位置で 1 フレーム試写した結果です")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button("閉じる") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                .buttonStyle(.borderedProminent)
                .tint(.brightTeal)
            }
            .padding()
        }
        .frame(minWidth: 720, minHeight: 520)
    }
}
