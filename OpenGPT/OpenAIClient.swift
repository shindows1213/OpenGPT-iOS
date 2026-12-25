import Foundation

final class OpenAIClient {
    static let shared = OpenAIClient()
    private init() {}

    enum ClientError: LocalizedError {
        case invalidKey
        case invalidResponse
        case api(String)
        case emptyResponse

        var errorDescription: String? {
            switch self {
            case .invalidKey: return "Добавь OpenAI API-ключ в настройках приложения."
            case .invalidResponse: return "Сервис вернул ответ в неизвестном формате."
            case .api(let message): return message
            case .emptyResponse: return "Модель вернула пустой ответ. Попробуй ещё раз."
            }
        }
    }

    func send(messages: [ChatMessage], agent: Agent, model: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let apiKey = KeychainStore.readAPIKey(), !apiKey.isEmpty else {
            completion(.failure(ClientError.invalidKey))
            return
        }

        var input: [[String: Any]] = []
        for message in messages.suffix(24) {
            if message.role == "assistant" {
                input.append(["role": "assistant", "content": message.text])
                continue
            }

            if let fileName = message.imageFileName,
               let imageURL = DataStore.shared.imageURL(for: fileName),
               let imageData = try? Data(contentsOf: imageURL) {
                let dataURL = "data:image/jpeg;base64," + imageData.base64EncodedString()
                let content: [[String: Any]] = [
                    ["type": "input_text", "text": message.text.isEmpty ? "Проанализируй изображение." : message.text],
                    ["type": "input_image", "image_url": dataURL, "detail": "auto"]
                ]
                input.append(["role": "user", "content": content])
            } else {
                input.append(["role": "user", "content": message.text])
            }
        }

        let payload: [String: Any] = [
            "model": model,
            "instructions": agent.instructions,
            "input": input,
            "store": false,
            "max_output_tokens": 2048
        ]

        guard let body = try? JSONSerialization.data(withJSONObject: payload, options: []) else {
            completion(.failure(ClientError.invalidResponse))
            return
        }

        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/responses")!)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let http = response as? HTTPURLResponse, let data = data else {
                completion(.failure(ClientError.invalidResponse))
                return
            }

            guard (200...299).contains(http.statusCode) else {
                let message = self.errorMessage(from: data) ?? "Ошибка OpenAI API (HTTP \(http.statusCode))."
                completion(.failure(ClientError.api(message)))
                return
            }

            do {
                guard let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                      let output = json["output"] as? [[String: Any]] else {
                    completion(.failure(ClientError.invalidResponse))
                    return
                }

                var pieces: [String] = []
                for item in output {
                    guard let content = item["content"] as? [[String: Any]] else { continue }
                    for part in content where (part["type"] as? String) == "output_text" {
                        if let text = part["text"] as? String, !text.isEmpty {
                            pieces.append(text)
                        }
                    }
                }

                let answer = pieces.joined(separator: "\n")
                if answer.isEmpty {
                    completion(.failure(ClientError.emptyResponse))
                } else {
                    completion(.success(answer))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    private func errorMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
              let error = json["error"] as? [String: Any],
              let message = error["message"] as? String else {
            return nil
        }
        return message
    }
}
