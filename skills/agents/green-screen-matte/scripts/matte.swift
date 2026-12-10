import Foundation
import AVFoundation
import CoreML
import CoreImage
import Vision

// usage: matte <model.mlpackage> <input.mp4> <green.mp4> <matte.mp4> [maxFrames]
// env: START=seconds, MBPS=40, BG=r,g,b (0-255), UNITS=gpu, EVERY=300 (log interval), DEBUG_HOLES=1
let args = CommandLine.arguments
let modelPath = args[1], inPath = args[2], greenPath = args[3], mattePath = args[4]
let maxFrames = args.count > 5 ? Int(args[5])! : Int.max
let env = ProcessInfo.processInfo.environment
func fail(_ m: String) -> Never { FileHandle.standardError.write((m + "\n").data(using: .utf8)!); exit(1) }

let cfg = MLModelConfiguration()
// Neural Engine, not .all: Vision already uses the GPU, and sharing it was slower (18 vs 20 fps on MobileNetV3).
cfg.computeUnits = env["UNITS"] == "gpu" ? .cpuAndGPU : .cpuAndNeuralEngine
let model = try MLModel(contentsOf: try MLModel.compileModel(at: URL(fileURLWithPath: modelPath)), configuration: cfg)

let asset = AVURLAsset(url: URL(fileURLWithPath: inPath))
let track = try await asset.loadTracks(withMediaType: .video)[0]
let (size, transform) = try await track.load(.naturalSize, .preferredTransform)
let W = Int(size.width), H = Int(size.height)
// The reader hands out unrotated frames, so a phone clip tagged as portrait would reach the models sideways.
if !transform.isIdentity { fail("video has a rotation tag; re-encode it upright first") }
let srcIn = model.modelDescription.inputDescriptionsByName["src"]!.imageConstraint!
if srcIn.pixelsWide != W || srcIn.pixelsHigh != H { fail("model is \(srcIn.pixelsWide)x\(srcIn.pixelsHigh), video is \(W)x\(H)") }
let reader = try AVAssetReader(asset: asset)
let readOut = AVAssetReaderTrackOutput(track: track, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
readOut.alwaysCopiesSampleData = false
if let st = env["START"].flatMap(Double.init) {
  reader.timeRange = CMTimeRange(start: CMTime(seconds: st, preferredTimescale: 600), duration: .positiveInfinity)
}
reader.add(readOut)
reader.startReading()

func makeWriter(_ path: String) throws -> (AVAssetWriter, AVAssetWriterInput, AVAssetWriterInputPixelBufferAdaptor) {
  try? FileManager.default.removeItem(atPath: path)
  let w = try AVAssetWriter(outputURL: URL(fileURLWithPath: path), fileType: .mp4)
  let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
    AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H,
    AVVideoColorPropertiesKey: [AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
                                AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
                                AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2],
    AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: (env["MBPS"].flatMap(Int.init) ?? 40) * 1_000_000, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel]])
  input.expectsMediaDataInRealTime = false
  let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: W,
    kCVPixelBufferHeightKey as String: H, kCVPixelBufferIOSurfacePropertiesKey as String: [:]])
  w.add(input)
  w.startWriting()
  w.startSession(atSourceTime: .zero)
  return (w, input, adaptor)
}
let green = try makeWriter(greenPath), matte = try makeWriter(mattePath)

let ci = CIContext(options: [.workingColorSpace: NSNull(), .outputColorSpace: NSNull(), .cacheIntermediates: false])
let extent = CGRect(x: 0, y: 0, width: W, height: H)
// Mask clean-up runs at half resolution. Radii and areas were tuned on 1080p and scale with the width.
let S = Double(W) / 1920
func px(_ r: Double) -> Float { Float(max(1, (r * S).rounded())) }
let half = CGRect(x: 0, y: 0, width: W / 2, height: H / 2)
func down(_ i: CIImage) -> CIImage { i.transformed(by: CGAffineTransform(scaleX: 0.5, y: 0.5)).cropped(to: half) }
func up(_ i: CIImage) -> CIImage {
  i.clampedToExtent().transformed(by: CGAffineTransform(scaleX: 2, y: 2)).cropped(to: extent)
}
let bgRGB = (env["BG"] ?? "0,177,64").split(separator: ",").map { CGFloat(Double($0)!) / 255 }
let greenBG = CIImage(color: CIColor(red: bgRGB[0], green: bgRGB[1], blue: bgRGB[2])).cropped(to: extent)
let black = CIImage(color: .black).cropped(to: extent)

