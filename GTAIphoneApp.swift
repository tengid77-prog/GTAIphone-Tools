
import SwiftUI

struct ToolCommand: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var text: String
    var category: String
}

@main
struct GTAIphoneApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    private let storageKey = "savedCommands"
    private let appGroup = "group.com.gtaiphone.tools"

    @State private var selectedTab = 0
    @State private var commands: [ToolCommand] = ContentView.loadCommands()

    private let categories = [
        "Админ", "Обычный", "Fam War",
        "Авто репорт", "Быстрый ответ"
    ]

    private let purple = Color(red: 0.055, green: 0.035, blue: 0.105)
    private let red = Color(red: 0.95, green: 0.055, blue: 0.16)

    @State private var title = ""
    @State private var commandText = ""
    @State private var category = "Админ"
    @State private var editingID: UUID?

    var body: some View {
        ZStack {
            purple.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Group {
                    if selectedTab == 0 {
                        keyboardPage
                    } else if selectedTab == 1 {
                        choosePage
                    } else {
                        trackerPage
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                bottomMenu
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: commands) { newCommands in
            saveCommands(newCommands)
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("GTA")
                .font(.system(size: 15, weight: .black))
                .foregroundColor(red)

            Text("IPHONE TOOLS")
                .font(.system(size: 27, weight: .black))
                .foregroundColor(.white)

            Text("YOUR GAME • YOUR TOOLS")
                .font(.system(size: 10, weight: .bold))
                .tracking(2)
                .foregroundColor(.gray)
        }
        .padding(.top, 20)
        .padding(.bottom, 18)
    }

    private var keyboardPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                Text("КЛАВИАТУРА")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text("Предпросмотр твоих команд")
                    .foregroundColor(.gray)

                ForEach(categories, id: \.self) { item in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(item.uppercased())
                            .font(.headline)
                            .foregroundColor(red)

                        let filtered = commands.filter {
                            $0.category == item
                        }

                        if filtered.isEmpty {
                            Text("Пока нет команд")
                                .font(.caption)
                                .foregroundColor(.gray)
                        } else {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ],
                                spacing: 8
                            ) {
                                ForEach(filtered) { command in
                                    Text(command.title)
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(12)
                                        .background(Color.white.opacity(0.08))
                                        .cornerRadius(9)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(Color.white.opacity(0.045))
                    .cornerRadius(13)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 15)
        }
    }

    private var choosePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                Text("НАСТРОЙКА КНОПОК")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                TextField("Название кнопки", text: $title)
                    .padding(13)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(10)

                TextField("Текст команды", text: $commandText)
                    .padding(13)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(10)

                Text("КАТЕГОРИЯ")
                    .font(.caption.bold())
                    .foregroundColor(red)

                Picker("Категория", selection: $category) {
                    ForEach(categories, id: \.self) {
                        Text($0).tag($0)
                    }
                }
                .pickerStyle(.menu)
                .tint(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Color.white.opacity(0.08))
                .cornerRadius(10)

                Button {
                    saveCommand()
                } label: {
                    Text(editingID == nil ? "ДОБАВИТЬ КНОПКУ" : "СОХРАНИТЬ ИЗМЕНЕНИЯ")
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .background(red)
                        .cornerRadius(11)
                }

                if editingID != nil {
                    Button("ОТМЕНИТЬ РЕДАКТИРОВАНИЕ") {
                        clearForm()
                    }
                    .foregroundColor(.gray)
                }

                Divider().overlay(Color.gray)

                Text("МОИ КОМАНДЫ")
                    .font(.headline)
                    .foregroundColor(.white)

                ForEach(commands) { command in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(command.title)
                            .font(.headline)
                            .foregroundColor(.white)

                        Text(command.text)
                            .font(.caption)
                            .foregroundColor(.gray)

                        Text(command.category)
                            .font(.caption2.bold())
                            .foregroundColor(red)

                        HStack {
                            Button("Изменить") {
                                title = command.title
                                commandText = command.text
                                category = command.category
                                editingID = command.id
                            }
                            .foregroundColor(.white)

                            Spacer()

                            Button("Удалить") {
                                commands.removeAll { $0.id == command.id }
                                if editingID == command.id {
                                    clearForm()
                                }
                            }
                            .foregroundColor(red)
                        }
                    }
                    .padding(13)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(10)
                }
            }
            .padding(16)
        }
    }

    private var trackerPage: some View {
        VStack(spacing: 16) {
            Image(systemName: "scope")
                .font(.system(size: 45))
                .foregroundColor(red)

            Text("ЧАТ-ТРЕКЕР")
                .font(.title2.bold())
                .foregroundColor(.white)

            Text("Настройка отслеживания игрового чата будет добавлена отдельно. iOS ограничивает доступ клавиатур к содержимому других приложений.")
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding(.horizontal, 24)
        }
    }

    private var bottomMenu: some View {
        HStack {
            menuButton("Клавиатура", icon: "keyboard", index: 0)
            menuButton("Выбрать", icon: "square.grid.2x2", index: 1)
            menuButton("Чат-трекер", icon: "scope", index: 2)
        }
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.black.opacity(0.25))
    }

    private func menuButton(
        _ name: String,
        icon: String,
        index: Int
    ) -> some View {
        Button {
            selectedTab = index
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))

                Text(name)
                    .font(.system(size: 10, weight: .bold))
            }
            .foregroundColor(selectedTab == index ? red : .gray)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private func saveCommand() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanText = commandText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanTitle.isEmpty, !cleanText.isEmpty else {
            return
        }

        if let id = editingID,
           let index = commands.firstIndex(where: { $0.id == id }) {
            commands[index].title = cleanTitle
            commands[index].text = cleanText
            commands[index].category = category
        } else {
            commands.append(
                ToolCommand(
                    title: cleanTitle,
                    text: cleanText,
                    category: category
                )
            )
        }

        clearForm()
    }

    private func saveCommands(_ items: [ToolCommand]) {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            return
        }

        if let data = try? JSONEncoder().encode(items) {
            defaults.set(data, forKey: storageKey)
        }
    }

    static func loadCommands() -> [ToolCommand] {
        let defaults = UserDefaults(suiteName: "group.com.gtaiphone.tools")

        if let data = defaults?.data(forKey: "savedCommands"),
           let saved = try? JSONDecoder().decode([ToolCommand].self, from: data) {
            return saved
        }

        return [
            ToolCommand(title: "Report", text: "/report", category: "Админ"),
            ToolCommand(title: "Admins", text: "/admins", category: "Админ"),
            ToolCommand(title: "Приветствие", text: "Приветствую!", category: "Быстрый ответ")
        ]
    }

    private func clearForm() {
        title = ""
        commandText = ""
        category = "Админ"
        editingID = nil
    }
}
