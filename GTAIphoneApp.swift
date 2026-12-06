import SwiftUI

struct ToolCommand: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var text: String
    var category: String
    var adminLevel: Int? = 1
}

private enum Page {
    case home, keyboard, choose, tracker, settings, themes, check
}

private enum Theme: String, CaseIterable, Identifiable {
    case purple = "Purple", red = "Red", blue = "Blue", pink = "Pink"
    var id: String { rawValue }

    var a: Color {
        switch self {
        case .purple: return Color(red: 0.72, green: 0.08, blue: 1)
        case .red: return Color(red: 1, green: 0.06, blue: 0.25)
        case .blue: return Color(red: 0.1, green: 0.4, blue: 1)
        case .pink: return Color(red: 1, green: 0.1, blue: 0.68)
        }
    }

    var b: Color {
        switch self {
        case .purple: return Color(red: 1, green: 0.08, blue: 0.58)
        case .red: return Color(red: 0.65, green: 0.04, blue: 1)
        case .blue: return Color(red: 0.05, green: 0.82, blue: 1)
        case .pink: return Color(red: 0.6, green: 0.1, blue: 1)
        }
    }
}

private enum C {
    static let bg = Color(red: 0.025, green: 0.012, blue: 0.065)
    static let panel = Color(red: 0.09, green: 0.025, blue: 0.15)
    static let panel2 = Color(red: 0.14, green: 0.04, blue: 0.2)
    static let muted = Color(red: 0.72, green: 0.64, blue: 0.78)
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
    private let group = "group.com.gtaiphone.tools"
    private let categories = ["Админ", "Обычный", "Fam War", "Авто репорт", "Быстрый ответ"]

    @State private var page: Page = .home
    @State private var commands = Self.loadCommands()
    @State private var level = Self.loadLevel()
    @State private var theme = Self.loadTheme()

    @State private var title = ""
    @State private var text = ""
    @State private var category = "Админ"
    @State private var commandLevel = 1
    @State private var editing: UUID?

    @State private var notifications = true
    @State private var note = ""
    @State private var notes: [String] = []
    @State private var askClear = false

    @AppStorage("trackerAdminNickname")
    private var trackerAdminNickname = ""

    private var a: Color { theme.a }
    private var b: Color { theme.b }

