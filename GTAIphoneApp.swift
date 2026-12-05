import SwiftUI

@main
struct GTAIphoneApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0

    private let purple = Color(red: 0.10, green: 0.05, blue: 0.18)
    private let red = Color(red: 0.90, green: 0.05, blue: 0.16)

    var body: some View {
        ZStack {
            purple.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Group {
                    switch selectedTab {
                    case 0:
                        keyboardPage
                    case 1:
                        choosePage
                    default:
                        trackerPage
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                bottomMenu
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 7) {
            Text("GTA")
                .font(.system(size: 15, weight: .black))
                .foregroundColor(red)

            Text("IPHONE TOOLS")
                .font(.system(size: 27, weight: .black))
                .foregroundColor(.white)

            Text("YOUR GAME • YOUR TOOLS")
                .font(.system(size: 10, weight: .medium))
                .tracking(2)
                .foregroundColor(.gray)
        }
        .padding(.top, 25)
        .padding(.bottom, 25)
    }

    private var keyboardPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("КЛАВИАТУРА")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text("Твои команды всегда под рукой")
                    .foregroundColor(.gray)

                previewCard("АДМИН", ["/report", "/admins", "/mute", "/jail"])
                previewCard("ОБЫЧНЫЙ", ["/me", "/do", "/try", "/todo"])
                previewCard("FAM WAR", ["/fam", "/f", "/fw"])
                previewCard("АВТО РЕПОРТ", ["Принято.", "Ожидайте.", "Нарушений нет."])
                previewCard("БЫСТРЫЙ ОТВЕТ", ["Приветствую!", "Спасибо за обращение."])
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 20)
        }
    }

    private func previewCard(_ title: String, _ commands: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(red)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                ForEach(commands, id: \.self) { command in
                    Text(command)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(9)
                }
            }
        }
        .padding(15)
        .background(Color.white.opacity(0.045))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .cornerRadius(14)
    }

    private var choosePage: some View {
        VStack(spacing: 18) {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 45))
                .foregroundColor(red)

            Text("НАСТРОЙКА КНОПОК")
                .font(.title2.bold())
                .foregroundColor(.white)

            Text("Здесь ты сможешь создавать собственные команды, менять названия и управлять категориями.")
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding(.horizontal, 25)

            Text("СКОРО")
                .font(.caption.bold())
                .foregroundColor(red)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(red.opacity(0.12))
                .cornerRadius(9)
        }
    }

    private var trackerPage: some View {
        VStack(spacing: 18) {
            Image(systemName: "scope")
                .font(.system(size: 45))
                .foregroundColor(red)

            Text("ЧАТ-ТРЕКЕР")
                .font(.title2.bold())
                .foregroundColor(.white)

            Text("Раздел для настройки отслеживания игрового чата. Возможности будут зависеть от ограничений iOS.")
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding(.horizontal, 25)

            Text("СКОРО")
                .font(.caption.bold())
                .foregroundColor(red)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(red.opacity(0.12))
                .cornerRadius(9)
        }
    }

    private var bottomMenu: some View {
        HStack(spacing: 0) {
            menuButton("Клавиатура", icon: "keyboard", index: 0)
            menuButton("Выбрать", icon: "square.grid.2x2", index: 1)
            menuButton("Чат-трекер", icon: "scope", index: 2)
        }
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.black.opacity(0.25))
    }

    private func menuButton(_ title: String, icon: String, index: Int) -> some View {
        Button {
            selectedTab = index
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))

                Text(title)
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundColor(selectedTab == index ? red : .gray)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 5)
        }
        .buttonStyle(.plain)
    }
}