func threshold(_ i: CIImage, _ t: Float) -> CIImage { i.applyingFilter("CIColorThreshold", parameters: ["inputThreshold": t]) }
func erode(_ i: CIImage, _ r: Float) -> CIImage {
  let e = i.extent
  return i.clampedToExtent().applyingFilter("CIMorphologyMinimum", parameters: ["inputRadius": r]).cropped(to: e)
}
func dilate(_ i: CIImage, _ r: Float) -> CIImage {
  let e = i.extent
  return i.clampedToExtent().applyingFilter("CIMorphologyMaximum", parameters: ["inputRadius": r]).cropped(to: e)
}
func blur(_ i: CIImage, _ r: Float) -> CIImage {
  let e = i.extent
  return i.clampedToExtent().applyingFilter("CIBoxBlur", parameters: ["inputRadius": r]).cropped(to: e)
}
func mul(_ a: CIImage, _ b: CIImage) -> CIImage { a.applyingFilter("CIMultiplyCompositing", parameters: ["inputBackgroundImage": b]) }
func invert(_ a: CIImage) -> CIImage { a.applyingFilter("CIColorInvert") }
func mix(_ fg: CIImage, _ bg: CIImage, _ mask: CIImage) -> CIImage {
  fg.applyingFilter("CIBlendWithMask", parameters: ["inputBackgroundImage": bg, "inputMaskImage": mask])
}

// Regions where Vision says "subject" but RVM says "background", sorted by shape on the CPU at half res.
// Touching the background: usually Vision's blunt edge around backlit hair (small, top of frame), so RVM wins;
// big ones lower down are a hand or phone held away from the body, and ones where RVM is already half-sure are
// dropouts inside bright hair; fill those.
// Enclosed and tiny: RVM dropouts inside hair, so fill them. Enclosed and large: a held object, so fill it.
// Enclosed, mid-size: real gaps like the one between headband and head, so RVM wins.
let HW = W / 2, HH = H / 2, HN = HW * HH
let debugHoles = env["DEBUG_HOLES"] == "1"
func area(_ a: Double) -> Int { Int(a * S * S) }
let tinyMax = area(150), bigMin = area(2500), heldMin = area(5000), bgTouchMax = 0.15, partialPha = 0.13
var phaRaw = [UInt8](repeating: 0, count: HN)
var coreBits = [UInt8](repeating: 0, count: HN), phaBits = [UInt8](repeating: 0, count: HN)
var acceptBits = [UInt8](repeating: 0, count: HN), rejectBits = [UInt8](repeating: 0, count: HN)
var seen = [Bool](repeating: false, count: HN)

