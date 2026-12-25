import Foundation
import UIKit

final class DataStore {
    static let shared = DataStore()
    private let fileManager = FileManager.default
    private let historyFileName = "conversation.json"

    private init() {}

    private var documentsURL: URL {
        return fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var historyURL: URL {
        return documentsURL.appendingPathComponent(historyFileName)
    }

    var messages: [ChatMessage] {
        guard let data = try? Data(contentsOf: historyURL),
              let decoded = try? JSONDecoder().decode([ChatMessage].self, from: data) else {
            return []
        }
        return decoded
    }

    func append(_ message: ChatMessage) {
        var current = messages
        current.append(message)
        // Keep a bounded local history to avoid unbounded storage and huge API requests.
        if current.count > 100 {
            current = Array(current.suffix(100))
        }
        save(current)
    }

    func clearHistory() {
        try? fileManager.removeItem(at: historyURL)
        let imagesURL = documentsURL.appendingPathComponent("chat-images", isDirectory: true)
        try? fileManager.removeItem(at: imagesURL)
    }

    private func save(_ messages: [ChatMessage]) {
        guard let data = try? JSONEncoder().encode(messages) else { return }
        try? data.write(to: historyURL, options: .atomic)
    }

    func saveImage(_ image: UIImage) -> String? {
        let maxDimension: CGFloat = 1280
        let sourceSize = image.size
        let scale = min(1.0, maxDimension / max(sourceSize.width, sourceSize.height))
        let targetSize = CGSize(width: max(1, sourceSize.width * scale), height: max(1, sourceSize.height * scale))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        guard let data = resized.jpegData(compressionQuality: 0.76) else { return nil }

        let folder = documentsURL.appendingPathComponent("chat-images", isDirectory: true)
        if !fileManager.fileExists(atPath: folder.path) {
            try? fileManager.createDirectory(at: folder, withIntermediateDirectories: true, attributes: nil)
        }
        let filename = UUID().uuidString + ".jpg"
        let destination = folder.appendingPathComponent(filename)
        do {
            try data.write(to: destination, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    func imageURL(for fileName: String) -> URL? {
        return documentsURL
            .appendingPathComponent("chat-images", isDirectory: true)
            .appendingPathComponent(fileName)
    }
}
