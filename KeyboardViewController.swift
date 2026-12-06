import UIKit

private struct KeyboardCommand: Codable {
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
        "Авто репорт",
        "Быстрый ответ"
    ]

    private let background = UIColor(
        red: 0.025, green: 0.012, blue: 0.065, alpha: 1
    )
    private let panel = UIColor(
        red: 0.12, green: 0.035, blue: 0.18, alpha: 1
    )
    private let purple = UIColor(
        red: 0.72, green: 0.08, blue: 1, alpha: 1
    )
    private let pink = UIColor(
        red: 1, green: 0.08, blue: 0.58, alpha: 1
    )

    private var selectedCategory = "Админ"
    private var selectedLevel = 1
    private var commands: [String: [KeyboardCommand]] = [:]
    private var categoryButtons: [String: UIButton] = [:]
    private let commandStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()

        loadCommands()
        buildKeyboard()
        refreshCommands()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Сообщаем основному приложению, что клавиатура запускалась.
        if let defaults = UserDefaults(suiteName: appGroup) {
            defaults.set(true, forKey: "keyboardHasLaunched")
            defaults.synchronize()
        }

        loadCommands()
        refreshCommands()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadCommands()
        refreshCommands()
    }

    private func loadCommands() {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            commands = [:]
            return
        }

        let storedLevel = defaults.integer(forKey: "adminLevel")
        selectedLevel = (1...5).contains(storedLevel) ? storedLevel : 1

        guard
            let data = defaults.data(forKey: storageKey),
            let saved = try? JSONDecoder().decode(
                [KeyboardCommand].self,
                from: data
            )
        else {
            commands = [:]
            return
        }

        let allowed = saved.filter {
            ($0.adminLevel ?? 1) <= selectedLevel
        }

        commands = Dictionary(
            grouping: allowed,
            by: { $0.category }
        )
    }

    private func buildKeyboard() {
        view.backgroundColor = background

        let main = UIStackView()
        main.axis = .vertical
        main.spacing = 9
        main.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(main)

        NSLayoutConstraint.activate([
            main.topAnchor.constraint(
                equalTo: view.topAnchor,
                constant: 10
            ),
            main.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 9
            ),
            main.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -9
            ),
            main.bottomAnchor.constraint(
                equalTo: view.bottomAnchor,
                constant: -7
            )
        ])

        let title = UILabel()
        title.text = "GTAIPHONE TOOLS"
        title.textColor = .white
        title.font = .systemFont(ofSize: 16, weight: .black)
        title.textAlignment = .center
        main.addArrangedSubview(title)

        let subtitle = UILabel()
        subtitle.text = "GRAND MOBILE  •  УРОВЕНЬ \(selectedLevel)"
        subtitle.textColor = pink
        subtitle.font = .systemFont(ofSize: 9, weight: .bold)
        subtitle.textAlignment = .center
        main.addArrangedSubview(subtitle)

        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.heightAnchor.constraint(
            equalToConstant: 36
        ).isActive = true

        let categoryRow = UIStackView()
        categoryRow.axis = .horizontal
        categoryRow.spacing = 6
        categoryRow.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(categoryRow)

        NSLayoutConstraint.activate([
            categoryRow.topAnchor.constraint(
                equalTo: scroll.topAnchor
            ),
            categoryRow.bottomAnchor.constraint(
                equalTo: scroll.bottomAnchor
            ),
            categoryRow.leadingAnchor.constraint(
                equalTo: scroll.leadingAnchor
            ),
            categoryRow.trailingAnchor.constraint(
                equalTo: scroll.trailingAnchor
            ),
            categoryRow.heightAnchor.constraint(
                equalTo: scroll.heightAnchor
            )
        ])

        for category in categories {
            let button = UIButton(type: .system)
            button.setTitle(category, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(
                ofSize: 10,
                weight: .bold
            )
            button.backgroundColor = panel
            button.layer.cornerRadius = 11
            button.layer.borderWidth = 1
            button.layer.borderColor = purple.cgColor
            button.contentEdgeInsets = UIEdgeInsets(
                top: 0,
                left: 9,
                bottom: 0,
                right: 9
            )

            button.addAction(UIAction { [weak self] _ in
                self?.selectedCategory = category
                self?.refreshCommands()
            }, for: .touchUpInside)

            categoryButtons[category] = button
            categoryRow.addArrangedSubview(button)
        }

        main.addArrangedSubview(scroll)

        commandStack.axis = .vertical
        commandStack.spacing = 7
        main.addArrangedSubview(commandStack)

        let footer = UIStackView()
        footer.axis = .horizontal

        let hint = UILabel()
        hint.text = "Нажми на кнопку — текст вставится в поле"
        hint.textColor = .lightGray
        hint.font = .systemFont(ofSize: 8, weight: .medium)

        let globe = UIButton(type: .system)
        globe.setTitle("🌐", for: .normal)
        globe.addTarget(
            self,
            action: #selector(switchKeyboard),
            for: .touchUpInside
        )

        footer.addArrangedSubview(hint)
        footer.addArrangedSubview(UIView())
        footer.addArrangedSubview(globe)
        main.addArrangedSubview(footer)

        let height = view.heightAnchor.constraint(
            equalToConstant: 265
        )
        height.priority = .defaultHigh
        height.isActive = true
    }

    private func refreshCommands() {
        for (category, button) in categoryButtons {
            button.backgroundColor =
                category == selectedCategory ? purple : panel

            button.layer.borderColor =
                (category == selectedCategory ? pink : purple).cgColor
        }

        commandStack.arrangedSubviews.forEach {
            commandStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let items = commands[selectedCategory] ?? []

        if items.isEmpty {
            let empty = UILabel()
            empty.text = "В этой категории пока нет команд"
            empty.textColor = .lightGray
            empty.font = .systemFont(
                ofSize: 11,
                weight: .medium
            )
            empty.textAlignment = .center
            empty.heightAnchor.constraint(
                equalToConstant: 55
            ).isActive = true

            commandStack.addArrangedSubview(empty)
            return
        }

        for start in stride(from: 0, to: items.count, by: 2) {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 7
            row.distribution = .fillEqually

            for index in start..<min(start + 2, items.count) {
                let command = items[index]

                let button = UIButton(type: .system)
                button.setTitle(command.title, for: .normal)
                button.setTitleColor(.white, for: .normal)
                button.titleLabel?.font = .systemFont(
                    ofSize: 11,
                    weight: .bold
                )
                button.titleLabel?.numberOfLines = 2
                button.backgroundColor = panel
                button.layer.cornerRadius = 11
                button.layer.borderWidth = 1
                button.layer.borderColor = pink.cgColor

                button.heightAnchor.constraint(
                    equalToConstant: 42
                ).isActive = true

                button.addAction(UIAction { [weak self] _ in
                    self?.textDocumentProxy.insertText(command.text)
                }, for: .touchUpInside)

                row.addArrangedSubview(button)
            }

            if items.count % 2 == 1 && start + 1 >= items.count {
                row.addArrangedSubview(UIView())
            }

            commandStack.addArrangedSubview(row)
        }
    }

    @objc private func switchKeyboard() {
        advanceToNextInputMode()
    }

    override func textWillChange(_ textInput: UITextInput?) {}

    override func textDidChange(_ textInput: UITextInput?) {}
}
