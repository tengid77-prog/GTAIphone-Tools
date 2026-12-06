import UIKit

private struct KeyboardCommand: Codable {
    let id: UUID
    let title: String
    let text: String
    let category: String
    let adminLevel: Int?
}

final class KeyboardViewController: UIInputViewController {

    private let appGroup = "group.com.gtaiphone.tools"
    private let storageKey = "savedCommands"

    private let categories = [
        "Админ",
        "Обычный",
        "Fam War",
        "Быстрый ответ",
        "Авто репорт"
    ]

    private let keyboardDesign = KeyboardView()

    private var selectedCategory = "Обычный"
    private var selectedLevel = 1

    private var commands: [KeyboardCommand] = []
    private var categoryButtons: [String: UIButton] = [:]

    private var idValue = ""
    private var idEntryMode = false
    private var numberMode = false
    private var shifted = true

    private let idLabel = UILabel()
    private let suggestionStack = UIStackView()
    private let commandStack = UIStackView()
    private let mainStack = UIStackView()

    private let checker = UITextChecker()

    private let letters = [
        ["й", "ц", "у", "к", "е", "н", "г", "ш", "щ", "з", "х"],
        ["ф", "ы", "в", "а", "п", "р", "о", "л", "д", "ж", "э"],
        ["⇧", "я", "ч", "с", "м", "и", "т", "ь", "б", "ю", "⌫"]
    ]

    private let numbers = [
        ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
        ["-", "/", ":", ";", "(", ")", "₽", "&", "@", "\""],
        ["#+=", ".", ",", "?", "!", "'", "⌫"]
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        loadCommands()
        buildKeyboard()
        refreshCommands()
        updateSuggestions()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if let defaults = UserDefaults(suiteName: appGroup) {
            defaults.set(true, forKey: "keyboardHasLaunched")
            defaults.synchronize()
        }

        loadCommands()
        refreshCommands()
        updateSuggestions()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadCommands()
        refreshCommands()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        updateSuggestions()
    }

    override func textWillChange(_ textInput: UITextInput?) {}

    // MARK: - Загрузка команд

    private func loadCommands() {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            commands = []
            return
        }

        let storedLevel = defaults.integer(forKey: "adminLevel")
        selectedLevel = (1...5).contains(storedLevel) ? storedLevel : 1

        guard let data = defaults.data(forKey: storageKey) else {
            commands = []
            return
        }