func classifyHoles() {
  for i in 0..<HN { seen[i] = false; acceptBits[i] = 0; rejectBits[i] = 0 }
  var stack: [Int] = [], comp: [Int] = []
  stack.reserveCapacity(HN); comp.reserveCapacity(HN)
  @inline(__always) func isHole(_ i: Int) -> Bool { coreBits[i] > 127 && phaBits[i] < 128 }
  for start in 0..<HN where !seen[start] && isHole(start) {
    seen[start] = true
    stack.append(start); comp.removeAll(keepingCapacity: true)
    var bg = 0, fg = 0
    while let i = stack.popLast() {
      comp.append(i)
      let x = i % HW, y = i / HW
      for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where nx >= 0 && nx < HW && ny >= 0 && ny < HH {
        let j = ny * HW + nx
        if isHole(j) {
          if !seen[j] { seen[j] = true; stack.append(j) }
        } else if coreBits[j] < 128 { bg += 1 } else { fg += 1 }
      }
    }
    let touchesBG = Double(bg) / Double(max(1, bg + fg)) > bgTouchMax
    // Row 0 of the bitmap is the top of the frame.
    let cy = Double(comp.reduce(0) { $0 + $1 / HW }) / Double(comp.count) / Double(HH)
    // Mean RVM alpha: backlit-hair blobs measured 0.05-0.10, RVM dropouts inside bright hair 0.15-0.24.
    let pm = Double(comp.reduce(0) { $0 + Int(phaRaw[$1]) }) / Double(comp.count) / 255
    let keep = touchesBG ? ((comp.count >= heldMin && cy > 1.0 / 3) || pm >= partialPha)
                         : (comp.count <= tinyMax || comp.count >= bigMin)
    if debugHoles && comp.count > 20 {
      FileHandle.standardError.write(String(format: "hole area %d cx %.0f bg %.2f cy %.2f pha %.3f keep %d\n", comp.count, Double(comp.reduce(0) { $0 + $1 % HW }) / Double(comp.count) * 2, Double(bg) / Double(max(1, bg + fg)), cy, pm, keep ? 1 : 0).data(using: .utf8)!)
    }
    for i in comp { if keep { acceptBits[i] = 255 } else { rejectBits[i] = 255 } }
  }
}

func maskImage(_ bits: [UInt8]) -> CIImage {
  CIImage(bitmapData: Data(bits), bytesPerRow: HW, size: CGSize(width: HW, height: HH), format: .L8, colorSpace: nil)
}

func zeros(_ s: [NSNumber]) -> MLMultiArray {
  let a = try! MLMultiArray(shape: s, dataType: .float16); memset(a.dataPointer, 0, a.count * 2); return a
}
var rec: [String: MLFeatureValue] = [:]
for i in 1...4 {
  let shape = model.modelDescription.inputDescriptionsByName["r\(i)i"]!.multiArrayConstraint!.shape
  rec["r\(i)i"] = .init(multiArray: zeros(shape))
}

func footprintMB() -> Int {
  var info = task_vm_info_data_t()
  var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
  _ = withUnsafeMutablePointer(to: &info) {
    $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count) }
  }
  return Int(info.phys_footprint / 1_048_576)
}

func tag709(_ b: CVPixelBuffer) {
  CVBufferSetAttachment(b, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_ITU_R_709_2, .shouldPropagate)
  CVBufferSetAttachment(b, kCVImageBufferTransferFunctionKey, kCVImageBufferTransferFunction_ITU_R_709_2, .shouldPropagate)
  CVBufferSetAttachment(b, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, .shouldPropagate)
}

func newBuffer(_ wr: (AVAssetWriter, AVAssetWriterInput, AVAssetWriterInputPixelBufferAdaptor)) -> CVPixelBuffer {
  var out: CVPixelBuffer?
  CVPixelBufferPoolCreatePixelBuffer(nil, wr.2.pixelBufferPool!, &out)
  tag709(out!)
  return out!
}

func append(_ wr: (AVAssetWriter, AVAssetWriterInput, AVAssetWriterInputPixelBufferAdaptor), _ b: CVPixelBuffer, _ t: CMTime) {
  while !wr.1.isReadyForMoreMediaData { usleep(500) }
  wr.2.append(b, withPresentationTime: t)
}

// Compositing and encoding for frame n run on this queue while the Neural Engine works on frame n+1.
let renderQ = DispatchQueue(label: "render")
let inFlight = DispatchSemaphore(value: 2)

