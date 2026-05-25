import Vision
import CoreMedia

struct JointData {
    let shoulder: VNRecognizedPoint
    let elbow: VNRecognizedPoint
    let wrist: VNRecognizedPoint

    var minConfidence: Float {
        min(shoulder.confidence, min(elbow.confidence, wrist.confidence))
    }
}

final class PoseDetector {
    var isLeftHanded = false
    private var isProcessing = false
    private let request = VNDetectHumanBodyPoseRequest()

    // Called on the camera output queue. Skips the frame if still processing the previous one.
    func process(_ sampleBuffer: CMSampleBuffer, completion: @escaping (JointData?) -> Void) {
        guard !isProcessing else { return }
        isProcessing = true

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            isProcessing = false
            return completion(nil)
        }

        // Back camera outputs landscape; .right tells Vision to treat it as portrait.
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])
        defer { isProcessing = false }
        do {
            try handler.perform([request])
        } catch {
            return completion(nil)
        }

        guard let observation = request.results?.first else { return completion(nil) }
        completion(extractLeadArm(from: observation))
    }

    private func extractLeadArm(from obs: VNHumanBodyPoseObservation) -> JointData? {
        // Right-handed golfer: lead arm = anatomical left arm
        // Left-handed golfer: lead arm = anatomical right arm
        let (sKey, eKey, wKey): (VNHumanBodyPoseObservation.JointName,
                                  VNHumanBodyPoseObservation.JointName,
                                  VNHumanBodyPoseObservation.JointName) = isLeftHanded
            ? (.rightShoulder, .rightElbow, .rightWrist)
            : (.leftShoulder,  .leftElbow,  .leftWrist)

        guard
            let shoulder = try? obs.recognizedPoint(sKey),
            let elbow    = try? obs.recognizedPoint(eKey),
            let wrist    = try? obs.recognizedPoint(wKey)
        else { return nil }

        return JointData(shoulder: shoulder, elbow: elbow, wrist: wrist)
    }
}
