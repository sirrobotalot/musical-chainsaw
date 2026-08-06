import SwiftUI

struct ClockView: View {
    let degrees: Double

    @State private var animatedDegrees: Double = 0

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let cx = geo.size.width / 2
            let cy = geo.size.height / 2
            let r = size / 2

            ZStack {
                Circle()
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: size, height: size)
                    .position(x: cx, y: cy)

                Circle()
                    .strokeBorder(Color.green.opacity(0.35), lineWidth: 2)
                    .frame(width: size, height: size)
                    .position(x: cx, y: cy)

                // Tick marks
                ForEach(0..<60, id: \.self) { i in
                    let isHour = i % 5 == 0
                    let angleDeg = Double(i) * 6.0 - 90.0
                    let angleRad = angleDeg * .pi / 180.0
                    let outer = r * 0.92
                    let inner = r * (isHour ? 0.82 : 0.88)

                    Path { p in
                        p.move(to: CGPoint(x: cx + outer * cos(angleRad), y: cy + outer * sin(angleRad)))
                        p.addLine(to: CGPoint(x: cx + inner * cos(angleRad), y: cy + inner * sin(angleRad)))
                    }
                    .stroke(Color(.separator), lineWidth: isHour ? 1.5 : 0.7)
                }

                // Hour labels
                ForEach(0..<12, id: \.self) { i in
                    let angleDeg = Double(i) * 30.0 - 90.0
                    let angleRad = angleDeg * .pi / 180.0
                    let labelR = r * 0.7
                    let labels = ["12","1","2","3","4","5","6","7","8","9","10","11"]

                    Text(labels[i])
                        .font(.system(size: size * 0.075, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .position(
                            x: cx + labelR * cos(angleRad),
                            y: cy + labelR * sin(angleRad)
                        )
                }

                // Clock hand
                let handRad = (animatedDegrees - 90) * .pi / 180.0
                let handLen = r * 0.62

                Path { p in
                    p.move(to: CGPoint(x: cx, y: cy))
                    p.addLine(to: CGPoint(x: cx + handLen * cos(handRad), y: cy + handLen * sin(handRad)))
                }
                .stroke(Color.green, style: StrokeStyle(lineWidth: 5, lineCap: .round))

                Circle()
                    .fill(Color.green)
                    .frame(width: size * 0.07, height: size * 0.07)
                    .position(x: cx, y: cy)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .animation(.spring(response: 0.9, dampingFraction: 0.65), value: animatedDegrees)
        .onAppear {
            animatedDegrees = degrees
        }
        .onChange(of: degrees) { _, newValue in
            animatedDegrees = newValue
        }
    }
}

#Preview {
    ClockView(degrees: 285)
        .frame(width: 240, height: 240)
        .padding()
}