        do {
            let saved = try JSONDecoder().decode(
                [KeyboardCommand].self,
                from: data
            )

            commands = saved.filter {
                ($0.adminLevel ?? 1) <= selectedLevel
            }
        } catch {
            commands = []
        }
    }

    // MARK: - Построение клавиатуры

    private func buildKeyboard() {
        view.backgroundColor = keyboardDesign.backgroundColorCustom

        mainStack.axis = .vertical
        mainStack.spacing = 6
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(
                equalTo: view.topAnchor,
                constant: 7
            ),
            mainStack.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 5
            ),
            mainStack.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -5
            ),
            mainStack.bottomAnchor.constraint(
                equalTo: view.bottomAnchor,
                constant: -5
            )
        ])

        buildHeader()
        buildIDRow()
        buildCategories()
        buildCommandsRow()
        buildSuggestions()
        buildLetterRows()
        buildBottomRow()

        let height = view.heightAnchor.constraint(
            equalToConstant: 340
        )
        height.priority = .defaultHigh
        height.isActive = true
    }

    // MARK: - Заголовок

    private func buildHeader() {
        let header = UIStackView()
        header.axis = .horizontal
        header.alignment = .center

        let title = UILabel()
        title.text = "GTAIPHONE TOOLS"
        title.textColor = .white
        title.font = .systemFont(ofSize: 12, weight: .black)

        let level = UILabel()
        level.text = "LVL \(selectedLevel)"
        level.textColor = keyboardDesign.glowColor
        level.font = .systemFont(ofSize: 9, weight: .bold)

        header.addArrangedSubview(title)
        header.addArrangedSubview(UIView())
        header.addArrangedSubview(level)

        mainStack.addArrangedSubview(header)
    }

    // MARK: - Поле ID

    private func buildIDRow() {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6
        row.distribution = .fill

        let idButton = UIButton(type: .system)
        idButton.setTitle("ID: Введи ID игрока", for: .normal)
        idButton.setTitleColor(.white, for: .normal)
        idButton.titleLabel?.font = .systemFont(
            ofSize: 11,
            weight: .bold
        )
        idButton.contentHorizontalAlignment = .left
        idButton.contentEdgeInsets = UIEdgeInsets(
            top: 0,
            left: 9,
            bottom: 0,
            right: 5
        )
        idButton.backgroundColor = keyboardDesign.keyColor
        idButton.layer.cornerRadius = 7
        idButton.layer.borderWidth = 1
        idButton.layer.borderColor = keyboardDesign.accentColor.cgColor

        idButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.idEntryMode = true
            self.numberMode = true
            self.updateIDLabel()
            self.refreshKeyboardRows()
        }, for: .touchUpInside)

        idLabel.text = "ID: Введи ID игрока"
        idLabel.textColor = .white
        idLabel.font = .systemFont(ofSize: 11, weight: .bold)
        idLabel.isHidden = true

        row.addArrangedSubview(idButton)

        let clear = makeSpecialButton("✕") { [weak self] in
            self?.idValue = ""
            self?.updateIDLabel()
        }

        clear.widthAnchor.constraint(equalToConstant: 34).isActive = true
        row.addArrangedSubview(clear)

        mainStack.addArrangedSubview(row)

        self.idLabel.isHidden = true
        self.idLabel.text = ""
        self.idLabel.accessibilityLabel = "ID игрока"
        idButton.accessibilityHint = "Нажми, чтобы вводить ID цифрами"
    }

    private func updateIDLabel() {
        // Поле ID отображает введённый номер на самой кнопке.
        if let row = mainStack.arrangedSubviews.first(where: {
            $0 is UIStackView
        }) as? UIStackView,
           let button = row.arrangedSubviews.first as? UIButton {
            let value = idValue.isEmpty ? "Введи ID игрока" : idValue
            button.setTitle("ID: \(value)", for: .normal)
        }
    }

    // MARK: - Категории

    private func buildCategories() {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.heightAnchor.constraint(equalToConstant: 29).isActive = true

        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 5
        row.translatesAutoresizingMaskIntoConstraints = false

        scroll.addSubview(row)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: scroll.topAnchor),
            row.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            row.heightAnchor.constraint(equalTo: scroll.heightAnchor)
        ])

        for category in categories {
            let button = UIButton(type: .system)
            button.setTitle(category, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(
                ofSize: 9,
                weight: .bold
            )
            button.backgroundColor = keyboardDesign.keyColor
            button.layer.cornerRadius = 7
            button.layer.borderWidth = 1
            button.layer.borderColor = keyboardDesign.accentColor.cgColor
            button.contentEdgeInsets = UIEdgeInsets(
                top: 0,
                left: 9,
                bottom: 0,
                right: 9
            )

            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }

                self.selectedCategory = category
                self.idEntryMode = false

                if category == "Обычный" {
                    self.numberMode = false
                }

                self.refreshCommands()
                self.refreshKeyboardRows()
            }, for: .touchUpInside)

            categoryButtons[category] = button
            row.addArrangedSubview(button)
        }

        mainStack.addArrangedSubview(scroll)
    }

    // MARK: - Команды

    private func buildCommandsRow() {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.heightAnchor.constraint(equalToConstant: 34).isActive = true

        commandStack.axis = .horizontal
        commandStack.spacing = 6
        commandStack.translatesAutoresizingMaskIntoConstraints = false

        scroll.addSubview(commandStack)

        NSLayoutConstraint.activate([
            commandStack.topAnchor.constraint(equalTo: scroll.topAnchor),
            commandStack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            commandStack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            commandStack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            commandStack.heightAnchor.constraint(equalTo: scroll.heightAnchor)
        ])

        mainStack.addArrangedSubview(scroll)
    }

    private func refreshCommands() {
        for (category, button) in categoryButtons {
            let active = category == selectedCategory

            button.backgroundColor = active
                ? keyboardDesign.accentColor
                : keyboardDesign.keyColor

            button.layer.borderColor = (
                active
                ? keyboardDesign.glowColor
                : keyboardDesign.accentColor
            ).cgColor
        }

        commandStack.arrangedSubviews.forEach {
            commandStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        guard selectedCategory != "Обычный" else {
            let label = UILabel()
            label.text = "Обычная клавиатура"
            label.textColor = .lightGray
            label.font = .systemFont(ofSize: 9, weight: .medium)
            commandStack.addArrangedSubview(label)
            return
        }

        let items = commands.filter {
            $0.category == selectedCategory
        }

        if items.isEmpty {
            let empty = UILabel()
            empty.text = "Нет сохранённых команд"
            empty.textColor = .lightGray
            empty.font = .systemFont(ofSize: 9)
            commandStack.addArrangedSubview(empty)
            return
        }

        for command in items {
            let button = UIButton(type: .system)
            button.setTitle(command.title, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(
                ofSize: 10,
                weight: .bold
            )
            button.backgroundColor = keyboardDesign.keyColor
            button.layer.cornerRadius = 7
            button.layer.borderWidth = 1
            button.layer.borderColor = keyboardDesign.glowColor.cgColor
            button.contentEdgeInsets = UIEdgeInsets(
                top: 0,
                left: 10,
                bottom: 0,
                right: 10
            )

            button.addAction(UIAction { [weak self] _ in
                self?.insertCommand(command)
            }, for: .touchUpInside)

            commandStack.addArrangedSubview(button)
        }
    }

    private func insertCommand(_ command: KeyboardCommand) {
        var text = command.text

        text = text.replacingOccurrences(of: "{Id}", with: idValue)
        text = text.replacingOccurrences(of: "{ID}", with: idValue)
        text = text.replacingOccurrences(of: "{id}", with: idValue)

        textDocumentProxy.insertText(text)
        updateSuggestions()
    }

    // MARK: - Подсказки

    private func buildSuggestions() {
        suggestionStack.axis = .horizontal
        suggestionStack.spacing = 5
        suggestionStack.distribution = .fillEqually

        suggestionStack.heightAnchor.constraint(
            equalToConstant: 25
        ).isActive = true

        mainStack.addArrangedSubview(suggestionStack)
    }

    private func updateSuggestions() {
        suggestionStack.arrangedSubviews.forEach {
            suggestionStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let context = textDocumentProxy.documentContextBeforeInput ?? ""
        let parts = context.split(whereSeparator: {
            $0.isWhitespace || $0.isNewline
        })

        guard let lastWord = parts.last, !lastWord.isEmpty else {
            for _ in 0..<3 {
                let empty = UILabel()
                empty.text = ""
                suggestionStack.addArrangedSubview(empty)
            }
            return
        }

        let word = String(lastWord)
        let nsWord = word as NSString

        let guesses = checker.guesses(
            forWordRange: NSRange(location: 0, length: nsWord.length),
            in: word,
            language: "ru_RU"
        ) ?? []

        let suggestions = Array(guesses.prefix(3))

        for index in 0..<3 {
            let title = index < suggestions.count
                ? suggestions[index]
                : (index == 1 ? word : "")

            let button = UIButton(type: .system)
            button.setTitle(title, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(
                ofSize: 10,
                weight: .medium
            )
            button.backgroundColor = keyboardDesign.keyColor
            button.layer.cornerRadius = 5

            if !title.isEmpty && title != word {
                button.addAction(UIAction { [weak self] _ in
                    self?.replaceLastWord(with: title)
                }, for: .touchUpInside)
            }

            suggestionStack.addArrangedSubview(button)
        }
    }

    private func replaceLastWord(with replacement: String) {
        let context = textDocumentProxy.documentContextBeforeInput ?? ""
        let parts = context.split(whereSeparator: {
            $0.isWhitespace || $0.isNewline
        })

        guard let lastWord = parts.last else { return }

        for _ in lastWord {
            textDocumentProxy.deleteBackward()
        }

        textDocumentProxy.insertText(replacement)
        updateSuggestions()
    }

    // MARK: - Буквы и цифры

    private func buildLetterRows() {
        refreshKeyboardRows()
    }

    private func refreshKeyboardRows() {
        let oldRows = mainStack.arrangedSubviews.filter {
            $0.accessibilityIdentifier == "keyRow"
        }

        oldRows.forEach {
            mainStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let rows = numberMode ? numbers : letters

        for (rowIndex, keys) in rows.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually
            row.accessibilityIdentifier = "keyRow"

            for key in keys {
                let special = [
                    "⇧", "⌫", "#+="
                ].contains(key)

                let button = keyboardDesign.createButton(
                    title: displayKey(key),
                    special: special
                )

                button.addAction(UIAction { [weak self] _ in
                    self?.handleKey(key)
                }, for: .touchUpInside)

                row.addArrangedSubview(button)
            }

            row.heightAnchor.constraint(
                equalToConstant: rowIndex == 2 ? 35 : 34
            ).isActive = true

            mainStack.addArrangedSubview(row)
        }
    }

    private func displayKey(_ key: String) -> String {
        if key.count == 1,
           key.rangeOfCharacter(from: .letters) != nil,
           shifted {
            return key.uppercased()
        }

        return key
    }

    private func handleKey(_ key: String) {
        switch key {
        case "⇧":
            shifted.toggle()
            refreshKeyboardRows()

        case "⌫":
            if idEntryMode {
                if !idValue.isEmpty {
                    idValue.removeLast()
                    updateIDLabel()
                }
            } else {
                textDocumentProxy.deleteBackward()
                updateSuggestions()
            }

        case "#+=":
            numberMode = false
            refreshKeyboardRows()

        default:
            if idEntryMode {
                if key.count == 1 && key.rangeOfCharacter(
                    from: .decimalDigits
                ) != nil {
                    idValue.append(key)
                    updateIDLabel()
                }
            } else {
                let output = shifted ? key.uppercased() : key
                textDocumentProxy.insertText(output)

                if shifted {
                    shifted = false
                    refreshKeyboardRows()
                }

                updateSuggestions()
            }
        }
    }

    // MARK: - Нижняя строка

    private func buildBottomRow() {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 4
        row.distribution = .fillEqually

        let numberButton = makeSpecialButton(
            numberMode ? "АБВ" : "123"
        ) { [weak self] in
            guard let self else { return }
            self.numberMode.toggle()
            self.idEntryMode = false
            self.refreshKeyboardRows()
        }

        let globe = makeSpecialButton("🌐") { [weak self] in
            self?.advanceToNextInputMode()
        }

        let comma = keyboardDesign.createButton(
            title: ",",
            special: true
        )
        comma.addAction(UIAction { [weak self] _ in
            self?.textDocumentProxy.insertText(",")
            self?.updateSuggestions()
        }, for: .touchUpInside)

        let space = keyboardDesign.createButton(
            title: "Русский",
            special: true
        )
        space.addAction(UIAction { [weak self] _ in
            self?.textDocumentProxy.insertText(" ")
            self?.updateSuggestions()
        }, for: .touchUpInside)

        let dot = keyboardDesign.createButton(
            title: ".",
            special: true
        )
        dot.addAction(UIAction { [weak self] _ in
            self?.textDocumentProxy.insertText(".")
            self?.updateSuggestions()
        }, for: .touchUpInside)

        let enter = makeSpecialButton("↵") { [weak self] in
            self?.textDocumentProxy.insertText("\n")
            self?.updateSuggestions()
        }

        row.addArrangedSubview(numberButton)
        row.addArrangedSubview(globe)
        row.addArrangedSubview(comma)
        row.addArrangedSubview(space)
        row.addArrangedSubview(dot)
        row.addArrangedSubview(enter)

        row.heightAnchor.constraint(equalToConstant: 36).isActive = true
        mainStack.addArrangedSubview(row)
    }

    private func makeSpecialButton(
        _ title: String,
        action: @escaping () -> Void
    ) -> UIButton {
        let button = keyboardDesign.createButton(
            title: title,
            special: true
        )

        button.addAction(UIAction { _ in
            action()
        }, for: .touchUpInside)

        return button
    }
}
