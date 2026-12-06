import UIKit

final class KeyboardView: UIView {

    let backgroundColorCustom = UIColor(
        red: 0.025,
        green: 0.012,
        blue: 0.065,
        alpha: 1
    )

    let accentColor = UIColor(
        red: 0.72,
        green: 0.08,
        blue: 1,
        alpha: 1
    )

    let glowColor = UIColor(
        red: 1,
        green: 0.08,
        blue: 0.58,
        alpha: 1
    )

    let keyColor = UIColor(
        red: 0.16,
        green: 0.07,
        blue: 0.22,
        alpha: 1
    )

    func createButton(
        title: String,
        special: Bool = false
    ) -> UIButton {

        let button = UIButton(type: .system)

        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)

        button.titleLabel?.font = .systemFont(
            ofSize: special ? 12 : 17,
            weight: special ? .semibold : .medium
        )

        button.backgroundColor = special
            ? accentColor
            : keyColor

        button.layer.cornerRadius = 8
        button.layer.borderWidth = 0.8
        button.layer.borderColor = glowColor
            .withAlphaComponent(0.65)
            .cgColor

        button.layer.shadowColor = glowColor.cgColor
        button.layer.shadowOpacity = 0.12
        button.layer.shadowRadius = 3
        button.layer.shadowOffset = CGSize(
            width: 0,
            height: 1
        )

        button.clipsToBounds = false

        button.configuration = nil
        button.contentEdgeInsets = UIEdgeInsets(
            top: 4,
            left: 6,
            bottom: 4,
            right: 6
        )

        return button
    }
}
