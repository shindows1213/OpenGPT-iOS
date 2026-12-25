import Foundation
import UIKit

struct ChatMessage: Codable {
    let id: String
    let role: String
    let text: String
    let imageFileName: String?
    let createdAt: Date

    init(role: String, text: String, imageFileName: String? = nil) {
        self.id = UUID().uuidString
        self.role = role
        self.text = text
        self.imageFileName = imageFileName
        self.createdAt = Date()
    }
}

struct Agent: Codable {
    let id: String
    var name: String
    var symbol: String
    var instructions: String
    var isBuiltIn: Bool

    static let builtIns: [Agent] = [
        Agent(id: "general", name: "General GPT", symbol: "✦", instructions: "Ты полезный универсальный AI-ассистент. Отвечай ясно, точно и на языке пользователя.", isBuiltIn: true),
        Agent(id: "programmer", name: "Programmer", symbol: "⌘", instructions: "Ты опытный программист. Пиши рабочий, безопасный и понятный код. Объясняй важные решения и учитывай ограничения проекта.", isBuiltIn: true),
        Agent(id: "researcher", name: "Researcher", symbol: "⌕", instructions: "Ты аналитик-исследователь. Отделяй подтверждённые факты от предположений, структурируй выводы и указывай неопределённость.", isBuiltIn: true),
        Agent(id: "vision", name: "Vision", symbol: "▧", instructions: "Ты эксперт по анализу изображений. Внимательно описывай то, что действительно видно, и не выдумывай детали.", isBuiltIn: true),
        Agent(id: "writer", name: "Writer", symbol: "✎", instructions: "Ты профессиональный редактор и автор. Создавай живые, грамотные тексты под задачу и стиль пользователя.", isBuiltIn: true)
    ]
}

struct AgentStore {
    private static let customKey = "opengpt.customAgents"
    private static let selectedKey = "opengpt.selectedAgent"

    static var all: [Agent] {
        return Agent.builtIns + custom
    }

    static var custom: [Agent] {
        guard let data = UserDefaults.standard.data(forKey: customKey),
              let agents = try? JSONDecoder().decode([Agent].self, from: data) else {
            return []
        }
        return agents
    }

    static var selected: Agent {
        let selectedID = UserDefaults.standard.string(forKey: selectedKey) ?? "general"
        return all.first(where: { $0.id == selectedID }) ?? Agent.builtIns[0]
    }

    static func select(_ agent: Agent) {
        UserDefaults.standard.set(agent.id, forKey: selectedKey)
    }

    static func saveCustom(_ agent: Agent) {
        var agents = custom
        if let index = agents.firstIndex(where: { $0.id == agent.id }) {
            agents[index] = agent
        } else {
            agents.append(agent)
        }
        if let data = try? JSONEncoder().encode(agents) {
            UserDefaults.standard.set(data, forKey: customKey)
        }
    }

    static func deleteCustom(at index: Int) {
        var agents = custom
        guard index >= 0 && index < agents.count else { return }
        let removedID = agents[index].id
        agents.remove(at: index)
        if let data = try? JSONEncoder().encode(agents) {
            UserDefaults.standard.set(data, forKey: customKey)
        }
        if UserDefaults.standard.string(forKey: selectedKey) == removedID {
            UserDefaults.standard.set("general", forKey: selectedKey)
        }
    }
}