    var body: some View {
        ZStack {
            Backdrop(a: a, b: b)

            VStack(spacing: 0) {
                if page != .home {
                    topBar
                }

                Group {
                    switch page {
                    case .home: home
                    case .keyboard: keyboard
                    case .choose: choose
                    case .tracker: tracker
                    case .settings: settings
                    case .themes: themes
                    case .check: check
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: commands) { save($0) }
        .onChange(of: level) {
            UserDefaults(suiteName: group)?.set($0, forKey: "adminLevel")
        }
        .onChange(of: theme) {
            UserDefaults(suiteName: group)?.set($0.rawValue, forKey: "selectedTheme")
        }
        .alert("Удалить все команды?", isPresented: $askClear) {
            Button("Отмена", role: .cancel) {}
            Button("Удалить", role: .destructive) {
                commands.removeAll()
            }
        } message: {
            Text("Сохранённые команды будут удалены.")
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                page = (page == .themes || page == .check) ? .settings : .home
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(.white)
                    .frame(width: 42, height: 42)
                    .background(C.panel2)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(a, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(pageName)
                    .font(.system(size: 19, weight: .black))
                    .foregroundColor(.white)

                Text("GTAIPHONE TOOLS • GRAND MOBILE")
                    .font(.system(size: 8, weight: .black))
                    .tracking(1)
                    .foregroundColor(C.muted)
            }

            Spacer()
            Logo(a: a, b: b, size: 42)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var pageName: String {
        switch page {
        case .home: return "Главная"
        case .keyboard: return "Клавиатура"
        case .choose: return "Выбрать"
        case .tracker: return "Чат-трекер"
        case .settings: return "Настройки"
        case .themes: return "Выбор темы"
        case .check: return "Проверка функций"
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            nav("Главная", "house.fill", .home)
            nav("Клавиатура", "keyboard.fill", .keyboard)
            nav("Выбрать", "cube.transparent.fill", .choose)
            nav("Чат-трекер", "chart.bar.fill", .tracker)
            nav("Настройки", "gearshape.fill", .settings)
        }
        .padding(.top, 9)
        .padding(.bottom, 7)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            LinearGradient(colors: [a, b], startPoint: .leading, endPoint: .trailing)
                .frame(height: 1)
        }
    }

    private func nav(_ name: String, _ icon: String, _ target: Page) -> some View {
        Button {
            page = target
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))

                Text(name)
                    .font(.system(size: 9, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundColor(page == target ? b : C.muted)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Главная

    private var home: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                HStack(spacing: 5) {
                    Text("GTA").foregroundColor(b)
                    Text("IPHONE").foregroundColor(.white)
                    Text("TOOLS")
                        .foregroundStyle(
                            LinearGradient(colors: [a, b], startPoint: .leading, endPoint: .trailing)
                        )
                }
                .font(.system(size: 25, weight: .black))
                .padding(.top, 8)

                HStack(spacing: 11) {
                    Logo(a: a, b: b, size: 65)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("GTAIphone Tools")
                            .font(.system(size: 16, weight: .black))
                            .foregroundColor(.white)

                        Text("Твой помощник в Grand Mobile")
                            .font(.system(size: 9))
                            .foregroundColor(C.muted)

                        Label("Локальный режим", systemImage: "circle.fill")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.green)
                    }

                    Spacer()

                    VStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)

                        Text("УРОВЕНЬ \(level)")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(.yellow)
                    }
                }
                .card(a, b)

                heading("ФУНКЦИИ")

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                    feature("Клавиатура", "Быстрые команды", "keyboard.fill", .keyboard)
                    feature("Выбрать", "Управление кнопками", "cube.transparent.fill", .choose)
                    feature("Чат-трекер", "Журнал заметок", "chart.bar.fill", .tracker)
                    feature("Настройки", "Параметры приложения", "gearshape.fill", .settings)
                }

                heading("БЫСТРЫЕ ДЕЙСТВИЯ")

                HStack(spacing: 8) {
                    quick("Активация", "keyboard.fill", "Инструкция", .keyboard)
                    quick("Выбор темы", "paintpalette.fill", "Сменить стиль", .themes)
                    quick("Проверка", "bolt.fill", "Статус функций", .check)
                }

                HStack(spacing: 10) {
                    Logo(a: a, b: b, size: 42)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("GRAND MOBILE")
                            .font(.system(size: 13, weight: .black))
                            .foregroundColor(.white)

                        Text("Больше возможностей в твоём iPhone")
                            .font(.system(size: 9))
                            .foregroundColor(C.muted)
                    }

                    Spacer()

                    Image(systemName: "car.side.fill")
                        .font(.system(size: 27))
                        .foregroundColor(b)
                }
                .card(a, b)
            }
            .padding(15)
        }
    }

    // MARK: - Клавиатура

    private var keyboard: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                VStack(spacing: 7) {
                    Image(systemName: "keyboard.fill")
                        .font(.system(size: 38))
                        .foregroundColor(b)

                    Text("КЛАВИАТУРА GRAND MOBILE")
                        .font(.system(size: 15, weight: .black))
                        .foregroundColor(.white)

                    Text("Предпросмотр быстрых команд")
                        .font(.system(size: 10))
                        .foregroundColor(C.muted)
                }
                .frame(maxWidth: .infinity)
                .card(a, b)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(b)

                    Text("Добавь GTAIphone Keyboard в Настройки iPhone → Основные → Клавиатура → Клавиатуры. Переключайся на неё кнопкой 🌐.")
                        .font(.system(size: 10))
                        .foregroundColor(.white)
                }
                .card(a, b)

                KeyboardMock(
                    commands: commands.filter { ($0.adminLevel ?? 1) <= level },
                    a: a,
                    b: b
                )
            }
            .padding(15)
        }
    }

    // MARK: - Команды

    private var choose: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 11) {
                heading(editing == nil ? "СОЗДАТЬ КОМАНДУ" : "РЕДАКТИРОВАТЬ КОМАНДУ")

                VStack(alignment: .leading, spacing: 9) {
                    field("Название кнопки", $title)
                    field("Текст команды или ответа", $text, multi: true)

                    caption("КАТЕГОРИЯ")

                    Picker("Категория", selection: $category) {
                        ForEach(categories, id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.white)
                    .padding(9)
                    .background(C.panel2)
                    .clipShape(RoundedRectangle(cornerRadius: 11))

                    caption("ДЛЯ КАКОГО УРОВНЯ АДМИНИСТРАЦИИ ПРЕДНАЗНАЧЕНА КОМАНДА")

                    HStack(spacing: 6) {
                        ForEach(1...5, id: \.self) { n in
                            Button {
                                commandLevel = n
                            } label: {
                                Text("\(n)")
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(commandLevel == n ? a : C.panel2)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(commandLevel == n ? b : a.opacity(0.4), lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button(action: saveCommand) {
                        Label(
                            editing == nil ? "Добавить команду" : "Сохранить изменения",
                            systemImage: "plus.circle.fill"
                        )
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(
                            LinearGradient(colors: [a, b], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                    }
                    .buttonStyle(.plain)

                    if editing != nil {
                        Button("Отменить редактирование", action: clearForm)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(C.muted)
                            .frame(maxWidth: .infinity)
                    }
                }
                .card(a, b)

                heading("МОИ КОМАНДЫ • \(commands.count)")

                if commands.isEmpty {
                    empty("Пока нет команд", "Добавь первую команду выше.", "square.grid.2x2")
                }

                ForEach(commands) { item in
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(item.title)
                                .font(.system(size: 13, weight: .black))
                                .foregroundColor(.white)

                            Spacer()

                            Text("УРОВЕНЬ \(item.adminLevel ?? 1)")
                                .font(.system(size: 8, weight: .black))
                                .foregroundColor(.white)
                                .padding(6)
                                .background(a.opacity(0.7))
                                .clipShape(Capsule())
                        }

                        Text(item.text)
                            .font(.system(size: 10))
                            .foregroundColor(C.muted)
                            .lineLimit(3)

                        Text(item.category.uppercased())
                            .font(.system(size: 8, weight: .black))
                            .foregroundColor(b)

                        HStack {
                            Button("Изменить") {
                                title = item.title
                                text = item.text
                                category = item.category
                                commandLevel = item.adminLevel ?? 1
                                editing = item.id
                            }
                            .foregroundColor(.white)

                            Spacer()

                            Button("Удалить", role: .destructive) {
                                commands.removeAll { $0.id == item.id }
                            }
                            .tint(.red)
                        }
                        .font(.system(size: 10, weight: .bold))
                    }
                    .card(a, b)
                }
            }
            .padding(15)
        }
    }

    // MARK: - Чат-трекер

    private var tracker: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                VStack(spacing: 7) {
                    Image(systemName: "chart.bar.xaxis")
                        .font(.system(size: 40))
                        .foregroundColor(b)

                    Text("ЧАТ-ТРЕКЕР")
                        .font(.system(size: 19, weight: .black))
                        .foregroundColor(.white)

                    Text("Учёт ответов на репорты")
                        .font(.system(size: 10))
                        .foregroundColor(C.muted)
                }
                .frame(maxWidth: .infinity)
                .card(a, b)

                // Ник администратора

                VStack(alignment: .leading, spacing: 8) {
                    caption("НИК АДМИНИСТРАТОРА")

                    TextField("Например: Admin_Name", text: $trackerAdminNickname)
                        .font(.system(size: 12))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(11)
                        .background(C.panel2)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(a.opacity(0.7), lineWidth: 1)
                        )

                    Text("Ник сохраняется автоматически на этом устройстве.")
                        .font(.system(size: 9))
                        .foregroundColor(C.muted)
                }
                .card(a, b)

                // Предпросмотр области чата

                VStack(alignment: .leading, spacing: 9) {
                    caption("ОБЛАСТЬ ИГРОВОГО ЧАТА")

                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.65))

                        VStack(alignment: .leading, spacing: 7) {
                            HStack {
                                Circle()
                                    .fill(.green)
                                    .frame(width: 6, height: 6)

                                Text("ПРЕДПРОСМОТР ОБЛАСТИ")
                                    .font(.system(size: 8, weight: .black))
                                    .foregroundColor(.green)

                                Spacer()

                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .foregroundColor(C.muted)
                            }

                            Text("Игровой чат будет отображаться здесь")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)

                            Text("Это макет области, а не настоящее окно поверх игры.")
                                .font(.system(size: 8))
                                .foregroundColor(C.muted)
                        }
                        .padding(12)
                    }
                    .frame(height: 125)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])
                            )
                            .foregroundColor(b)
                    )

                    Text("Автоматический захват и распознавание чата ещё не подключены.")
                        .font(.system(size: 9))
                        .foregroundColor(.yellow)
                }
                .card(a, b)

                // Счётчик

                VStack(alignment: .leading, spacing: 8) {
                    caption("СТАТИСТИКА ЗА СЕГОДНЯ")

                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Ответов на репорты")
                                .font(.system(size: 10))
                                .foregroundColor(C.muted)

                            Text("—")
                                .font(.system(size: 34, weight: .black))
                                .foregroundColor(.white)
                        }

                        Spacer()

                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 32))
                            .foregroundColor(b)
                    }

                    Text("Счётчик начнёт работать после реализации распознавания.")
                        .font(.system(size: 9))
                        .foregroundColor(C.muted)
                }
                .card(a, b)

                // Заметки

                VStack(alignment: .leading, spacing: 8) {
                    caption("ДОБАВИТЬ ЗАМЕТКУ")

                    TextField("Напиши событие или заметку…", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                        .font(.system(size: 11))
                        .padding(10)
                        .background(C.panel2)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Button {
                        let clean = note.trimmingCharacters(in: .whitespacesAndNewlines)

                        if !clean.isEmpty {
                            notes.insert(clean, at: 0)
                            note = ""
                        }
                    } label: {
                        Label("Сохранить заметку", systemImage: "plus.circle.fill")
                            .font(.system(size: 11, weight: .black))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(11)
                            .background(
                                LinearGradient(colors: [a, b], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
                .card(a, b)

                heading("ПОСЛЕДНИЕ ЗАМЕТКИ")

                if notes.isEmpty {
                    empty("Пока нет записей", "Твои заметки появятся здесь.", "text.alignleft")
                }

                ForEach(Array(notes.enumerated()), id: \.offset) { index, item in
                    HStack {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 7))
                            .foregroundColor(b)

                        Text(item)
                            .font(.system(size: 11))
                            .foregroundColor(.white)

                        Spacer()

                        Button {
                            notes.remove(at: index)
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(C.muted)
                        }
                    }
                    .card(a, b)
                }
            }
            .padding(15)
        }
    }

    // MARK: - Настройки

    private var settings: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 10) {
                    Logo(a: a, b: b, size: 57)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("GTAIphone Tools")
                            .font(.system(size: 16, weight: .black))
                            .foregroundColor(.white)

                        Text("Твой помощник в Grand Mobile")
                            .font(.system(size: 9))
                            .foregroundColor(C.muted)

                        Text("ВЕРСИЯ 2.0")
                            .font(.system(size: 8, weight: .black))
                            .foregroundColor(b)
                    }

                    Spacer()

                    Image(systemName: "gearshape.2.fill")
                        .font(.system(size: 25))
                        .foregroundColor(a)
                }
                .card(a, b)

                heading("ОСНОВНЫЕ НАСТРОЙКИ")

                HStack {
                    Label("Уведомления", systemImage: "bell.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()

                    Toggle("Уведомления", isOn: $notifications)
                        .labelsHidden()
                        .tint(b)
                }
                .card(a, b)

                Button {
                    page = .themes
                } label: {
                    settingRow("Тема оформления", "Выбрать стиль приложения", "paintpalette.fill", theme.rawValue)
                }
                .buttonStyle(.plain)

                heading("НАСТРОЙКИ АДМИНИСТРАЦИИ")

                VStack(alignment: .leading, spacing: 9) {
                    Text("Какой вы уровень администрации")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.white)

                    Text("Выберите свой текущий уровень от 1 до 5.")
                        .font(.system(size: 9))
                        .foregroundColor(C.muted)

                    HStack(spacing: 6) {
                        ForEach(1...5, id: \.self) { n in
                            Button {
                                level = n
                            } label: {
                                Text("\(n)")
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(level == n ? a : C.panel2)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(level == n ? b : a.opacity(0.4), lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .card(a, b)

                heading("КЛАВИАТУРА")

                Button {
                    page = .keyboard
                } label: {
                    settingRow("Активация клавиатуры", "Инструкция по добавлению в iOS", "keyboard.fill", "Открыть")
                }
                .buttonStyle(.plain)

                heading("ДОПОЛНИТЕЛЬНО")

                Button {
                    page = .check
                } label: {
                    settingRow("Проверка функций", "Состояние компонентов", "bolt.fill", "Проверить")
                }
                .buttonStyle(.plain)

                Button {
                    askClear = true
                } label: {
                    settingRow("Очистить команды", "Удалить сохранённые команды", "trash.fill", "Очистить", danger: true)
                }
                .buttonStyle(.plain)

                settingRow("О приложении", "GTAIphone Tools • Grand Mobile", "info.circle.fill", "v2.0")
            }
            .padding(15)
        }
    }

    // MARK: - Темы

    private var themes: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                VStack(spacing: 6) {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 39))
                        .foregroundColor(b)

                    Text("ВЫБОР ТЕМЫ")
                        .font(.system(size: 19, weight: .black))
                        .foregroundColor(.white)

                    Text("Персонализируй приложение")
                        .font(.system(size: 10))
                        .foregroundColor(C.muted)
                }
                .frame(maxWidth: .infinity)
                .card(a, b)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(Theme.allCases) { item in
                        Button {
                            theme = item
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(
                                            LinearGradient(
                                                colors: [item.a, item.b, C.bg],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(height: 86)

                                    Logo(a: item.a, b: item.b, size: 44)

                                    if theme == item {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.white)
                                            .offset(x: 55, y: -28)
                                    }
                                }

                                Text(item.rawValue)
                                    .font(.system(size: 13, weight: .black))
                                    .foregroundColor(.white)

                                Text(
                                    item == .purple ? "Стандартная" :
                                    item == .red ? "Неоновая" :
                                    item == .blue ? "Классическая" : "Розовая"
                                )
                                .font(.system(size: 9))
                                .foregroundColor(C.muted)
                            }
                            .padding(9)
                            .background(C.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(theme == item ? item.b : item.a.opacity(0.4), lineWidth: theme == item ? 2 : 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                Button {
                    page = .settings
                } label: {
                    Text("Применить тему")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(
                            LinearGradient(colors: [a, b], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                }
            }
            .padding(15)
        }
    }

    // MARK: - Проверка функций

    private var check: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 10) {
                VStack(spacing: 7) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 40))
                        .foregroundColor(b)

                    Text("ПРОВЕРКА ФУНКЦИЙ")
                        .font(.system(size: 18, weight: .black))
                        .foregroundColor(.white)

                    Text("Состояние компонентов приложения")
                        .font(.system(size: 10))
                        .foregroundColor(C.muted)
                }
                .frame(maxWidth: .infinity)
                .card(a, b)

                diagnostic("Основное приложение", "Интерфейс загружен", "app.fill", true)
                diagnostic("Команды", "\(commands.count) команд в списке", "square.grid.2x2.fill", true)
                diagnostic("Уровень администрации", "Выбран уровень \(level)", "person.badge.key.fill", true)
                diagnostic("Тема оформления", "Активная тема: \(theme.rawValue)", "paintpalette.fill", true)
                diagnostic("Клавиатура iOS", "Проверь добавление в настройках iPhone", "keyboard.fill", false)
                diagnostic("Авточтение игрового чата", "Пока не реализовано", "text.bubble.fill", false)

                Text("Экран проверяет внутренние настройки, но не может подтвердить системную активацию клавиатуры.")
                    .font(.system(size: 9))
                    .foregroundColor(C.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(15)
        }
    }

    // MARK: - Вспомогательные элементы

    private func heading(_ value: String) -> some View {
        HStack(spacing: 7) {
            Capsule()
                .fill(LinearGradient(colors: [a, b], startPoint: .top, endPoint: .bottom))
                .frame(width: 4, height: 18)

            Text(value)
                .font(.system(size: 12, weight: .black))
                .tracking(0.4)
                .foregroundColor(.white)

            Spacer()
        }
    }

    private func feature(_ name: String, _ detail: String, _ icon: String, _ target: Page) -> some View {
        Button {
            page = target
        } label: {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(b)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 3) {
                    Text(name)
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(.white)

                    Text(detail)
                        .font(.system(size: 8))
                        .foregroundColor(C.muted)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundColor(b)
            }
            .card(a, b)
        }
        .buttonStyle(.plain)
    }

    private func quick(_ name: String, _ icon: String, _ detail: String, _ target: Page) -> some View {
        Button {
            page = target
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(b)

                Text(name)
                    .font(.system(size: 9, weight: .black))
                    .foregroundColor(.white)

                Text(detail)
                    .font(.system(size: 7))
                    .foregroundColor(C.muted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(C.panel)
            .clipShape(RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(a, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func settingRow(
        _ name: String,
        _ detail: String,
        _ icon: String,
        _ value: String,
        danger: Bool = false
    ) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(danger ? .red : b)
                .frame(width: 25)

            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)

                Text(detail)
                    .font(.system(size: 8))
                    .foregroundColor(C.muted)
            }

            Spacer(minLength: 3)

            Text(value)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(danger ? .red : b)

            Image(systemName: "chevron.right")
                .font(.system(size: 8, weight: .black))
                .foregroundColor(C.muted)
        }
        .card(a, b)
    }

    private func diagnostic(_ name: String, _ detail: String, _ icon: String, _ ok: Bool) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(b)
                .frame(width: 25)

            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)

                Text(detail)
                    .font(.system(size: 8))
                    .foregroundColor(C.muted)
            }

            Spacer()

            Image(systemName: ok ? "checkmark.circle.fill" : "info.circle.fill")
                .foregroundColor(ok ? .green : .yellow)
        }
        .card(a, b)
    }

    private func field(_ placeholder: String, _ value: Binding<String>, multi: Bool = false) -> some View {
        Group {
            if multi {
                TextField(placeholder, text: value, axis: .vertical)
                    .lineLimit(3...5)
            } else {
                TextField(placeholder, text: value)
            }
        }
        .font(.system(size: 11))
        .padding(11)
        .background(C.panel2)
        .clipShape(RoundedRectangle(cornerRadius: 11))
        .overlay(
            RoundedRectangle(cornerRadius: 11)
                .stroke(a.opacity(0.7), lineWidth: 1)
        )
    }

    private func caption(_ value: String) -> some View {
        Text(value)
            .font(.system(size: 8, weight: .black))
            .tracking(0.4)
            .foregroundColor(b)
    }

    private func empty(_ title: String, _ detail: String, _ icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 26))
                .foregroundColor(b)

            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)

            Text(detail)
                .font(.system(size: 9))
                .foregroundColor(C.muted)
        }
        .frame(maxWidth: .infinity)
        .card(a, b)
    }

    // MARK: - Сохранение команд

    private func saveCommand() {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let body = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !t.isEmpty, !body.isEmpty else { return }

        if let id = editing, let i = commands.firstIndex(where: { $0.id == id }) {
            commands[i].title = t
            commands[i].text = body
            commands[i].category = category
            commands[i].adminLevel = commandLevel
        } else {
            commands.append(
                ToolCommand(
                    title: t,
                    text: body,
                    category: category,
                    adminLevel: commandLevel
                )
            )
        }

        clearForm()
    }

    private func clearForm() {
        title = ""
        text = ""
        category = "Админ"
        commandLevel = 1
        editing = nil
    }

    private func save(_ items: [ToolCommand]) {
        guard
            let defaults = UserDefaults(suiteName: group),
            let data = try? JSONEncoder().encode(items)
        else { return }

        defaults.set(data, forKey: "savedCommands")
    }

    static func loadCommands() -> [ToolCommand] {
        let defaults = UserDefaults(suiteName: "group.com.gtaiphone.tools")

        if let data = defaults?.data(forKey: "savedCommands"),
           let value = try? JSONDecoder().decode([ToolCommand].self, from: data) {
            return value
        }

        return [
            ToolCommand(title: "Report", text: "/report", category: "Админ", adminLevel: 1),
            ToolCommand(title: "Admins", text: "/admins", category: "Админ", adminLevel: 1),
            ToolCommand(title: "Приветствие", text: "Приветствую! Чем могу помочь?", category: "Быстрый ответ", adminLevel: 1)
        ]
    }

    static func loadLevel() -> Int {
        let n = UserDefaults(suiteName: "group.com.gtaiphone.tools")?
            .integer(forKey: "adminLevel") ?? 0

        return (1...5).contains(n) ? n : 1
    }

    private static func loadTheme() -> Theme {
        let s = UserDefaults(suiteName: "group.com.gtaiphone.tools")?
            .string(forKey: "selectedTheme") ?? "Purple"

        return Theme(rawValue: s) ?? .purple
    }
}

