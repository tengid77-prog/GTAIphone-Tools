import UIKit

class KeyboardViewController: UIInputViewController {

    private let categories = [
        "Админ",
        "Обычный",
        "Fam War",
        "Авто репорт",
        "Быстрый ответ"
    ]

    private var selectedCategory = "Админ"

    private let commands: [String: [String]] = [
        "Админ": ["/report", "/admins", "/mute", "/jail"],
        "Обычный": ["/me", "/do", "/try", "/todo"],
        "Fam War": ["/fam", "/f", "/fw"],
        "Авто репорт": [
            "Принято.",
            "Недостаточно доказательств.",
            "Нарушений не обнаружено."
        ],
        "Быстрый ответ": [
            "Приветствую!",
            "Ожидайте.",
            "Спасибо за обращение."
        ]
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboard()
    }

    private func setupKeyboard() {
        view.backgroundColor = UIColor(
            red: 25/255,
            green: 15/255,
            blue: 45/255,
            alpha: 1
        )

        let mainStack = UIStackView()
        mainStack.axis = .vertical
        mainStack.spacing = 8
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 10),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            mainStack.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -10)
        ])

        let title = UILabel()
        title.text = "GTAIPHONE TOOLS"
        title.textColor = .white
        title.textAlignment = .center
        title.font = .boldSystemFont(ofSize: 17)
        mainStack.addArrangedSubview(title)

        let categoryStack = UIStackView()
        categoryStack.spacing = 5
        categoryStack.distribution = .fillEqually

        for category in categories {
            let button = UIButton(type: .system)
            button.setTitle(category, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 10)
            button.backgroundColor = UIColor.darkGray
            button.layer.cornerRadius = 8

            button.addAction(UIAction { [weak self] _ in
                self?.selectedCategory = category
                self?.refreshCommands()
            }, for: .touchUpInside)

            categoryStack.addArrangedSubview(button)
        }

        mainStack.addArrangedSubview(categoryStack)

        let commandStack = UIStackView()
        commandStack.axis = .vertical
        commandStack.spacing = 6
        commandStack.tag = 100
        mainStack.addArrangedSubview(commandStack)

        refreshCommands()
    }

    private func refreshCommands() {
        guard let commandStack = view.viewWithTag(100) as? UIStackView else {
            return
        }

        commandStack.arrangedSubviews.forEach {
            commandStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        for command in commands[selectedCategory] ?? [] {
            let button = UIButton(type: .system)
            button.setTitle(command, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.backgroundColor = UIColor(
                red: 0.75,
                green: 0.05,
                blue: 0.15,
                alpha: 1
            )
            button.layer.cornerRadius = 9
            button.heightAnchor.constraint(equalToConstant: 38).isActive = true

            button.addAction(UIAction { [weak self] _ in
                self?.textDocumentProxy.insertText(command)
            }, for: .touchUpInside)

            commandStack.addArrangedSubview(button)
        }
    }

    override func textWillChange(_ textInput: UITextInput?) {}
    override func textDidChange(_ textInput: UITextInput?) {}
}
