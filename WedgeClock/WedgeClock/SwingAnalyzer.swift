import CoreGraphics
import Foundation

enum ClockPosition: String {
    case address = "ADDRESS"
    case seven   = "7 O'CLOCK"
    case eight   = "8 O'CLOCK"
    case nine    = "9 O'CLOCK"
    case ten     = "10 O'CLOCK"
    case past10  = "PAST 10"

    var isTargetWindow: Bool { self == .eight || self == .nine }
}

final class SwingAnalyzer {
    var calibrationOffset: Double = 0.0

    private var history: [Double] = []
    private let historySize = 3

    func analyze(shoulder: CGPoint, wrist: CGPoint) -> (position: ClockPosition, angle: Double) {
        let raw = armAngleDegrees(shoulder: shoulder, wrist: wrist)
        let calibrated = max(0.0, raw - calibrationOffset)

        history.append(calibrated)
        if history.count > historySize { history.removeFirst() }
        let smoothed = median(history)

        return (clockPosition(for: smoothed), smoothed)
    }

    func rawAngle(shoulder: CGPoint, wrist: CGPoint) -> Double {
        armAngleDegrees(shoulder: shoulder, wrist: wrist)
    }

    // Vision uses y-up, bottom-left origin.
    // Arm hanging straight down → wrist.y < shoulder.y, dx ≈ 0 → 0°.
    // We use abs() so both handedness directions give a positive angle.
    private func armAngleDegrees(shoulder: CGPoint, wrist: CGPoint) -> Double {
        let dx = Double(wrist.x - shoulder.x)
        let dy = Double(wrist.y - shoulder.y) // negative when arm hangs down
        let rad = atan2(dx, -dy)              // 0 when arm is vertical-down
        return abs(rad * 180.0 / .pi)
    }

    private func median(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let sorted = values.sorted()
        return sorted[sorted.count / 2]
    }

    private func clockPosition(for degrees: Double) -> ClockPosition {
        switch degrees {
        case ..<40:    return .address
        case 40..<70:  return .seven
        case 70..<85:  return .eight
        case 85..<105: return .nine
        case 105..<130: return .ten
        default:       return .past10
        }
    }
}
