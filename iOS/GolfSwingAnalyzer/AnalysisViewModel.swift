import SwiftUI

@MainActor
class AnalysisViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var analysis: SwingAnalysis?
    @Published var isAnalyzing = false
    @Published var errorMessage: String?

    func analyze() async {
        guard let image = selectedImage else { return }

        let apiKey = UserDefaults.standard.string(forKey: "anthropic_api_key") ?? ""
        guard !apiKey.isEmpty else {
            errorMessage = "Please add your Anthropic API key in the Settings tab."
            return
        }

        isAnalyzing = true
        errorMessage = nil
        analysis = nil

        do {
            analysis = try await ClaudeService(apiKey: apiKey).analyzeSwing(image: image)
        } catch {
            errorMessage = error.localizedDescription
        }

        isAnalyzing = false
    }

    func reset() {
        selectedImage = nil
        analysis = nil
        errorMessage = nil
    }
}
