import Foundation

enum TextAPI {
    static let endpoint = URL(string: "https://starlights.ir/energy/api/text")!

    static func fetch() async throws -> String {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 20

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let object = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
        if let value = findText(in: object), !value.isEmpty { return value }
        if let raw = String(data: data, encoding: .utf8), !raw.isEmpty { return raw }
        throw URLError(.cannotParseResponse)
    }

    private static func findText(in value: Any) -> String? {
        if let string = value as? String { return string.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let dictionary = value as? [String: Any] {
            let preferred = ["text", "content", "message", "quote", "data", "value", "result"]
            for key in preferred {
                if let child = dictionary[key], let result = findText(in: child), !result.isEmpty { return result }
            }
            for child in dictionary.values {
                if let result = findText(in: child), !result.isEmpty { return result }
            }
        }
        if let array = value as? [Any] {
            for child in array {
                if let result = findText(in: child), !result.isEmpty { return result }
            }
        }
        return nil
    }
}
