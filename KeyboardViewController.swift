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
        "Обычный", "Админ", "Fam War",
        "Быстрый ответ", "Авто репорт"
    ]

    private let design = KeyboardView()
    private let mainStack = UIStackView()
    private let commandStack = UIStackView()
    private let suggestionStack = UIStackView()
    private let letterContainer = UIStackView()

    private let idButton = UIButton(type: .system)
    private let levelLabel = UILabel()

    private let checker = UITextChecker()

    private var commands: [KeyboardCommand] = []
    private var categoryButtons: [String: UIButton] = [:]

    private var selectedCategory = "Обычный"
    private var selectedLevel = 1

    private var idValue = ""
    private var idEntryMode = false
    private var numberMode = false
    private var shifted = true

    private let letters = [
        ["й", "ц", "у", "к", "е", "н", "г", "ш", "щ", "з", "х"],
        ["ф", "ы", "в", "а", "п", "р", "о", "л", "д", "ж", "э"],
        ["⇧", "я", "ч", "с", "м", "и", "т", "ь", "б", "ю", "⌫"]
    ]

    private let numbers = [
        ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
        ["@", "#", "$", "&", "*", "-", "+", "(", ")", "/"],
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
        updateShiftState()
    }

    override func textWillChange(_ textInput: UITextInput?) {}

    // MARK: - Данные

    private func loadCommands() {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            commands = []
            return
        }

        let level = defaults.integer(forKey: "adminLevel")
        selectedLevel = (1...5).contains(level) ? level : 1

        levelLabel.text = "LVL \(selectedLevel)"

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

    // MARK: - Основной интерфейс

    private func buildKeyboard() {
        view.backgroundColor = design.backgroundColorCustom

        mainStack.axis = .vertical
        mainStack.spacing = 6
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 7),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            mainStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6)
        ])

        buildHeader()
        buildIDRow()
        buildCategories()
        buildCommandsRow()
        buildSuggestions()
        buildLetterRows()
        buildBottomRow()

        let height = view.heightAnchor.constraint(equalToConstant: 350)
        height.priority = .defaultHigh
        height.isActive = true
    }

    // MARK: - Заголовок

    private func buildHeader() {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .center

        let title = UILabel()
        title.text = "GTAIPHONE TOOLS"
        title.textColor = .white
        title.font = .systemFont(ofSize: 11, weight: .black)

        levelLabel.text = "LVL \(selectedLevel)"
        levelLabel.textColor = design.glowColor
        levelLabel.font = .systemFont(ofSize: 10, weight: .bold)

        row.addArrangedSubview(title)
        row.addArrangedSubview(UIView())
        row.addArrangedSubview(levelLabel)

        row.heightAnchor.constraint(equalToConstant: 17).isActive = true
        mainStack.addArrangedSubview(row)
    }

    // MARK: - ID

    private func buildIDRow() {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6

        idButton.setTitle("ID: Введи ID игрока", for: .normal)
        idButton.setTitleColor(.white, for: .normal)
        idButton.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        idButton.contentHorizontalAlignment = .left
        idButton.contentEdgeInsets = UIEdgeInsets(
            top: 0, left: 10, bottom: 0, right: 5
        )
        idButton.backgroundColor = design.keyColor
        idButton.layer.cornerRadius = 7
        idButton.layer.borderWidth = 1
        idButton.layer.borderColor = design.accentColor.cgColor

        idButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.idEntryMode = true
            self.numberMode = true
            self.refreshKeyboardRows()
            self.updateIDLabel()
        }, for: .touchUpInside)

        row.addArrangedSubview(idButton)

        let clear = makeSpecialButton("✕") { [weak self] in
            self?.idValue = ""
            self?.updateIDLabel()
        }

        clear.widthAnchor.constraint(equalToConstant: 36).isActive = true
        row.addArrangedSubview(clear)

        row.heightAnchor.constraint(equalToConstant: 30).isActive = true
        mainStack.addArrangedSubview(row)
    }

    private func updateIDLabel() {
        let value = idValue.isEmpty ? "Введи ID игрока" : idValue
        idButton.setTitle("ID: \(value)", for: .normal)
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
            button.titleLabel?.font = .systemFont(ofSize: 9, weight: .bold)
            button.backgroundColor = design.keyColor
            button.layer.cornerRadius = 7
            button.contentEdgeInsets = UIEdgeInsets(
                top: 0, left: 9, bottom: 0, right: 9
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
        scroll.heightAnchor.constraint(equalToConstant: 32).isActive = true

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
            button.backgroundColor = category == selectedCategory
                ? design.accentColor
                : design.keyColor
        }

        commandStack.arrangedSubviews.forEach {
            commandStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        if selectedCategory == "Обычный" {
            let label = UILabel()
            label.text = "Стандартный ввод текста"
            label.textColor = .lightGray
            label.font = .systemFont(ofSize: 10)
            commandStack.addArrangedSubview(label)
            return
        }

        let items = commands.filter {
            $0.category == selectedCategory
        }

        if items.isEmpty {
            let label = UILabel()
            label.text = "Нет сохранённых команд"
            label.textColor = .lightGray
            label.font = .systemFont(ofSize: 10)
            commandStack.addArrangedSubview(label)
            return
        }

        for command in items {
            let button = UIButton(type: .system)
            button.setTitle(command.title, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 10, weight: .bold)
            button.backgroundColor = design.keyColor
            button.layer.cornerRadius = 7
            button.contentEdgeInsets = UIEdgeInsets(
                top: 0, left: 10, bottom: 0, right: 10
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

    // MARK: - Автокоррекция и подсказки

    private func buildSuggestions() {
        suggestionStack.axis = .horizontal
        suggestionStack.spacing = 5
        suggestionStack.distribution = .fillEqually
        suggestionStack.heightAnchor.constraint(equalToConstant: 27).isActive = true

        mainStack.addArrangedSubview(suggestionStack)
    }

    private func updateSuggestions() {
        suggestionStack.arrangedSubviews.forEach {
            suggestionStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let context = textDocumentProxy.documentContextBeforeInput ?? ""
        let word = String(
            context.split(whereSeparator: {
                $0.isWhitespace || $0.isNewline
            }).last ?? ""
        )

        let suggestions = suggestionsFor(word)

        for index in 0..<3 {
            let title: String

            if index < suggestions.count {
                title = suggestions[index]
            } else if index == 1 {
                title = word
            } else {
                title = ""
            }

            let button = UIButton(type: .system)
            button.setTitle(title, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 12, weight: .medium)
            button.backgroundColor = design.keyColor
            button.layer.cornerRadius = 6

            if !title.isEmpty && title != word {
                button.addAction(UIAction { [weak self] _ in
                    self?.replaceLastWord(with: title)
                }, for: .touchUpInside)
            }

            suggestionStack.addArrangedSubview(button)
        }
    }

    private func suggestionsFor(_ word: String) -> [String] {
        guard !word.isEmpty else { return [] }

        let nsWord = word as NSString
        let range = NSRange(location: 0, length: nsWord.length)

        return checker.guesses(
            forWordRange: range,
            in: word,
            language: "ru_RU"
        ) ?? []
    }

    private func replaceLastWord(with replacement: String) {
        let context = textDocumentProxy.documentContextBeforeInput ?? ""
        let word = String(
            context.split(whereSeparator: {
                $0.isWhitespace || $0.isNewline
            }).last ?? ""
        )

        guard !word.isEmpty else { return }

        for _ in word {
            textDocumentProxy.deleteBackward()
        }

        textDocumentProxy.insertText(replacement)
        updateSuggestions()
    }

    private func correctLastWordIfNeeded() {
        let context = textDocumentProxy.documentContextBeforeInput ?? ""
        let nsContext = context as NSString

        guard nsContext.length > 0 else { return }

        let range = checker.rangeOfMisspelledWord(
            in: context,
            range: NSRange(location: 0, length: nsContext.length),
            startingAt: 0,
            wrap: false,
            language: "ru_RU"
        )

        guard range.location != NSNotFound,
              NSMaxRange(range) == nsContext.length else {
            return
        }

        let guesses = checker.guesses(
            forWordRange: range,
            in: context,
            language: "ru_RU"
        ) ?? []

        guard let correction = guesses.first else { return }

        for _ in 0..<range.length {
            textDocumentProxy.deleteBackward()
        }

        textDocumentProxy.insertText(correction)
    }

    // MARK: - Буквы

    private func buildLetterRows() {
        letterContainer.axis = .vertical
        letterContainer.spacing = 7
        mainStack.addArrangedSubview(letterContainer)

        refreshKeyboardRows()
    }

    private func refreshKeyboardRows() {
        letterContainer.arrangedSubviews.forEach {
            letterContainer.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let rows = numberMode ? numbers : letters

        for (index, keys) in rows.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually

            if !numberMode && index == 1 {
                row.isLayoutMarginsRelativeArrangement = true
                row.layoutMargins = UIEdgeInsets(
                    top: 0, left: 13, bottom: 0, right: 13
                )
            }

            if !numberMode && index == 2 {
                row.isLayoutMarginsRelativeArrangement = true
                row.layoutMargins = UIEdgeInsets(
                    top: 0, left: 0, bottom: 0, right: 0
                )
            }

            for key in keys {
                let special = ["⇧", "⌫", "#+="].contains(key)

                let button = design.createButton(
                    title: displayKey(key),
                    special: special
                )

                button.addAction(UIAction { [weak self] _ in
                    self?.handleKey(key)
                }, for: .touchUpInside)

                row.addArrangedSubview(button)
            }

            row.heightAnchor.constraint(equalToConstant: 40).isActive = true
            letterContainer.addArrangedSubview(row)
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

    private func updateShiftState() {
        let context = textDocumentProxy.documentContextBeforeInput ?? ""

        let shouldShift = context.isEmpty ||
            context.last == "." ||
            context.last == "!" ||
            context.last == "?" ||
            context.last == "\n"

        if !idEntryMode && !numberMode && shifted != shouldShift {
            shifted = shouldShift
            refreshKeyboardRows()
        }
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
                if key.rangeOfCharacter(from: .decimalDigits) != nil {
                    idValue.append(key)
                    updateIDLabel()
                }
                return
            }

            let output = shifted ? key.uppercased() : key
            textDocumentProxy.insertText(output)

            if shifted {
                shifted = false
                refreshKeyboardRows()
            }

            updateSuggestions()
        }
    }

    // MARK: - Нижняя строка

    private func buildBottomRow() {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 4
        row.distribution = .fillEqually

        let number = makeSpecialButton("123") { [weak self] in
            guard let self else { return }
            self.numberMode = true
            self.idEntryMode = false
            self.refreshKeyboardRows()
        }

        let globe = makeSpecialButton("🌐") { [weak self] in
            self?.advanceToNextInputMode()
        }

        let comma = makeSpecialButton(",") { [weak self] in
            self?.textDocumentProxy.insertText(",")
            self?.updateSuggestions()
        }

        let space = makeSpecialButton("Русский") { [weak self] in
            self?.textDocumentProxy.insertText(" ")
            self?.updateSuggestions()
        }

        let dot = makeSpecialButton(".") { [weak self] in
            self?.textDocumentProxy.insertText(".")
            self?.updateSuggestions()
        }

        let enter = makeSpecialButton("↵") { [weak self] in
            guard let self else { return }

            self.correctLastWordIfNeeded()
            self.textDocumentProxy.insertText("\n")
            self.updateSuggestions()
        }

        row.addArrangedSubview(number)
        row.addArrangedSubview(globe)
        row.addArrangedSubview(comma)
        row.addArrangedSubview(space)
        row.addArrangedSubview(dot)
        row.addArrangedSubview(enter)

        row.heightAnchor.constraint(equalToConstant: 40).isActive = true
        mainStack.addArrangedSubview(row)

        // Автокоррекция также срабатывает при пробеле.
        space.removeTarget(nil, action: nil, for: .allEvents)
        space.addAction(UIAction { [weak self] _ in
            guard let self else { return }

            self.correctLastWordIfNeeded()
            self.textDocumentProxy.insertText(" ")
            self.updateSuggestions()
        }, for: .touchUpInside)
    }

    private func makeSpecialButton(
        _ title: String,
        action: @escaping () -> Void
    ) -> UIButton {
        let button = design.createButton(title: title, special: true)

        button.addAction(UIAction { _ in
            action()
        }, for: .touchUpInside)

        return button
    }
}
