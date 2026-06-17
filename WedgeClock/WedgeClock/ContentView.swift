import SwiftUI

struct ContentView: View {
    @StateObject private var vm = WedgeClockViewModel()

    var body: some View {
        ZStack {
            CameraPreviewView(session: vm.cameraManager.captureSession)
                .ignoresSafeArea()

            if vm.showSkeleton {
                SkeletonOverlayView(
                    shoulder: vm.skeletonShoulder,
                    elbow:    vm.skeletonElbow,
                    wrist:    vm.skeletonWrist
                )
                .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                // Clock position label — horizontally centered, near top
                VStack(spacing: 6) {
                    Text(vm.clockPosition.rawValue)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundColor(vm.clockPosition.isTargetWindow ? .green : .white)
                        .shadow(color: .black, radius: 3, x: 1, y: 1)
                        .opacity(vm.isLowConfidence ? 0.5 : 1.0)
                        .animation(.easeInOut(duration: 0.15), value: vm.isLowConfidence)

                    Text("\(Int(vm.currentAngle))°")
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(.white)
                        .opacity(vm.isLowConfidence ? 0.5 : 1.0)
                }
                .padding(.top, 56)

                Spacer()

                // Bottom controls
                HStack {
                    Button {
                        vm.calibrate()
                    } label: {
                        Text("Calibrate")
                            .font(.system(size: 16, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Spacer()

                    Button {
                        vm.isLeftHanded.toggle()
                    } label: {
                        Text(vm.isLeftHanded ? "Left-Handed" : "Right-Handed")
                            .font(.system(size: 16, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .onAppear { vm.startSession() }
        .onDisappear { vm.stopSession() }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
