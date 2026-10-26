// 사용: ocr <이미지...>  → 줄마다 JSON {"file","text","conf","x","y","w","h"} (0~1, 왼쪽 위 기준)
import Foundation
import Vision
import AppKit

for path in CommandLine.arguments.dropFirst() {
    guard let img = NSImage(contentsOfFile: path),
          let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        print("{\"file\":\"\(path)\",\"error\":\"load\"}"); continue
    }
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.recognitionLanguages = ["ko-KR", "en-US"]
    req.usesLanguageCorrection = false
    let handler = VNImageRequestHandler(cgImage: cg, options: [:])
    do { try handler.perform([req]) } catch { print("{\"file\":\"\(path)\",\"error\":\"ocr\"}"); continue }
    for obs in req.results ?? [] {
        guard let top = obs.topCandidates(1).first else { continue }
        let b = obs.boundingBox  // 왼쪽 아래 기준
        let o: [String: Any] = ["file": path, "text": top.string, "conf": top.confidence,
                                "x": b.minX, "y": 1 - b.maxY, "w": b.width, "h": b.height]
        let d = try! JSONSerialization.data(withJSONObject: o)
        print(String(data: d, encoding: .utf8)!)
    }
}
