import UIKit

final class SettingsViewController: UIViewController {
    private let apiKeyField = UITextField()
    private let modelField = UITextField()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Настройки"
        view.backgroundColor = UIColor(hex: 0x101216)
        buildForm()
    }

    private func buildForm() {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -28)
        ])

        let palette = ThemeManager.shared.palette

        let themeTitle = makeLabel("Оформление", size: 17, weight: .semibold, color: palette.primaryText)
        stack.addArrangedSubview(themeTitle)

        let themeHint = makeLabel("Выбери внешний вид OpenGPT", size: 12, weight: .regular, color: palette.secondaryText)
        stack.addArrangedSubview(themeHint)

        let themeSelector = UISegmentedControl(items: ["Тёмная", "Светлая", "Aero", "Glass"])
        themeSelector.selectedSegmentIndex = AppTheme.allCases.firstIndex(of: ThemeManager.shared.currentTheme) ?? 0
        themeSelector.addTarget(self, action: #selector(themeChanged(_:)), for: .valueChanged)
        stack.addArrangedSubview(themeSelector)

        let apiTitle = makeLabel("OpenAI API-ключ", size: 15, weight: .semibold, color: UIColor(hex: 0xE8ECF4))
        stack.addArrangedSubview(apiTitle)

        apiKeyField.borderStyle = .none
        apiKeyField.backgroundColor = UIColor(hex: 0x232831)
        apiKeyField.textColor = UIColor(hex: 0xF4F6FA)
        apiKeyField.tintColor = UIColor(hex: 0x91A9FF)
        apiKeyField.font = UIFont.systemFont(ofSize: 15)
        apiKeyField.isSecureTextEntry = true
        apiKeyField.autocapitalizationType = .none
        apiKeyField.autocorrectionType = .no
        apiKeyField.spellCheckingType = .no
        apiKeyField.returnKeyType = .done
        apiKeyField.attributedPlaceholder = NSAttributedString(string: "Вставь свой API-ключ", attributes: [.foregroundColor: UIColor(hex: 0x8992A2)])
        apiKeyField.layer.cornerRadius = 12
        apiKeyField.setLeftPadding(12)
        apiKeyField.heightAnchor.constraint(equalToConstant: 48).isActive = true
        stack.addArrangedSubview(apiKeyField)

        let modelTitle = makeLabel("Модель", size: 15, weight: .semibold, color: UIColor(hex: 0xE8ECF4))
        stack.addArrangedSubview(modelTitle)

        modelField.borderStyle = .none
        modelField.backgroundColor = UIColor(hex: 0x232831)
        modelField.textColor = UIColor(hex: 0xF4F6FA)
        modelField.tintColor = UIColor(hex: 0x91A9FF)
        modelField.font = UIFont.systemFont(ofSize: 15)
        modelField.autocapitalizationType = .none
        modelField.autocorrectionType = .no
        modelField.setLeftPadding(12)
        modelField.heightAnchor.constraint(equalToConstant: 48).isActive = true
        modelField.text = UserDefaults.standard.string(forKey: "opengpt.model") ?? "gpt-6.2-sol"
        stack.addArrangedSubview(modelField)

        let modelHint = makeLabel("Модель должна быть доступна твоему проекту OpenAI API. По умолчанию: gpt-6.2-sol.", size: 12, weight: .regular, color: UIColor(hex: 0x858F9F))
        modelHint.numberOfLines = 0
        stack.addArrangedSubview(modelHint)

        let saveButton = makeButton(title: "Сохранить настройки", color: UIColor(hex: 0x526FE8))
        saveButton.addTarget(self, action: #selector(saveSettings), for: .touchUpInside)
        stack.addArrangedSubview(saveButton)

        let divider = UIView()
        divider.backgroundColor = UIColor(hex: 0x292E38)
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
        stack.addArrangedSubview(divider)

        let agentsButton = makeButton(title: "Управление агентами", color: UIColor(hex: 0x252B37))
        agentsButton.addTarget(self, action: #selector(openAgents), for: .touchUpInside)
        stack.addArrangedSubview(agentsButton)

        let clearButton = makeButton(title: "Очистить историю чата", color: UIColor(hex: 0x38262A))
        clearButton.setTitleColor(UIColor(hex: 0xFF9A9A), for: .normal)
        clearButton.addTarget(self, action: #selector(confirmClearHistory), for: .touchUpInside)
        stack.addArrangedSubview(clearButton)

        let privacy = makeLabel("Ключ сохраняется в системном iOS Keychain. Сообщения и история хранятся локально на устройстве. Запросы отправляются напрямую в официальный OpenAI API.", size: 12, weight: .regular, color: UIColor(hex: 0x858F9F))
        privacy.numberOfLines = 0
        stack.addArrangedSubview(privacy)
    }

    @objc private func themeChanged(_ sender: UISegmentedControl) {
        guard AppTheme.allCases.indices.contains(sender.selectedSegmentIndex) else { return }
        ThemeManager.shared.setTheme(AppTheme.allCases[sender.selectedSegmentIndex])
        ThemeManager.shared.apply(to: view.window)
    }

    @objc private func saveSettings() {
        let key = apiKeyField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let model = modelField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !key.isEmpty && !KeychainStore.saveAPIKey(key) {
            showMessage("Не удалось сохранить ключ в Keychain. Попробуй ещё раз.")
            return
        }
        if !model.isEmpty {
            UserDefaults.standard.set(model, forKey: "opengpt.model")
        }
        apiKeyField.text = ""
        showMessage("Настройки сохранены.")
    }

    @objc private func openAgents() {
        navigationController?.pushViewController(AgentManagerViewController(), animated: true)
    }

    @objc private func confirmClearHistory() {
        let alert = UIAlertController(title: "Очистить историю?", message: "Все локальные сообщения и прикреплённые изображения будут удалены.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Удалить", style: .destructive, handler: { _ in
            DataStore.shared.clearHistory()
            self.showMessage("История удалена.")
        }))
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    private func showMessage(_ message: String) {
        let alert = UIAlertController(title: "OpenGPT", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    private func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: size, weight: weight)
        label.textColor = color
        return label
    }

    private func makeButton(title: String, color: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(UIColor(hex: 0xF2F4F8), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        button.backgroundColor = color
        button.layer.cornerRadius = 12
        button.heightAnchor.constraint(equalToConstant: 48).isActive = true
        return button
    }
}

final class AgentManagerViewController: UITableViewController {
    private var agents: [Agent] { AgentStore.all }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Агенты"
        view.backgroundColor = UIColor(hex: 0x101216)
        tableView.backgroundColor = UIColor(hex: 0x101216)
        tableView.separatorColor = UIColor(hex: 0x292E38)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "AgentCell")
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "＋", style: .plain, target: self, action: #selector(addAgent))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return agents.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AgentCell", for: indexPath)
        let agent = agents[indexPath.row]
        cell.backgroundColor = UIColor(hex: 0x101216)
        cell.textLabel?.textColor = UIColor(hex: 0xEDF0F6)
        cell.detailTextLabel?.textColor = UIColor(hex: 0x8C96A7)
        cell.textLabel?.text = "\(agent.symbol)  \(agent.name)"
        cell.accessoryType = agent.isBuiltIn ? .none : .disclosureIndicator
        cell.selectionStyle = .default
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let agent = agents[indexPath.row]
        guard !agent.isBuiltIn else {
            let alert = UIAlertController(title: agent.name, message: agent.instructions, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Понятно", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }
        navigationController?.pushViewController(AgentEditorViewController(agent: agent), animated: true)
    }

    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return !agents[indexPath.row].isBuiltIn
    }

    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        let customIndex = indexPath.row - Agent.builtIns.count
        AgentStore.deleteCustom(at: customIndex)
        tableView.deleteRows(at: [indexPath], with: .automatic)
    }

    @objc private func addAgent() {
        navigationController?.pushViewController(AgentEditorViewController(agent: nil), animated: true)
    }
}

final class AgentEditorViewController: UIViewController, UITextViewDelegate {
    private let nameField = UITextField()
    private let promptView = UITextView()
    private let existingAgent: Agent?

    init(agent: Agent?) {
        self.existingAgent = agent
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = existingAgent == nil ? "Новый агент" : "Изменить агента"
        view.backgroundColor = UIColor(hex: 0x101216)
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Сохранить", style: .done, target: self, action: #selector(saveAgent))
        buildEditor()
    }

    private func buildEditor() {
        let nameLabel = UILabel()
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.text = "Название"
        nameLabel.textColor = UIColor(hex: 0xE8ECF4)
        nameLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)

        nameField.translatesAutoresizingMaskIntoConstraints = false
        nameField.backgroundColor = UIColor(hex: 0x232831)
        nameField.textColor = UIColor(hex: 0xF4F6FA)
        nameField.tintColor = UIColor(hex: 0x91A9FF)
        nameField.font = UIFont.systemFont(ofSize: 15)
        nameField.layer.cornerRadius = 11
        nameField.setLeftPadding(12)
        nameField.text = existingAgent?.name
        nameField.attributedPlaceholder = NSAttributedString(string: "Например, Переводчик", attributes: [.foregroundColor: UIColor(hex: 0x8992A2)])

        let promptLabel = UILabel()
        promptLabel.translatesAutoresizingMaskIntoConstraints = false
        promptLabel.text = "Инструкции агента"
        promptLabel.textColor = UIColor(hex: 0xE8ECF4)
        promptLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)

        promptView.translatesAutoresizingMaskIntoConstraints = false
        promptView.backgroundColor = UIColor(hex: 0x232831)
        promptView.textColor = UIColor(hex: 0xF4F6FA)
        promptView.tintColor = UIColor(hex: 0x91A9FF)
        promptView.font = UIFont.systemFont(ofSize: 15)
        promptView.layer.cornerRadius = 11
        promptView.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        promptView.text = existingAgent?.instructions
        promptView.delegate = self

        view.addSubview(nameLabel)
        view.addSubview(nameField)
        view.addSubview(promptLabel)
        view.addSubview(promptView)
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            nameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            nameField.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            nameField.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            nameField.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            nameField.heightAnchor.constraint(equalToConstant: 48),
            promptLabel.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 20),
            promptLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            promptLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            promptView.topAnchor.constraint(equalTo: promptLabel.bottomAnchor, constant: 8),
            promptView.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            promptView.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            promptView.heightAnchor.constraint(equalToConstant: 190)
        ])
    }

    @objc private func saveAgent() {
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let instructions = promptView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty && !instructions.isEmpty else {
            let alert = UIAlertController(title: "Заполни поля", message: "Укажи название и инструкции агента.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }
        let agent = Agent(id: existingAgent?.id ?? UUID().uuidString, name: name, symbol: existingAgent?.symbol ?? "✧", instructions: instructions, isBuiltIn: false)
        AgentStore.saveCustom(agent)
        navigationController?.popViewController(animated: true)
    }
}

private extension UITextField {
    func setLeftPadding(_ value: CGFloat) {
        let padding = UIView(frame: CGRect(x: 0, y: 0, width: value, height: 1))
        leftView = padding
        leftViewMode = .always
    }
}
