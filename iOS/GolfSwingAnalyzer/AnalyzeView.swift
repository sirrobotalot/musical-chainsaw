import SwiftUI
import PhotosUI

struct AnalyzeView: View {
    @StateObject private var viewModel = AnalysisViewModel()
    @State private var photoItem: PhotosPickerItem?
    @State private var showCamera = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if let image = viewModel.selectedImage {
                        imageSection(image)
                    } else {
                        pickerSection
                    }

                    if viewModel.isAnalyzing {
                        loadingSection
                    }

                    if let analysis = viewModel.analysis {
                        ResultView(analysis: analysis)
                    }

                    if let error = viewModel.errorMessage {
                        errorSection(error)
                    }
                }
                .padding()
            }
            .navigationTitle("Swing Analyzer")
        }
        .onChange(of: photoItem) { _, item in
            Task {
                if let data = try? await item?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    viewModel.selectedImage = image
                    viewModel.analysis = nil
                    viewModel.errorMessage = nil
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraView(image: $viewModel.selectedImage)
                .ignoresSafeArea()
        }
    }

    // MARK: - Sections

    private var pickerSection: some View {
        VStack(spacing: 20) {
            Image(systemName: "figure.golf")
                .font(.system(size: 72))
                .foregroundStyle(.green)
                .padding(.top, 40)

            Text("Take or select a photo\nof your backswing")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                Button {
                    showCamera = true
                } label: {
                    Label("Take Photo", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .font(.headline)
                }

                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("Choose from Library", systemImage: "photo.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color(.secondarySystemBackground))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .font(.headline)
                }
            }
            .padding(.top, 8)
        }
    }

    private func imageSection(_ image: UIImage) -> some View {
        VStack(spacing: 16) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxHeight: 340)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .clipped()

            if !viewModel.isAnalyzing && viewModel.analysis == nil {
                HStack(spacing: 12) {
                    Button {
                        viewModel.reset()
                        photoItem = nil
                    } label: {
                        Label("New Photo", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.secondarySystemBackground))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .font(.headline)
                    }

                    Button {
                        Task { await viewModel.analyze() }
                    } label: {
                        Label("Analyze", systemImage: "wand.and.stars")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.green)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .font(.headline)
                    }
                }
            }

            if viewModel.analysis != nil {
                Button {
                    viewModel.reset()
                    photoItem = nil
                } label: {
                    Label("Analyze Another Swing", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemBackground))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .font(.headline)
                }
            }
        }
    }

    private var loadingSection: some View {
        VStack(spacing: 14) {
            ProgressView()
                .controlSize(.large)
                .tint(.green)
            Text("Analyzing your swing…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 32)
    }

    private func errorSection(_ error: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(error)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    AnalyzeView()
}