var n = 0
let t0 = Date()
while n < maxFrames, let sb = readOut.copyNextSampleBuffer(), let src = CMSampleBufferGetImageBuffer(sb) {
  try autoreleasepool {
    let pts = CMSampleBufferGetPresentationTimeStamp(sb)

    var visionMask: CVPixelBuffer?
    let group = DispatchGroup()
    DispatchQueue.global(qos: .userInitiated).async(group: group) {
      let h = VNImageRequestHandler(cvPixelBuffer: src)
      let r = VNGenerateForegroundInstanceMaskRequest()
      if (try? h.perform([r])) != nil, let o = r.results?.first {
        visionMask = try? o.generateScaledMaskForImage(forInstances: o.allInstances, from: h)
      }
    }
    var feats = rec
    feats["src"] = .init(pixelBuffer: src)
    let res = try model.prediction(from: MLDictionaryFeatureProvider(dictionary: feats))
    for i in 1...4 { rec["r\(i)i"] = res.featureValue(for: "r\(i)o")! }
    group.wait()

    let fgrBuf = res.featureValue(for: "fgr")!.imageBufferValue!
    let phaBuf = res.featureValue(for: "pha")!.imageBufferValue!
    let visBuf = visionMask
    inFlight.wait()
    renderQ.async {
      autoreleasepool {
        let img = CIImage(cvPixelBuffer: src)
        let fgr = CIImage(cvPixelBuffer: fgrBuf)
        let pha = CIImage(cvPixelBuffer: phaBuf)
        let v = visBuf.map { CIImage(cvPixelBuffer: $0) } ?? black

        // Vision's subject mask keeps held objects and blown highlights that RVM drops, but its edge is coarse.
        let core = erode(threshold(down(v), 0.5), px(4))
        coreBits.withUnsafeMutableBytes { ci.render(core, toBitmap: $0.baseAddress!, rowBytes: HW, bounds: half, format: .L8, colorSpace: nil) }
        phaBits.withUnsafeMutableBytes {
          ci.render(threshold(down(pha), 0.3), toBitmap: $0.baseAddress!, rowBytes: HW, bounds: half, format: .L8, colorSpace: nil)
        }
        phaRaw.withUnsafeMutableBytes { ci.render(down(pha), toBitmap: $0.baseAddress!, rowBytes: HW, bounds: half, format: .L8, colorSpace: nil) }
        classifyHoles()
        let acceptZone = up(dilate(maskImage(acceptBits), px(7)))
        let rejectZone = dilate(maskImage(rejectBits), px(2))
        let fill = mix(v, up(mul(blur(core, px(2)), invert(rejectZone))), acceptZone)
        let alpha = fill.applyingFilter("CIMaximumCompositing", parameters: ["inputBackgroundImage": pha])

        let matteBuf = newBuffer(matte)
        ci.render(alpha, to: matteBuf, bounds: extent, colorSpace: nil)
        let a = CIImage(cvPixelBuffer: matteBuf)
        // RVM's foreground colour is unreliable only where it missed the subject entirely; elsewhere it has
        // already removed background colour from edges, and raw pixels would bring the cabinet/suitcase back.
        let w = mul(a.applyingFilter("CIDifferenceBlendMode", parameters: ["inputBackgroundImage": pha]), acceptZone)
        let greenBuf = newBuffer(green)
        ci.render(mix(mix(img, fgr, w), greenBG, a), to: greenBuf, bounds: extent, colorSpace: nil)

        append(matte, matteBuf, pts)
        append(green, greenBuf, pts)
        _ = sb
      }
      inFlight.signal()
    }
  }
  n += 1
  if n % (env["EVERY"].flatMap(Int.init) ?? 300) == 0 {
    if env["CLEAR"] == "1" { renderQ.sync { ci.clearCaches() } }
    let el = Date().timeIntervalSince(t0)
    FileHandle.standardError.write(String(format: "%d frames, %.1f fps, %d MB\n", n, Double(n) / el, footprintMB()).data(using: .utf8)!)
  }
}
renderQ.sync {}
for wr in [green, matte] { wr.1.markAsFinished() }
for wr in [green, matte] { await wr.0.finishWriting() }
print(String(format: "done %d frames in %.0fs (%.1f fps)", n, Date().timeIntervalSince(t0), Double(n) / Date().timeIntervalSince(t0)))
