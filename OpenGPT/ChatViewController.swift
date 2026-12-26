import UIKit

final class ChatViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITextViewDelegate {
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let composer = UIView()
    private let composerBlurView = UIVisualEffectView(effect: nil)
    private let composerTopBorder = UIView()
    private let photoButton = UIButton(type: .system)
    private let sendButton = UIButton(type: .system)
    private let inputViewText = UITextView()
    private let attachmentView = UIImageView()
    private let emptyLabel = UILabel()
    private var composerBottomConstraint: NSLayoutConstraint!
    private var pendingImageFileName: String?
    private var attachmentWidthConstraint: NSLayoutConstraint!
    private var isSending = false

    private var messages: [ChatMessage] = DataStore.shared.messages
    private var activeAgent: Agent { AgentStore.selected }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureAppearance()
        configureNavigation()
        configureTable()
        configureComposer()
        configureKeyboardObservers()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(themeDidChange(_:)),
            name: ThemeManager.didChangeNotification,
            object: nil
        )
        applyTheme()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshAgentButton()
        refreshEmptyState()
        tableView.reloadData()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func configureAppearance() {
        title = "OpenGPT"
    }

    @objc private func themeDidChange(_ notification: Notification) {
        applyTheme()
    }

    private func applyTheme() {
        let palette = ThemeManager.shared.palette
        let isGlass = ThemeManager.shared.currentTheme == .liquidGlass

        view.backgroundColor = palette.background
        navigationController?.view.backgroundColor = palette.background
        tableView.backgroundColor = palette.background
        emptyLabel.textColor = palette.secondaryText

        composer.backgroundColor = isGlass
            ? palette.secondaryBackground.withAlphaComponent(0.82)
            : palette.secondaryBackground
        composerTopBorder.backgroundColor = palette.separator
        composerBlurView.effect = isGlass ? UIBlurEffect(style: palette.blurStyle) : nil

        photoButton.setTitleColor(palette.secondaryText, for: .normal)
        inputViewText.backgroundColor = palette.inputBackground
        inputViewText.tintColor = palette.accent
        inputViewText.textColor = inputViewText.text == "Написать сообщение…"
            ? palette.placeholder
            : palette.primaryText
        sendButton.backgroundColor = palette.accent

        if let navigationBar = navigationController?.navigationBar {
            navigationBar.tintColor = palette.accent
            navigationBar.barTintColor = palette.secondaryBackground
            navigationBar.titleTextAttributes = [
                .foregroundColor: palette.primaryText,
                .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
            ]

            if #available(iOS 13.0, *) {
                let appearance = UINavigationBarAppearance()
                if isGlass {
                    appearance.configureWithTransparentBackground()
                    appearance.backgroundColor = palette.secondaryBackground.withAlphaComponent(0.84)
                } else {
                    appearance.configureWithOpaqueBackground()
                    appearance.backgroundColor = palette.secondaryBackground
                }
                appearance.shadowColor = palette.separator
                appearance.titleTextAttributes = [
                    .foregroundColor: palette.primaryText,
                    .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
                ]
                navigationBar.standardAppearance = appearance
                navigationBar.scrollEdgeAppearance = appearance
                navigationBar.compactAppearance = appearance
            }
            navigationBar.isTranslucent = isGlass
        }

        tableView.reloadData()
    }

    private func configureNavigation() {
        let agentItem = UIBarButtonItem(title: "✦ General GPT", style: .plain, target: self, action: #selector(showAgentPicker))
        navigationItem.leftBarButtonItem = agentItem
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Настройки", style: .plain, target: self, action: #selector(openSettings))
        refreshAgentButton()
    }

    private func refreshAgentButton() {
        navigationItem.leftBarButtonItem?.title = "\(activeAgent.symbol) \(activeAgent.name)"
    }

    private func configureTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = UIColor(hex: 0x101216)
        tableView.separatorStyle = .none
        tableView.keyboardDismissMode = .interactive
        tableView.estimatedRowHeight = 70
        tableView.rowHeight = UITableView.automaticDimension
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(MessageCell.self, forCellReuseIdentifier: MessageCell.reuseIdentifier)

        emptyLabel.text = "Начни новый диалог\n\nСпроси что-нибудь или прикрепи фото."
        emptyLabel.textColor = UIColor(hex: 0x818A9A)
        emptyLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        tableView.backgroundView = emptyLabel

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func configureComposer() {
        composer.translatesAutoresizingMaskIntoConstraints = false
        composer.backgroundColor = UIColor(hex: 0x171A20)
        view.addSubview(composer)

        composerBottomConstraint = composer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        NSLayoutConstraint.activate([
            composer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            composer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            composer.heightAnchor.constraint(equalToConstant: 76),
            composerBottomConstraint,
            tableView.bottomAnchor.constraint(equalTo: composer.topAnchor)
        ])

        composerBlurView.translatesAutoresizingMaskIntoConstraints = false
        composer.insertSubview(composerBlurView, at: 0)
        NSLayoutConstraint.activate([
            composerBlurView.topAnchor.constraint(equalTo: composer.topAnchor),
            composerBlurView.leadingAnchor.constraint(equalTo: composer.leadingAnchor),
            composerBlurView.trailingAnchor.constraint(equalTo: composer.trailingAnchor),
            composerBlurView.bottomAnchor.constraint(equalTo: composer.bottomAnchor)
        ])

        composerTopBorder.translatesAutoresizingMaskIntoConstraints = false
        composerTopBorder.backgroundColor = UIColor(hex: 0x292E38)
        composer.addSubview(composerTopBorder)
        NSLayoutConstraint.activate([
            composerTopBorder.topAnchor.constraint(equalTo: composer.topAnchor),
            composerTopBorder.leadingAnchor.constraint(equalTo: composer.leadingAnchor),
            composerTopBorder.trailingAnchor.constraint(equalTo: composer.trailingAnchor),
            composerTopBorder.heightAnchor.constraint(equalToConstant: 1)
        ])

        photoButton.translatesAutoresizingMaskIntoConstraints = false
        photoButton.setTitle("＋", for: .normal)
        photoButton.titleLabel?.font = UIFont.systemFont(ofSize: 28, weight: .light)
        photoButton.setTitleColor(UIColor(hex: 0xAAB4C5), for: .normal)
        photoButton.addTarget(self, action: #selector(choosePhoto), for: .touchUpInside)

        attachmentView.translatesAutoresizingMaskIntoConstraints = false
        attachmentView.contentMode = .scaleAspectFill
        attachmentView.clipsToBounds = true
        attachmentView.layer.cornerRadius = 8
        attachmentView.isHidden = true

        inputViewText.translatesAutoresizingMaskIntoConstraints = false
        inputViewText.backgroundColor = UIColor(hex: 0x242933)
        inputViewText.textColor = UIColor(hex: 0xF2F4F8)
        inputViewText.tintColor = UIColor(hex: 0x8EAFFF)
        inputViewText.font = UIFont.systemFont(ofSize: 16)
        inputViewText.layer.cornerRadius = 18
        inputViewText.textContainerInset = UIEdgeInsets(top: 10, left: 11, bottom: 9, right: 11)
        inputViewText.text = "Написать сообщение…"
        inputViewText.textColor = UIColor(hex: 0x7E8797)
        inputViewText.delegate = self
        inputViewText.isScrollEnabled = true

        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.setTitle("↑", for: .normal)
        sendButton.titleLabel?.font = UIFont.systemFont(ofSize: 23, weight: .semibold)
        sendButton.setTitleColor(.white, for: .normal)
        sendButton.backgroundColor = UIColor(hex: 0x526FE8)
        sendButton.layer.cornerRadius = 19
        sendButton.addTarget(self, action: #selector(sendMessage), for: .touchUpInside)

        composer.addSubview(photoButton)
        composer.addSubview(attachmentView)
        composer.addSubview(inputViewText)
        composer.addSubview(sendButton)

        NSLayoutConstraint.activate([
            photoButton.leadingAnchor.constraint(equalTo: composer.leadingAnchor, constant: 10),
            photoButton.centerYAnchor.constraint(equalTo: composer.centerYAnchor, constant: 2),
            photoButton.widthAnchor.constraint(equalToConstant: 38),
            photoButton.heightAnchor.constraint(equalToConstant: 46),

            attachmentView.leadingAnchor.constraint(equalTo: photoButton.trailingAnchor, constant: 2),
            attachmentView.centerYAnchor.constraint(equalTo: composer.centerYAnchor, constant: 2),
            attachmentView.widthAnchor.constraint(equalToConstant: 38),
            attachmentView.heightAnchor.constraint(equalToConstant: 38),

            inputViewText.leadingAnchor.constraint(equalTo: attachmentView.trailingAnchor, constant: 8),
            inputViewText.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -9),
            inputViewText.centerYAnchor.constraint(equalTo: composer.centerYAnchor, constant: 2),
            inputViewText.heightAnchor.constraint(equalToConstant: 46),

            sendButton.trailingAnchor.constraint(equalTo: composer.trailingAnchor, constant: -12),
            sendButton.centerYAnchor.constraint(equalTo: composer.centerYAnchor, constant: 2),
            sendButton.widthAnchor.constraint(equalToConstant: 40),
            sendButton.heightAnchor.constraint(equalToConstant: 40)
        ])

        // When there is no attachment, collapse the thumbnail's horizontal space.
        attachmentWidthConstraint = attachmentView.widthAnchor.constraint(equalToConstant: 0)
        attachmentWidthConstraint.isActive = true
    }

    private func configureKeyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let info = notification.userInfo,
              let frame = info[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let duration = (info[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        let height = max(0, frame.height - view.safeAreaInsets.bottom)
        composerBottomConstraint.constant = -height
        UIView.animate(withDuration: duration) {
            self.view.layoutIfNeeded()
        }
        scrollToBottom()
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        let info = notification.userInfo
        let duration = (info?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        composerBottomConstraint.constant = 0
        UIView.animate(withDuration: duration) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func showAgentPicker() {
        let alert = UIAlertController(title: "Выбрать агента", message: "Агент задаёт стиль и инструкции для ответов.", preferredStyle: .actionSheet)
        for agent in AgentStore.all {
            let selected = agent.id == activeAgent.id ? " ✓" : ""
            alert.addAction(UIAlertAction(title: "\(agent.symbol)  \(agent.name)\(selected)", style: .default, handler: { _ in
                AgentStore.select(agent)
                self.refreshAgentButton()
            }))
        }
        alert.addAction(UIAlertAction(title: "Управление агентами", style: .default, handler: { _ in
            self.navigationController?.pushViewController(AgentManagerViewController(), animated: true)
        }))
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel, handler: nil))
        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.leftBarButtonItem
        }
        present(alert, animated: true, completion: nil)
    }

    @objc private func openSettings() {
        navigationController?.pushViewController(SettingsViewController(), animated: true)
    }

    @objc private func choosePhoto() {
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else { return }
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        picker.allowsEditing = false
        present(picker, animated: true, completion: nil)
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true, completion: nil)
        guard let image = info[.originalImage] as? UIImage,
              let fileName = DataStore.shared.saveImage(image) else { return }
        pendingImageFileName = fileName
        attachmentView.image = image
        attachmentView.isHidden = false
        attachmentWidthConstraint.constant = 38
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "Написать сообщение…" {
            textView.text = ""
            textView.textColor = ThemeManager.shared.palette.primaryText
        }
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textView.text = "Написать сообщение…"
            textView.textColor = ThemeManager.shared.palette.placeholder
        }
    }

    @objc private func sendMessage() {
        let rawText = inputViewText.text == "Написать сообщение…" ? "" : inputViewText.text
        let text = rawText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty || pendingImageFileName != nil else { return }
        guard !isSending else { return }

        guard KeychainStore.readAPIKey()?.isEmpty == false else {
            let alert = UIAlertController(title: "Нужен API-ключ", message: "Добавь свой ключ OpenAI в настройках. Он хранится локально в iOS Keychain.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Открыть настройки", style: .default, handler: { _ in self.openSettings() }))
            alert.addAction(UIAlertAction(title: "Позже", style: .cancel, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }

        let userMessage = ChatMessage(role: "user", text: text, imageFileName: pendingImageFileName)
        DataStore.shared.append(userMessage)
        messages = DataStore.shared.messages
        pendingImageFileName = nil
        attachmentView.image = nil
        attachmentView.isHidden = true
        attachmentWidthConstraint.constant = 0
        inputViewText.text = "Написать сообщение…"
        inputViewText.textColor = ThemeManager.shared.palette.placeholder
        inputViewText.resignFirstResponder()
        refreshEmptyState()
        tableView.reloadData()
        scrollToBottom()

        isSending = true
        sendButton.isEnabled = false
        sendButton.alpha = 0.55
        let model = UserDefaults.standard.string(forKey: "opengpt.model") ?? "gpt-6.2-sol"
        let context = Array(messages.suffix(24))
        OpenAIClient.shared.send(messages: context, agent: activeAgent, model: model) { result in
            DispatchQueue.main.async {
                self.isSending = false
                self.sendButton.isEnabled = true
                self.sendButton.alpha = 1
                switch result {
                case .success(let response):
                    let message = ChatMessage(role: "assistant", text: response)
                    DataStore.shared.append(message)
                case .failure(let error):
                    let message = ChatMessage(role: "assistant", text: "Ошибка: \(error.localizedDescription)")
                    DataStore.shared.append(message)
                }
                self.messages = DataStore.shared.messages
                self.tableView.reloadData()
                self.refreshEmptyState()
                self.scrollToBottom()
            }
        }
    }

    private func refreshEmptyState() {
        emptyLabel.isHidden = !messages.isEmpty
    }

    private func scrollToBottom() {
        guard !messages.isEmpty else { return }
        DispatchQueue.main.async {
            let index = IndexPath(row: self.messages.count - 1, section: 0)
            if self.tableView.numberOfRows(inSection: 0) > index.row {
                self.tableView.scrollToRow(at: index, at: .bottom, animated: false)
            }
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MessageCell.reuseIdentifier, for: indexPath) as! MessageCell
        cell.configure(message: messages[indexPath.row])
        return cell
    }
}

final class MessageCell: UITableViewCell {
    static let reuseIdentifier = "OpenGPT.MessageCell"
    private let bubble = UIView()
    private let stack = UIStackView()
    private let messageLabel = UILabel()
    private let photoView = UIImageView()
    private var leadingAlignment: NSLayoutConstraint?
    private var trailingAlignment: NSLayoutConstraint?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = ThemeManager.shared.palette.background
        contentView.backgroundColor = ThemeManager.shared.palette.background

        bubble.translatesAutoresizingMaskIntoConstraints = false
        bubble.layer.cornerRadius = 17
        bubble.clipsToBounds = true
        contentView.addSubview(bubble)

        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 7
        bubble.addSubview(stack)

        photoView.translatesAutoresizingMaskIntoConstraints = false
        photoView.contentMode = .scaleAspectFill
        photoView.clipsToBounds = true
        photoView.layer.cornerRadius = 10
        photoView.heightAnchor.constraint(equalToConstant: 142).isActive = true
        photoView.widthAnchor.constraint(equalToConstant: 210).isActive = true
        stack.addArrangedSubview(photoView)

        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        messageLabel.numberOfLines = 0
        messageLabel.textColor = ThemeManager.shared.palette.primaryText
        stack.addArrangedSubview(messageLabel)

        NSLayoutConstraint.activate([
            bubble.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            bubble.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            bubble.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.84),
            stack.topAnchor.constraint(equalTo: bubble.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: bubble.bottomAnchor, constant: -10),
            stack.leadingAnchor.constraint(equalTo: bubble.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: bubble.trailingAnchor, constant: -12)
        ])
        leadingAlignment = bubble.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14)
        trailingAlignment = bubble.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoView.image = nil
        photoView.isHidden = true
        messageLabel.text = nil
        leadingAlignment?.isActive = false
        trailingAlignment?.isActive = false
    }

    func configure(message: ChatMessage) {
        let isUser = message.role == "user"
        let palette = ThemeManager.shared.palette
        bubble.backgroundColor = isUser ? palette.userBubble : palette.assistantBubble
        messageLabel.text = message.text.isEmpty && message.imageFileName != nil ? "Изображение" : message.text
        messageLabel.textColor = palette.primaryText
        backgroundColor = palette.background
        contentView.backgroundColor = palette.background
        leadingAlignment?.isActive = !isUser
        trailingAlignment?.isActive = isUser

        if let fileName = message.imageFileName,
           let url = DataStore.shared.imageURL(for: fileName),
           let image = UIImage(contentsOfFile: url.path) {
            photoView.image = image
            photoView.isHidden = false
        } else {
            photoView.isHidden = true
        }
        messageLabel.isHidden = message.text.isEmpty && message.imageFileName != nil
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255.0,
                  green: CGFloat((hex >> 8) & 0xFF) / 255.0,
                  blue: CGFloat(hex & 0xFF) / 255.0,
                  alpha: 1.0)
    }
}
