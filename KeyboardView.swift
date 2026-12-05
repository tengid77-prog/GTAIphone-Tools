import UIKit

final class KeyboardView: UIView {

    let backgroundColorCustom = UIColor(
        red: 25 / 255,
        green: 15 / 255,
        blue: 45 / 255,
        alpha: 1
    )

    let accentColor = UIColor(
        red: 0.85,
        green: 0.05,
        blue: 0.16,
        alpha: 1
    )

    func createButton(title: String) -> UIButton {
        let button = UIButton(type: .system)

        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 14)
        button.backgroundColor = accentColor
        button.layer.cornerRadius = 9

        return button
    }
}
