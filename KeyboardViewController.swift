import UIKit

private struct KeyboardCommand: Codable {
    let id: UUID
    let title: String
    let text: String
    let category: String
    let adminLevel: Int?
    let specEnabled: Bool?
}

final class KeyboardViewController: UIInputViewController {

    private let appGroup = "group.com.gtaiphone.tools"
    private let storageKey = "savedCommands"

    private let categories = [
        "Все", "Админ", "Обычный", "Fam War",
        "Быстрый ответ", "Авто репорт"
    ]

    private let design = KeyboardView()
    private let mainStack = UIStackView()
    private let commandStack = UIStackView()
    private let keyboardStack = UIStackView()

    private let specButton = UIButton(type: .system)

    private var commands: [KeyboardCommand] = []
    private var categoryButtonMap: [String: UIButton] = [:]

    private var selectedCategory = "Все"
    private var selectedLevel = 1
    private var levelAvailable = false
    private var pendingSpecID = ""

    private enum ActiveField {
        case id
        case duration
        case admin
    }

    private var activeField: ActiveField = .id

    private var playerID = ""
    private var duration = ""
    private var adminName = ""
    private var durationUnit = "дн."
    private var shifted = true

    private let idButton = UIButton(type: .system)
    private let durationButton = UIButton(type: .system)
    private let adminButton = UIButton(type: .system)
    private let durationUnitButton = UIButton(type: .system)
    private let levelLabel = UILabel()

    private let letters = [
        ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
        ["a", "s", "d", "f", "g", "h", "j", "k", "l"],
        ["⇧", "z", "x", "c", "v", "b", "n", "m", "⌫"]
    ]