// MARK: - Предпросмотр клавиатуры

private struct KeyboardMock: View {
    let commands: [ToolCommand]
    let a: Color
    let b: Color

    @State private var category = "Админ"

    private let categories = ["Админ", "Обычный", "Fam War", "Авто репорт", "Быстрый ответ"]

    private var filtered: [ToolCommand] {
        commands.filter { $0.category == category }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("GTAIPHONE TOOLS")
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(.white)

                Spacer()

                Image(systemName: "globe")
                    .foregroundColor(b)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(categories, id: \.self) { item in
                        Button {
                            category = item
                        } label: {
                            Text(item)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 7)
                                .background(category == item ? a : C.panel2)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if filtered.isEmpty {
                Text("В этой категории пока нет команд")
                    .font(.system(size: 10))
                    .foregroundColor(C.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 22)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 7) {
                    ForEach(filtered) { item in
                        VStack(spacing: 3) {
                            Text(item.title)
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(.white)

                            Text("Уровень \(item.adminLevel ?? 1)")
                                .font(.system(size: 7, weight: .bold))
                                .foregroundColor(b)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(C.panel2)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(a, lineWidth: 1))
                    }
                }
            }

            Text("В установленной клавиатуре кнопка вставляет текст в активное поле ввода.")
                .font(.system(size: 8))
                .foregroundColor(C.muted)
        }
        .card(a, b)
    }
}

