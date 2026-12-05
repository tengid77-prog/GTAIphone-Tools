
import UIKit

private struct KeyboardCommand: Codable {
    let title: String
    let text: String
    let category: String
}

final class KeyboardViewController: UIInputViewController {

    private let categories = [
        "Админ", "Обычный", "Fam War",
        "Авто репорт", "Быстрый ответ"
    ]

    private let appGroup = "group.com.gtaiphone.tools"
    private let storageKey = "savedCommands"

    private var commands: [String: [KeyboardCommand]] = [:]

    private let bg = UIColor(red: 0.055, green: 0.035, blue: 0.105, alpha: 1)
    private let panel = UIColor(red: 0.12, green: 0.075, blue: 0.19, alpha: 1)
    private let red = UIColor(red: 0.95, green: 0.055, blue: 0.16, alpha: 1)

    private var selected = "Админ"
    private var categoryButtons: [String: UIButton] = [:]
    private let commandStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        loadCommands()
        buildKeyboard()
        refreshCommands()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadCommands()
        refreshCommands()
    }

    private func loadCommands() {
        guard
            let defaults = UserDefaults(suiteName: appGroup),
            let data = defaults.data(forKey: storageKey),
            let saved = try? JSONDecoder().decode([KeyboardCommand].self, from: data)
        else {
            commands = [:]
            return
        }

        commands = Dictionary(grouping: saved, by: { $0.category })
    }

    private func buildKeyboard() {
        view.backgroundColor = bg

        let main = UIStackView()
        main.axis = .vertical
        main.spacing = 10
        main.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(main)

        NSLayoutConstraint.activate([
            main.topAnchor.constraint(equalTo: view.topAnchor, constant: 12),
            main.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            main.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            main.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8)
        ])

        let title = UILabel()
        title.text = "GTA  IPHONE TOOLS"
        title.textColor = .white
        title.font = .systemFont(ofSize: 17, weight: .black)
        title.textAlignment = .center
        main.addArrangedSubview(title)

        let subtitle = UILabel()
        subtitle.text = "YOUR GAME • YOUR TOOLS"
        subtitle.textColor = red
        subtitle.font = .systemFont(ofSize: 9, weight: .bold)
        subtitle.textAlignment = .center
        main.addArrangedSubview(subtitle)

        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.heightAnchor.constraint(equalToConstant: 38).isActive = true

        let categoryRow = UIStackView()
        categoryRow.axis = .horizontal
        categoryRow.spacing = 7
        categoryRow.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(categoryRow)

        NSLayoutConstraint.activate([
            categoryRow.topAnchor.constraint(equalTo: scroll.topAnchor),
            categoryRow.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            categoryRow.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            categoryRow.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            categoryRow.heightAnchor.constraint(equalTo: scroll.heightAnchor)
        ])

        for category in categories {
            let button = UIButton(type: .system)
            button.setTitle(category, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 11, weight: .bold)
            button.backgroundColor = panel
            button.layer.cornerRadius = 9
            button.contentEdgeInsets = UIEdgeInsets(
                top: 0, left: 10, bottom: 0, right: 10
            )

            button.addAction(UIAction { [weak self] _ in
                self?.selected = category
                self?.refreshCommands()
            }, for: .touchUpInside)

            categoryButtons[category] = button
            categoryRow.addArrangedSubview(button)
        }

        main.addArrangedSubview(scroll)

        commandStack.axis = .vertical
        commandStack.spacing = 8
        main.addArrangedSubview(commandStack)

        let footer = UIStackView()
        footer.axis = .horizontal

        let hint = UILabel()
        hint.text = "Нажми — команда появится в чате"
        hint.textColor = .lightGray
        hint.font = .systemFont(ofSize: 9)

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

        let height = view.heightAnchor.constraint(equalToConstant: 245)
        height.priority = .defaultHigh
        height.isActive = true
    }

    private func refreshCommands() {
        for (category, button) in categoryButtons {
            button.backgroundColor = category == selected ? red : panel
        }

        commandStack.arrangedSubviews.forEach {
            commandStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let items = commands[selected] ?? []

        for start in stride(from: 0, to: items.count, by: 2) {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.distribution = .fillEqually

            for index in start..<min(start + 2, items.count) {
                let command = items[index]
                let button = UIButton(type: .system)

                button.setTitle(command.title, for: .normal)
                button.setTitleColor(.white, for: .normal)
                button.titleLabel?.font = .systemFont(
                    ofSize: 12, weight: .bold
                )
                button.titleLabel?.numberOfLines = 2
                button.backgroundColor = panel
                button.layer.cornerRadius = 11
                button.layer.borderWidth = 1
                button.layer.borderColor = red.cgColor
                button.heightAnchor.constraint(
                    equalToConstant: 43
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
