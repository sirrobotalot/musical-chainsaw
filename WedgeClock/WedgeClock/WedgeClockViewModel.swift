import AVFoundation
import Combine
import CoreGraphics
import SwiftUI

final class WedgeClockViewModel: ObservableObject {
    // --- Published UI state ---
    @Published var clockPosition: ClockPosition = .address
    @Published var currentAngle: Double = 0.0
    @Published var isLowConfidence = false

    @Published var isLeftHanded = false {
        didSet { poseDetector.isLeftHanded = isLeftHanded }
    }

    // Skeleton points in Vision normalized coords (y-up)
    @Published var skeletonShoulder: CGPoint = .zero
    @Published var skeletonElbow: CGPoint = .zero
    @Published var skeletonWrist: CGPoint = .zero
    @Published var showSkeleton = false

    // --- Sub-components ---
    let cameraManager = CameraManager()
    private let poseDetector = PoseDetector()
    private let swingAnalyzer = SwingAnalyzer()

    private let calibrationKey = "wedgeclock.calibrationOffset"

    var calibrationOffset: Double {
        get { UserDefaults.standard.double(forKey: calibrationKey) }
        set {
            objectWillChange.send()
            UserDefaults.standard.set(newValue, forKey: calibrationKey)
            swingAnalyzer.calibrationOffset = newValue
        }
    }

    init() {
        swingAnalyzer.calibrationOffset = UserDefaults.standard.double(forKey: calibrationKey)
        cameraManager.delegate = self
    }

    func startSession() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraManager.configure()
            cameraManager.start()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                guard granted, let self else { return }
                self.cameraManager.configure()
                self.cameraManager.start()
            }
        default:
            break
        }
    }

    func stopSession() {
        cameraManager.stop()
    }

    func calibrate() {
        guard showSkeleton else { return }
        let angle = swingAnalyzer.rawAngle(shoulder: skeletonShoulder, wrist: skeletonWrist)
        calibrationOffset = angle
    }
}

extension WedgeClockViewModel: CameraManagerDelegate {
    func cameraManager(_ manager: CameraManager, didOutput sampleBuffer: CMSampleBuffer) {
        poseDetector.process(sampleBuffer) { [weak self] joints in
            guard let self else { return }

            DispatchQueue.main.async {
                guard let joints else {
                    self.isLowConfidence = true
                    self.showSkeleton = false
                    return
                }

                let minConf = joints.minConfidence

                // Skeleton: show when all joints ≥ 0.5
                if minConf >= 0.5 {
                    self.skeletonShoulder = joints.shoulder.location
                    self.skeletonElbow    = joints.elbow.location
                    self.skeletonWrist    = joints.wrist.location
                    self.showSkeleton = true
                } else {
                    self.showSkeleton = false
                }

                // Position update: requires all joints ≥ 0.3
                if minConf >= 0.3 {
                    let result = self.swingAnalyzer.analyze(
                        shoulder: joints.shoulder.location,
                        wrist: joints.wrist.location
                    )
                    self.clockPosition = result.position
                    self.currentAngle  = result.angle
                    self.isLowConfidence = false
                } else {
                    self.isLowConfidence = true
                }
            }
        }
    }
}
