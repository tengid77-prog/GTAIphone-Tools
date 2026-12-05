import UIKit

final class KeyboardView: UIView {
    let backgroundColorCustom = UIColor(red: 0.025, green: 0.012, blue: 0.065, alpha: 1)
    let accentColor = UIColor(red: 0.72, green: 0.08, blue: 1, alpha: 1)
    let glowColor = UIColor(red: 1, green: 0.08, blue: 0.58, alpha: 1)

    func createButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 14)
        button.backgroundColor = UIColor(red: 0.12, green: 0.035, blue: 0.18, alpha: 1)
        button.layer.cornerRadius = 11
        button.layer.borderWidth = 1
        button.layer.borderColor = glowColor.cgColor
        return button
    }
}