    private let digits = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["⌫", "0", "✓"]
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        buildInterface()
        reloadSharedData()
        refreshFields()
        refreshKeyboard()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadSharedData()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reloadSharedData()
    }

    private func reloadSharedData() {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            levelAvailable = false
            selectedLevel = 1
            levelLabel.text = "LVL ?"
            commands = []
            refreshCommands()
            return
        }

        defaults.synchronize()

        // Чтение уровня администрации
        if let storedValue = defaults.object(forKey: "adminLevel") {
            var level: Int?

            if let number = storedValue as? NSNumber {
                level = number.intValue
            } else if let string = storedValue as? String {
                level = Int(string)
            }

            if let level, (1...5).contains(level) {
                selectedLevel = level
                levelAvailable = true
                levelLabel.text = "LVL \(level)"
            } else {
                levelAvailable = false
                levelLabel.text = "LVL ?"
            }
        } else {
            levelAvailable = false
            levelLabel.text = "LVL ?"
        }

        // Загрузка сохранённых команд
        guard let data = defaults.data(forKey: storageKey) else {
            commands = []
            refreshCommands()
            return
        }

        do {
            let savedCommands = try JSONDecoder().decode(
                [KeyboardCommand].self,
                from: data
            )

            if levelAvailable {
                commands = savedCommands.filter {
                    ($0.adminLevel ?? 1) <= selectedLevel
                }
            } else {
                commands = savedCommands
            }
        } catch {
            commands = []
        }

        refreshCommands()
    }

    private func buildInterface() {
        view.backgroundColor = design.backgroundColorCustom

        mainStack.axis = .vertical
        mainStack.spacing = 3
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(
                equalTo: view.topAnchor,
                constant: 4
            ),
            mainStack.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 4
            ),
            mainStack.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -4
            ),
            mainStack.bottomAnchor.constraint(
                equalTo: view.bottomAnchor,
                constant: -4
            )
        ])

        buildHeader()
        buildFormFields()
        buildCategories()
        buildCommandsRow()
        buildSpecButton()
        buildKeyboard()

        let height = view.heightAnchor.constraint(equalToConstant: 360)
        height.priority = .defaultHigh
        height.isActive = true
    }

    private func buildHeader() {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .center

        let title = UILabel()
        title.text = "GTAIPHONE TOOLS"
        title.textColor = .white
        title.font = .systemFont(ofSize: 11, weight: .black)

        levelLabel.text = levelAvailable
            ? "LVL \(selectedLevel)"
            : "LVL ?"

        levelLabel.textColor = design.glowColor
        levelLabel.font = .systemFont(ofSize: 10, weight: .bold)

        row.addArrangedSubview(title)
        row.addArrangedSubview(UIView())
        row.addArrangedSubview(levelLabel)

        row.heightAnchor.constraint(equalToConstant: 16).isActive = true
        mainStack.addArrangedSubview(row)
    }

    private func buildFormFields() {
        let firstRow = UIStackView()
        firstRow.axis = .horizontal
        firstRow.spacing = 5
        firstRow.distribution = .fillEqually

        configureFieldButton(idButton, title: "ID")
        configureFieldButton(durationButton, title: "Срок")

        idButton.addAction(UIAction { [weak self] _ in
            self?.activeField = .id
            self?.refreshFields()
            self?.refreshKeyboard()
        }, for: .touchUpInside)

        durationButton.addAction(UIAction { [weak self] _ in
            self?.activeField = .duration
            self?.refreshFields()
            self?.refreshKeyboard()
        }, for: .touchUpInside)

        firstRow.addArrangedSubview(idButton)
        firstRow.addArrangedSubview(durationButton)

        let secondRow = UIStackView()
        secondRow.axis = .horizontal
        secondRow.spacing = 5

        configureFieldButton(adminButton, title: "Администратор")

        adminButton.addAction(UIAction { [weak self] _ in
            self?.activeField = .admin
            self?.refreshFields()
            self?.refreshKeyboard()
        }, for: .touchUpInside)

        durationUnitButton.setTitle(durationUnit, for: .normal)
        durationUnitButton.setTitleColor(.white, for: .normal)
        durationUnitButton.titleLabel?.font =
            .systemFont(ofSize: 11, weight: .bold)
        durationUnitButton.backgroundColor = design.accentColor
        durationUnitButton.layer.cornerRadius = 7

        durationUnitButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }

            self.durationUnit =
                self.durationUnit == "дн." ? "мин." : "дн."

            self.durationUnitButton.setTitle(
                self.durationUnit,
                for: .normal
            )

            self.refreshFields()
        }, for: .touchUpInside)

        durationUnitButton.widthAnchor.constraint(
            equalToConstant: 55
        ).isActive = true

        secondRow.addArrangedSubview(adminButton)
        secondRow.addArrangedSubview(durationUnitButton)

        let generateButton = design.createButton(
            title: "СФОРМИРОВАТЬ",
            special: true
        )

        generateButton.addAction(UIAction { [weak self] _ in
            self?.generateForm()
        }, for: .touchUpInside)

        generateButton.heightAnchor.constraint(
            equalToConstant: 25
        ).isActive = true

        firstRow.heightAnchor.constraint(
            equalToConstant: 26
        ).isActive = true

        secondRow.heightAnchor.constraint(
            equalToConstant: 26
        ).isActive = true

        mainStack.addArrangedSubview(firstRow)
        mainStack.addArrangedSubview(secondRow)
        mainStack.addArrangedSubview(generateButton)
    }

    private func configureFieldButton(
        _ button: UIButton,
        title: String
    ) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font =
            .systemFont(ofSize: 11, weight: .semibold)

        button.backgroundColor = design.keyColor
        button.layer.cornerRadius = 7
        button.layer.borderWidth = 1
        button.layer.borderColor = design.accentColor.cgColor

        button.contentEdgeInsets = UIEdgeInsets(
            top: 3,
            left: 7,
            bottom: 3,
            right: 7
        )
    }

    private func refreshFields() {
        idButton.setTitle(
            playerID.isEmpty
                ? "ID: не указан"
                : "ID: \(playerID)",
            for: .normal
        )

        durationButton.setTitle(
            duration.isEmpty
                ? "Срок: не указан"
                : "Срок: \(duration) \(durationUnit)",
            for: .normal
        )

        adminButton.setTitle(
            adminName.isEmpty
                ? "Админ: не указан"
                : "Админ: \(adminName)",
            for: .normal
        )

        idButton.backgroundColor =
            activeField == .id
            ? design.accentColor
            : design.keyColor

        durationButton.backgroundColor =
            activeField == .duration
            ? design.accentColor
            : design.keyColor

        adminButton.backgroundColor =
            activeField == .admin
            ? design.accentColor
            : design.keyColor
    }

    private func generateForm() {
        guard !playerID.isEmpty ||
              !duration.isEmpty ||
              !adminName.isEmpty else {
            return
        }

        var parts: [String] = []

        if !playerID.isEmpty {
            parts.append("ID: \(playerID)")
        }

        if !duration.isEmpty {
            parts.append("Срок: \(duration) \(durationUnit)")
        }

        if !adminName.isEmpty {
            parts.append("| \(adminName)")
        }

        textDocumentProxy.insertText(
            parts.joined(separator: " ") + " "
        )

        playerID = ""
        duration = ""
        adminName = ""
        activeField = .id

        refreshFields()
        refreshKeyboard()
    }

    private func buildCategories() {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false

        scroll.heightAnchor.constraint(
            equalToConstant: 24
        ).isActive = true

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
            button.titleLabel?.font =
                .systemFont(ofSize: 9, weight: .bold)

            button.backgroundColor = design.keyColor
            button.layer.cornerRadius = 7

            button.contentEdgeInsets = UIEdgeInsets(
                top: 0,
                left: 9,
                bottom: 0,
                right: 9
            )

            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }

                self.selectedCategory = category
                self.refreshCommands()
            }, for: .touchUpInside)

            categoryButtonMap[category] = button
            row.addArrangedSubview(button)
        }

        mainStack.addArrangedSubview(scroll)
    }

    private func buildCommandsRow() {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false

        scroll.heightAnchor.constraint(
            equalToConstant: 25
        ).isActive = true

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

    private func buildSpecButton() {
        specButton.setTitle("ВСТАВИТЬ /sp", for: .normal)
        specButton.setTitleColor(.white, for: .normal)

        specButton.titleLabel?.font =
            .systemFont(ofSize: 11, weight: .bold)

        specButton.backgroundColor = design.accentColor
        specButton.layer.cornerRadius = 7
        specButton.isHidden = true

        specButton.heightAnchor.constraint(
            equalToConstant: 24
        ).isActive = true

        specButton.addAction(UIAction { [weak self] _ in
            guard let self,
                  !self.pendingSpecID.isEmpty else {
                return
            }

            self.textDocumentProxy.insertText(
                "/sp \(self.pendingSpecID)"
            )

            self.pendingSpecID = ""
            self.specButton.isHidden = true
        }, for: .touchUpInside)

        mainStack.addArrangedSubview(specButton)
    }

    private func refreshCommands() {
        for (category, button) in categoryButtonMap {
            button.backgroundColor =
                category == selectedCategory
                ? design.accentColor
                : design.keyColor
        }

        commandStack.arrangedSubviews.forEach {
            commandStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let items = commands.filter {
            selectedCategory == "Все" ||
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

            button.titleLabel?.font =
                .systemFont(ofSize: 10, weight: .bold)

            button.backgroundColor = design.keyColor
            button.layer.cornerRadius = 7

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

        text = text.replacingOccurrences(
            of: "{Id}",
            with: playerID
        )

        text = text.replacingOccurrences(
            of: "{ID}",
            with: playerID
        )

        text = text.replacingOccurrences(
            of: "{id}",
            with: playerID
        )

        text = text.replacingOccurrences(
            of: "{срок дн./мин.}",
            with: duration.isEmpty
                ? ""
                : "\(duration) \(durationUnit)"
        )

        text = text.replacingOccurrences(
            of: "{Срок}",
            with: duration
        )

        text = text.replacingOccurrences(
            of: "{срок}",
            with: duration
        )

        text = text.replacingOccurrences(
            of: "{ник адм}",
            with: adminName
        )

        text = text.replacingOccurrences(
            of: "{Админ}",
            with: adminName
        )

        text = text.replacingOccurrences(
            of: "{админ}",
            with: adminName
        )

        textDocumentProxy.insertText(text)

        if command.specEnabled == true && !playerID.isEmpty {
            pendingSpecID = playerID

            specButton.setTitle(
                "ВСТАВИТЬ /sp \(pendingSpecID)",
                for: .normal
            )

            specButton.isHidden = false
        } else {
            pendingSpecID = ""
            specButton.isHidden = true
        }
    }

    private func buildKeyboard() {
        keyboardStack.axis = .vertical
        keyboardStack.spacing = 3

        mainStack.addArrangedSubview(keyboardStack)
    }

    private func refreshKeyboard() {
        keyboardStack.arrangedSubviews.forEach {
            keyboardStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        if activeField == .admin {
            buildLetterKeyboard()
        } else {
            buildNumberKeyboard()
        }
    }

    private func buildNumberKeyboard() {
        for keys in digits {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 5
            row.distribution = .fillEqually

            for key in keys {
                let button = design.createButton(
                    title: key,
                    special: key == "⌫" || key == "✓"
                )

                button.addAction(UIAction { [weak self] _ in
                    self?.handleNumberKey(key)
                }, for: .touchUpInside)

                row.addArrangedSubview(button)
            }

            row.heightAnchor.constraint(
                equalToConstant: 31
            ).isActive = true

            keyboardStack.addArrangedSubview(row)
        }

        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 5
        bottom.distribution = .fillEqually

        let globe = design.createButton(
            title: "🌐",
            special: true
        )

        globe.addAction(UIAction { [weak self] _ in
            self?.advanceToNextInputMode()
        }, for: .touchUpInside)

        let clear = design.createButton(
            title: "Очистить",
            special: true
        )

        clear.addAction(UIAction { [weak self] _ in
            self?.clearActiveField()
        }, for: .touchUpInside)

        bottom.addArrangedSubview(globe)
        bottom.addArrangedSubview(clear)

        bottom.heightAnchor.constraint(
            equalToConstant: 26
        ).isActive = true

        keyboardStack.addArrangedSubview(bottom)
    }

    private func handleNumberKey(_ key: String) {
        switch key {
        case "⌫":
            switch activeField {
            case .id:
                if !playerID.isEmpty {
                    playerID.removeLast()
                }

            case .duration:
                if !duration.isEmpty {
                    duration.removeLast()
                }

            case .admin:
                if !adminName.isEmpty {
                    adminName.removeLast()
                }
            }

        case "✓":
            if activeField == .id {
                activeField = .duration
            } else if activeField == .duration {
                activeField = .admin
            } else {
                activeField = .id
            }

            refreshKeyboard()

        default:
            switch activeField {
            case .id:
                playerID.append(key)

            case .duration:
                duration.append(key)

            case .admin:
                adminName.append(key)
            }
        }

        refreshFields()
    }

    private func clearActiveField() {
        switch activeField {
        case .id:
            playerID = ""

        case .duration:
            duration = ""

        case .admin:
            adminName = ""
        }

        refreshFields()
    }

    private func buildLetterKeyboard() {
        for (index, keys) in letters.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually

            if index == 1 {
                row.layoutMargins = UIEdgeInsets(
                    top: 0,
                    left: 12,
                    bottom: 0,
                    right: 12
                )

                row.isLayoutMarginsRelativeArrangement = true
            }

            for key in keys {
                let title =
                    key == "⇧" || key == "⌫"
                    ? key
                    : (shifted ? key.uppercased() : key)

                let button = design.createButton(
                    title: title,
                    special: key == "⇧" || key == "⌫"
                )

                button.addAction(UIAction { [weak self] _ in
                    self?.handleLetterKey(key)
                }, for: .touchUpInside)

                row.addArrangedSubview(button)
            }

            row.heightAnchor.constraint(
                equalToConstant: 32
            ).isActive = true

            keyboardStack.addArrangedSubview(row)
        }

        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 4
        bottom.distribution = .fillEqually

        let globe = design.createButton(
            title: "🌐",
            special: true
        )

        globe.addAction(UIAction { [weak self] _ in
            self?.advanceToNextInputMode()
        }, for: .touchUpInside)

        let numbers = design.createButton(
            title: "123",
            special: true
        )

        numbers.addAction(UIAction { [weak self] _ in
            self?.activeField = .id
            self?.refreshFields()
            self?.refreshKeyboard()
        }, for: .touchUpInside)

        let space = design.createButton(
            title: "Space",
            special: true
        )

        space.addAction(UIAction { [weak self] _ in
            self?.adminName.append(" ")
            self?.refreshFields()
        }, for: .touchUpInside)

        let dot = design.createButton(
            title: ".",
            special: true
        )

        dot.addAction(UIAction { [weak self] _ in
            self?.adminName.append(".")
            self?.refreshFields()
        }, for: .touchUpInside)

        bottom.addArrangedSubview(globe)
        bottom.addArrangedSubview(numbers)
        bottom.addArrangedSubview(space)
        bottom.addArrangedSubview(dot)

        bottom.heightAnchor.constraint(
            equalToConstant: 26
        ).isActive = true

        keyboardStack.addArrangedSubview(bottom)
    }

    private func handleLetterKey(_ key: String) {
        switch key {
        case "⇧":
            shifted.toggle()
            refreshKeyboard()

        case "⌫":
            if !adminName.isEmpty {
                adminName.removeLast()
            }

        default:
            adminName.append(
                shifted ? key.uppercased() : key
            )

            shifted = false
        }

        refreshFields()
    }
}