// MARK: - Логотип

private struct Logo: View {
    let a: Color
    let b: Color
    var size: CGFloat = 54

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(C.panel2)

            RoundedRectangle(cornerRadius: size * 0.22)
                .stroke(
                    LinearGradient(colors: [a, b], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1.8
                )

            Text("G")
                .font(.system(size: size * 0.65, weight: .black, design: .rounded))
                .italic()
                .foregroundStyle(
                    LinearGradient(colors: [.white, a, b], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .shadow(color: a, radius: 8)
        }
        .frame(width: size, height: size)
        .shadow(color: a.opacity(0.3), radius: 8)
    }
}

// MARK: - Фон

private struct Backdrop: View {
    let a: Color
    let b: Color

    var body: some View {
        GeometryReader { geo in
            ZStack {
                C.bg

                RadialGradient(
                    colors: [a.opacity(0.27), .clear],
                    center: .topLeading,
                    startRadius: 3,
                    endRadius: geo.size.width
                )

                RadialGradient(
                    colors: [b.opacity(0.2), .clear],
                    center: .topTrailing,
                    startRadius: 3,
                    endRadius: geo.size.width
                )

                VStack {
                    Spacer()

                    HStack(alignment: .bottom, spacing: 4) {
                        ForEach(0..<24, id: \.self) { i in
                            Rectangle()
                                .fill(Color.black.opacity(0.48))
                                .frame(height: CGFloat((i * 37 + 43) % 115 + 25))
                                .overlay(alignment: .top) {
                                    Rectangle()
                                        .fill(a.opacity(i % 4 == 0 ? 0.3 : 0.1))
                                        .frame(height: 1)
                                }
                        }
                    }
                    .frame(height: 140)
                    .opacity(0.55)
                }

                LinearGradient(
                    colors: [.clear, C.bg.opacity(0.7)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }
            .ignoresSafeArea()
        }
    }
}

// MARK: - Карточки

private struct Card: ViewModifier {
    let a: Color
    let b: Color

    func body(content: Content) -> some View {
        content
            .padding(12)
            .background(
                LinearGradient(
                    colors: [C.panel2.opacity(0.97), C.panel.opacity(0.97)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 17))
            .overlay(
                RoundedRectangle(cornerRadius: 17)
                    .stroke(
                        LinearGradient(colors: [a, b, a.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1
                    )
            )
            .shadow(color: a.opacity(0.15), radius: 9, x: 0, y: 3)
    }
}

private extension View {
    func card(_ a: Color, _ b: Color) -> some View {
        modifier(Card(a: a, b: b))
    }
}
