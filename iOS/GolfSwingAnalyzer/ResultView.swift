import SwiftUI

struct ResultView: View {
    let analysis: SwingAnalysis

    private var info: ClockPositionInfo? {
        ClockPositionInfo.info(for: analysis.clockPosition)
    }

    var body: some View {
        VStack(spacing: 20) {
            // Clock + position label
            VStack(spacing: 12) {
                ClockView(degrees: info?.degrees ?? 180)
                    .frame(width: 220, height: 220)

                Text(analysis.clockPosition == "unknown" ? "?" : analysis.clockPosition)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)

                if let label = info?.label {
                    Text(label)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }

            if let desc = info?.description {
                InfoCard(title: "Swing Position", icon: "figure.golf") {
                    Text(desc)
                }
            }

            if !analysis.leadArmDescription.isEmpty {
                InfoCard(title: "Lead Arm", icon: "hand.raised.fill") {
                    Text(analysis.leadArmDescription)
                }
            }

            InfoCard(title: "Confidence", icon: "checkmark.seal.fill") {
                ConfidenceBadge(confidence: analysis.confidence)
            }

            if let tip = info?.tip {
                InfoCard(title: "Coaching Tip", icon: "lightbulb.fill") {
                    Text(tip)
                        .foregroundStyle(.secondary)
                }
            }

            if let notes = analysis.notes, !notes.isEmpty {
                InfoCard(title: "Notes", icon: "note.text") {
                    Text(notes)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct InfoCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .tracking(0.5)
                .foregroundStyle(.green)

            content()
                .font(.callout)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct ConfidenceBadge: View {
    let confidence: String

    private var color: Color {
        switch confidence.lowercased() {
        case "high":   return .green
        case "medium": return .orange
        default:       return .red
        }
    }

    var body: some View {
        Text(confidence.capitalized)
            .font(.caption.weight(.bold))
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}
