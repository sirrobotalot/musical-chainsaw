import Foundation
import UIKit

enum AnalysisError: LocalizedError {
    case noAPIKey
    case imageProcessingFailed
    case networkError(Error)
    case apiError(Int, String)
    case parseError

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "Please add your Anthropic API key in Settings."
        case .imageProcessingFailed:
            return "Failed to process the image."
        case .networkError(let err):
            return "Network error: \(err.localizedDescription)"
        case .apiError(let code, let msg):
            return "API error \(code): \(msg)"
        case .parseError:
            return "Could not parse the analysis result."
        }
    }
}

struct ClaudeService {
    private let apiKey: String
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    static let prompt = """
    You are an expert golf instructor analyzing a golf swing using the CLOCK METHOD.

    The clock method maps the position of the lead arm (left arm for right-handed golfers, \
    right arm for left-handed) at the TOP of the backswing to a clock face:
    - 6:00 = address position
    - 7:00–8:00 = short chip swings (hands below hip)
    - 9:00 = half swing (lead arm parallel to ground)
    - 10:00 = three-quarter swing
    - 12:00 = full swing (club pointing straight up)

    Analyze the golf swing image and determine the clock position of the backswing.

    Respond with a JSON object in exactly this format:
    {
      "clock_position": "9:30",
      "confidence": "high",
      "lead_arm_description": "Brief description of the lead arm position",
      "swing_phase": "what phase of the swing is shown",
      "notes": "Any additional observations about the swing"
    }

    The clock_position must be one of: 6:00, 7:00, 7:30, 8:00, 8:30, 9:00, 9:30, 10:00, 10:30, 11:00, 12:00
    Confidence should be: high, medium, or low

    If the image does not show a golf swing clearly, set clock_position to "unknown" and explain in notes.
    Only output valid JSON, nothing else.
    """

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func analyzeSwing(image: UIImage) async throws -> SwingAnalysis {
        guard let imageData = compress(image) else {
            throw AnalysisError.imageProcessingFailed
        }

        let body: [String: Any] = [
            "model": "claude-opus-4-8",
            "max_tokens": 1024,
            "thinking": ["type": "adaptive"],
            "messages": [[
                "role": "user",
                "content": [
                    [
                        "type": "image",
                        "source": [
                            "type": "base64",
                            "media_type": "image/jpeg",
                            "data": imageData.base64EncodedString()
                        ]
                    ],
                    ["type": "text", "text": Self.prompt]
                ]
            ]]
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw AnalysisError.networkError(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw AnalysisError.parseError
        }
        guard http.statusCode == 200 else {
            let msg = String(data: data, encoding: .utf8) ?? "Unknown"
            throw AnalysisError.apiError(http.statusCode, msg)
        }

        return try parseResponse(data)
    }

    private func parseResponse(_ data: Data) throws -> SwingAnalysis {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let textBlock = content.first(where: { $0["type"] as? String == "text" }),
              let text = textBlock["text"] as? String
        else { throw AnalysisError.parseError }

        let decoder = JSONDecoder()

        if let d = text.data(using: .utf8), let result = try? decoder.decode(SwingAnalysis.self, from: d) {
            return result
        }

        // Extract JSON substring between first { and last }
        if let start = text.firstIndex(of: "{"), let end = text.lastIndex(of: "}"), start <= end {
            let sub = String(text[start...end])
            if let d = sub.data(using: .utf8), let result = try? decoder.decode(SwingAnalysis.self, from: d) {
                return result
            }
        }

        throw AnalysisError.parseError
    }

    private func compress(_ image: UIImage) -> Data? {
        let maxDim: CGFloat = 1280
        let size = image.size
        let scale = min(maxDim / size.width, maxDim / size.height, 1.0)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: newSize)) }
        return resized.jpegData(compressionQuality: 0.78)
    }
}
