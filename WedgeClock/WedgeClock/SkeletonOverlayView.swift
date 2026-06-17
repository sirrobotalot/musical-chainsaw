import SwiftUI

/// Draws a yellow shoulder→elbow→wrist skeleton on top of the camera preview.
/// Coordinate conversion: Vision normalized (y-up, bottom-left origin) → screen (y-down, top-left origin),
/// accounting for the resizeAspectFill crop of a 9:16 portrait video frame.
struct SkeletonOverlayView: View {
    let shoulder: CGPoint
    let elbow: CGPoint
    let wrist: CGPoint

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let s = visionToScreen(shoulder, in: size)
            let e = visionToScreen(elbow,    in: size)
            let w = visionToScreen(wrist,    in: size)

            Canvas { ctx, _ in
                var line = Path()
                line.move(to: s)
                line.addLine(to: e)
                line.addLine(to: w)
                ctx.stroke(line, with: .color(.yellow), lineWidth: 4)

                for pt in [s, e, w] {
                    let rect = CGRect(x: pt.x - 4, y: pt.y - 4, width: 8, height: 8)
                    ctx.fill(Path(ellipseIn: rect), with: .color(.yellow))
                }
            }
        }
    }

    // Vision sees the frame as portrait (9:16) after .right orientation is applied.
    // The preview layer fills the screen with .resizeAspectFill, potentially cropping
    // the width (most portrait iPhones are narrower than 9:16).
    private func visionToScreen(_ pt: CGPoint, in size: CGSize) -> CGPoint {
        let videoAspect = CGFloat(9.0 / 16.0)
        let viewAspect  = size.width / size.height

        let displayW: CGFloat
        let displayH: CGFloat
        let offX: CGFloat
        let offY: CGFloat

        if viewAspect > videoAspect {
            // Screen wider than video → fill width, crop top/bottom
            displayW = size.width
            displayH = size.width / videoAspect
            offX = 0
            offY = (displayH - size.height) / 2
        } else {
            // Screen narrower than video → fill height, crop sides
            displayH = size.height
            displayW = size.height * videoAspect
            offX = (displayW - size.width) / 2
            offY = 0
        }

        return CGPoint(
            x: pt.x * displayW - offX,
            y: (1.0 - pt.y) * displayH - offY
        )
    }
}
