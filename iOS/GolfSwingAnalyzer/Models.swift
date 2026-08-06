import Foundation

struct SwingAnalysis: Codable {
    let clockPosition: String
    let confidence: String
    let leadArmDescription: String
    let swingPhase: String
    let notes: String?

    enum CodingKeys: String, CodingKey {
        case clockPosition = "clock_position"
        case confidence
        case leadArmDescription = "lead_arm_description"
        case swingPhase = "swing_phase"
        case notes
    }
}

struct ClockPositionInfo {
    let label: String
    let description: String
    let tip: String
    let degrees: Double

    static let all: [String: ClockPositionInfo] = [
        "6:00":  ClockPositionInfo(
            label: "Address / 6 o'clock",
            description: "Club at address — start of swing.",
            tip: "This is your setup. Focus on grip pressure, ball position, and spine angle.",
            degrees: 180),
        "7:00":  ClockPositionInfo(
            label: "7 o'clock",
            description: "Very short chip swing.",
            tip: "Arms barely moving from address. Use wrist hinge and shoulder rotation for a bump-and-run.",
            degrees: 210),
        "7:30":  ClockPositionInfo(
            label: "7:30",
            description: "Short chip swing.",
            tip: "Small arm swing. Let the club do the work — keep wrists firm for consistent chips.",
            degrees: 225),
        "8:00":  ClockPositionInfo(
            label: "8 o'clock",
            description: "Chip/pitch — hands below hip level.",
            tip: "Hands below hip height. Good for 20–40 yard pitches. Keep weight forward.",
            degrees: 240),
        "8:30":  ClockPositionInfo(
            label: "8:30",
            description: "Pitch swing — hands near hip level.",
            tip: "Hands approaching hip height. Control distance by matching follow-through length.",
            degrees: 255),
        "9:00":  ClockPositionInfo(
            label: "9 o'clock — Half Swing",
            description: "Lead arm parallel to the ground. Classic half-swing.",
            tip: "Lead arm parallel to ground is a key checkpoint. Wrist should be hinged 90°. Great for 50–70 yard shots.",
            degrees: 270),
        "9:30":  ClockPositionInfo(
            label: "9:30",
            description: "Between half and three-quarter swing.",
            tip: "Slightly past parallel. Good for adding distance while keeping control. Check that wrists are fully hinged.",
            degrees: 285),
        "10:00": ClockPositionInfo(
            label: "10 o'clock — Three-Quarter",
            description: "Three-quarter swing — lead arm above shoulder.",
            tip: "Great all-around swing length. Easier to control than a full swing. Club points to 10 o'clock.",
            degrees: 300),
        "10:30": ClockPositionInfo(
            label: "10:30",
            description: "Between three-quarter and full swing.",
            tip: "Approaching full swing. Make sure your body rotation is keeping up with arm swing.",
            degrees: 315),
        "11:00": ClockPositionInfo(
            label: "11 o'clock",
            description: "Full swing — nearly complete backswing.",
            tip: "Nearly at the top. Ensure shoulder turn is full and wrists are fully cocked.",
            degrees: 330),
        "12:00": ClockPositionInfo(
            label: "12 o'clock — Full Swing",
            description: "Complete full backswing — club points straight up.",
            tip: "Maximum backswing. Focus on keeping the left arm straight (for right-handed golfers) and a full shoulder turn.",
            degrees: 0),
    ]

    static func info(for position: String) -> ClockPositionInfo? {
        all[position]
    }
}
