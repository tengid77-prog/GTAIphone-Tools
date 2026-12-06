import SwiftUI

// MARK: - Данные

struct ToolCommand: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var text: String
    var category: String
    var adminLevel: Int? = 1
}

private enum AppPage: String, CaseIterable {
    case home = "Главная"
    case keyboard = "Клавиатура"
    case commands = "Команды"
    case tracker = "Чат-трекер"
    case settings = "Настройки"
}

private enum AppTheme: String, CaseIterable, Identifiable {
    case purple = "Фиолетовая"
    case red = "Красная"
    case blue = "Синяя"
    case pink = "Розовая"

    var id: String { rawValue }

    var first: Color {
        switch self {
        case .purple: return Color(red: 0.65, green: 0.08, blue: 1)
        case .red: return Color(red: 1, green: 0.04, blue: 0.22)
        case .blue: return Color(red: 0.05, green: 0.35, blue: 1)
        case .pink: return Color(red: 1, green: 0.05, blue: 0.65)
        }
    }

    var second: Color {
        switch self {
        case .purple: return Color(red: 1, green: 0.05, blue: 0.55)
        case .red: return Color(red: 0.65, green: 0.05, blue: 1)
        case .blue: return Color(red: 0.05, green: 0.8, blue: 1)
        case .pink: return Color(red: 0.55, green: 0.1, blue: 1)
        }
    }
}

private enum AppColors {
    static let background = Color(red: 0.025, green: 0.01, blue: 0.06)
    static let panel = Color(red: 0.09, green: 0.025, blue: 0.15)
    static let panel2 = Color(red: 0.15, green: 0.04, blue: 0.21)
    static let muted = Color(red: 0.72, green: 0.65, blue: 0.78)
}

// MARK: - Запуск

@main
struct GTAIphoneApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Основное приложение

struct ContentView: View {
    private let appGroup = "group.com.gtaiphone.tools"

    @Environment(\.scenePhase) private var scenePhase

    @State private var keyboardHasLaunched =
        UserDefaults(suiteName: "group.com.gtaiphone.tools")?
            .bool(forKey: "keyboardHasLaunched") ?? false

    @State private var showKeyboardNotDetectedAlert = false

    private let categories = [
        "Админ", "Обычный", "Fam War",
        "Авто репорт", "Быстрый ответ"
    ]

    @State private var page: AppPage = .home
    @State private var commands = Self.loadCommands()
    @State private var adminLevel = Self.loadLevel()

    @AppStorage("trackerAdminNickname")
    private var trackerNickname = ""

    @AppStorage("trackerManualCount")
    private var trackerCount = 0

    @AppStorage("trackerEnabled")
    private var trackerEnabled = false

    @AppStorage("selectedAppTheme")
    private var selectedTheme = AppTheme.purple.rawValue

    @State private var commandTitle = ""
    @State private var commandText = ""
    @State private var commandCategory = "Админ"
    @State private var commandLevel = 1
    @State private var editingID: UUID?

    @State private var frameOffset = CGSize.zero
    @State private var frameSize = CGSize(width: 220, height: 110)
    @State private var note = ""
    @State private var notes: [String] = []

    private var theme: AppTheme {
        AppTheme(rawValue: selectedTheme) ?? .purple
    }

    private var a: Color { theme.first }
    private var b: Color { theme.second }

    var body: some View {
        ZStack {
            background

            if keyboardHasLaunched {
                VStack(spacing: 0) {
                    if page != .home {
                        header
                    }

                    Group {
                        switch page {
                        case .home:
                            homeScreen
                        case .keyboard:
                            keyboardScreen
                        case .commands:
                            commandsScreen
                        case .tracker:
                            trackerScreen
                        case .settings:
                            settingsScreen
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    bottomBar
                }
            } else {
                keyboardSetupScreen
            }
        }
        .preferredColorScheme(.dark)
        .alert(
            "Клавиатура пока не обнаружена",
            isPresented: $showKeyboardNotDetectedAlert
        ) {
            Button("Понятно", role: .cancel) { }
        } message: {
            Text("""
            Убедись, что GTAIphone Keyboard добавлена в настройки.

            Открой «Заметки», нажми на поле ввода и переключись на GTAIphone Keyboard кнопкой 🌐.

            Затем вернись в приложение и нажми «Проверить» ещё раз.
            """)
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                checkKeyboardActivation()
            }
        }
        .onChange(of: commands) { newValue in
            saveCommands(newValue)
        }
        .onChange(of: adminLevel) { newValue in
            UserDefaults(suiteName: appGroup)?
                .set(newValue, forKey: "adminLevel")
        }
        .onChange(of: selectedTheme) { newValue in
            UserDefaults(suiteName: appGroup)?
                .set(newValue, forKey: "selectedTheme")
        }
    }

    // MARK: - Активация клавиатуры

    private var keyboardSetupScreen: some View {
        VStack(spacing: 18) {
            Spacer()

            logo(size: 85)

            Text("GTAIPHONE TOOLS")
                .font(.system(size: 23, weight: .black))
                .foregroundColor(.white)

            Text("АКТИВАЦИЯ КЛАВИАТУРЫ")
                .font(.system(size: 14, weight: .black))
                .foregroundColor(b)

            Text("""
            Чтобы пользоваться приложением, сначала включи GTAIphone Keyboard.

            1. Открой Настройки iPhone.
            2. Выбери Основные.
            3. Открой Клавиатура.
            4. Нажми Клавиатуры.
            5. Выбери Новые клавиатуры.
            6. Добавь GTAIphone Keyboard.
            7. Открой любое поле ввода и запусти нашу клавиатуру.
            """)
            .font(.system(size: 12))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .card(a, b)

            Button {
                checkKeyboardActivation()
            } label: {
                Text("Я включил клавиатуру — проверить")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(15)
                    .background(a)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Text("После запуска клавиатуры вернись сюда.")
                .font(.system(size: 10))
                .foregroundColor(AppColors.muted)

            Spacer()
        }
        .padding(18)
    }

    private func checkKeyboardActivation() {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            keyboardHasLaunched = false
            showKeyboardNotDetectedAlert = true
            return
        }

        defaults.synchronize()

        if defaults.bool(forKey: "keyboardHasLaunched") {
            keyboardHasLaunched = true
            page = .home
            showKeyboardNotDetectedAlert = false
        } else {
            keyboardHasLaunched = false
            showKeyboardNotDetectedAlert = true
        }
    }

    // MARK: - Фон

    private var background: some View {
        ZStack {
            AppColors.background

            RadialGradient(
                colors: [a.opacity(0.3), .clear],
                center: .topLeading,
                startRadius: 5,
                endRadius: 400
            )

            RadialGradient(
                colors: [b.opacity(0.2), .clear],
                center: .topTrailing,
                startRadius: 5,
                endRadius: 350
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Верхняя панель

    private var header: some View {
        HStack(spacing: 10) {
            Button {
                page = .home
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(.white)
                    .frame(width: 42, height: 42)
                    .background(AppColors.panel2)
                    .clipShape(RoundedRectangle(cornerRadius: 13))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(page.rawValue)
                    .font(.system(size: 19, weight: .black))
                    .foregroundColor(.white)

                Text("GTAIPHONE TOOLS • GRAND MOBILE")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1)
                    .foregroundColor(AppColors.muted)
            }

            Spacer()

            logo(size: 42)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 9)
    }

    // MARK: - Нижняя панель

    private var bottomBar: some View {
        HStack(spacing: 0) {
            tab("Главная", "house.fill", .home)
            tab("Клавиатура", "keyboard.fill", .keyboard)
            tab("Команды", "square.grid.2x2.fill", .commands)
            tab("Трекер", "chart.bar.fill", .tracker)
            tab("Настройки", "gearshape.fill", .settings)
        }
        .padding(.top, 9)
        .padding(.bottom, 7)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            LinearGradient(
                colors: [a, b],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 1)
        }
    }

    private func tab(
        _ title: String,
        _ icon: String,
        _ target: AppPage
    ) -> some View {
        Button {
            page = target
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .bold))

                Text(title)
                    .font(.system(size: 8, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundColor(page == target ? b : AppColors.muted)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Главная

    private var homeScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 15) {
                HStack(spacing: 5) {
                    Text("GTA").foregroundColor(b)
                    Text("IPHONE").foregroundColor(.white)
                    Text("TOOLS").foregroundColor(a)
                }
                .font(.system(size: 26, weight: .black))
                .padding(.top, 15)

                HStack(spacing: 12) {
                    logo(size: 65)

                    VStack(alignment: .leading, spacing: 5) {
                        Text("GTAIphone Tools")
                            .font(.system(size: 16, weight: .black))
                            .foregroundColor(.white)

                        Text("Твой помощник в Grand Mobile")
                            .font(.system(size: 10))
                            .foregroundColor(AppColors.muted)

                        Text("УРОВЕНЬ \(adminLevel)")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.yellow)
                    }

                    Spacer()
                }
                .card(a, b)

                sectionTitle("ВОЗМОЖНОСТИ")

                feature(
                    "Клавиатура",
                    "Быстрые ответы и команды",
                    "keyboard.fill",
                    .keyboard
                )

                feature(
                    "Мои команды",
                    "Создание и редактирование",
                    "square.grid.2x2.fill",
                    .commands
                )

                feature(
                    "Чат-трекер",
                    "Учёт ответов на репорты",
                    "chart.bar.fill",
                    .tracker
                )

                feature(
                    "Настройки",
                    "Уровень и оформление",
                    "gearshape.fill",
                    .settings
                )

                HStack {
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 25))
                        .foregroundColor(b)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("GRAND MOBILE")
                            .font(.system(size: 13, weight: .black))
                            .foregroundColor(.white)

                        Text("GTAIphone Tools")
                            .font(.system(size: 9))
                            .foregroundColor(AppColors.muted)
                    }

                    Spacer()
                }
                .card(a, b)
            }
            .padding(15)
        }
    }

    // MARK: - Клавиатура

    private var keyboardScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                Image(systemName: "keyboard.fill")
                    .font(.system(size: 42))
                    .foregroundColor(b)

                Text("КЛАВИАТУРА")
                    .font(.system(size: 19, weight: .black))
                    .foregroundColor(.white)

                Text("GTAIphone Keyboard")
                    .font(.system(size: 11))
                    .foregroundColor(AppColors.muted)

                VStack(alignment: .leading, spacing: 8) {
                    Text("КАК ВКЛЮЧИТЬ")
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(b)

                    Text("1. Открой настройки iPhone.")
                    Text("2. Перейди в Основные → Клавиатура.")
                    Text("3. Нажми «Клавиатуры» → «Новые клавиатуры».")
                    Text("4. Выбери GTAIphone Keyboard.")
                    Text("5. Переключай клавиатуру кнопкой 🌐.")
                }
                .font(.system(size: 11))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .card(a, b)

                sectionTitle("ПРЕДПРОСМОТР КОМАНД")

                ForEach(commands.filter {
                    ($0.adminLevel ?? 1) <= adminLevel
                }) { command in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(command.title)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)

                            Text(command.text)
                                .font(.system(size: 10))
                                .foregroundColor(AppColors.muted)
                        }

                        Spacer()

                        Text(command.category)
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(b)
                    }
                    .card(a, b)
                }
            }
            .padding(15)
        }
    }

    // MARK: - Команды

    private var commandsScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                sectionTitle(
                    editingID == nil ? "СОЗДАТЬ КОМАНДУ" : "ИЗМЕНИТЬ КОМАНДУ"
                )

                VStack(alignment: .leading, spacing: 9) {
                    TextField("Название кнопки", text: $commandTitle)
                        .textFieldStyleCustom()

                    TextField(
                        "Текст команды или ответа",
                        text: $commandText,
                        axis: .vertical
                    )
                    .lineLimit(2...5)
                    .textFieldStyleCustom()

                    Text("КАТЕГОРИЯ")
                        .captionStyle(b)

                    Picker("Категория", selection: $commandCategory) {
                        ForEach(categories, id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.white)

                    Text("УРОВЕНЬ АДМИНИСТРАЦИИ")
                        .captionStyle(b)

                    HStack {
                        ForEach(1...5, id: \.self) { number in
                            Button {
                                commandLevel = number
                            } label: {
                                Text("\(number)")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(10)
                                    .background(
                                        commandLevel == number ? a : AppColors.panel2
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 9))
                            }
                        }
                    }

                    Button {
                        saveCommand()
                    } label: {
                        Label(
                            editingID == nil ? "Добавить команду" : "Сохранить",
                            systemImage: "plus.circle.fill"
                        )
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(a)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    if editingID != nil {
                        Button("Отменить редактирование") {
                            clearCommandForm()
                        }
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(AppColors.muted)
                    }
                }
                .card(a, b)

                sectionTitle("МОИ КОМАНДЫ • \(commands.count)")

                if commands.isEmpty {
                    emptyState("Пока нет команд")
                }

                ForEach(commands) { command in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(command.title)
                            .font(.system(size: 13, weight: .black))
                            .foregroundColor(.white)

                        Text(command.text)
                            .font(.system(size: 10))
                            .foregroundColor(AppColors.muted)

                        Text("\(command.category) • Уровень \(command.adminLevel ?? 1)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(b)

                        HStack {
                            Button("Изменить") {
                                commandTitle = command.title
                                commandText = command.text
                                commandCategory = command.category
                                commandLevel = command.adminLevel ?? 1
                                editingID = command.id
                            }

                            Spacer()

                            Button("Удалить", role: .destructive) {
                                commands.removeAll { $0.id == command.id }
                            }
                        }
                        .font(.system(size: 10, weight: .bold))
                    }
                    .card(a, b)
                }
            }
            .padding(15)
        }
    }

    private func saveCommand() {
        let cleanTitle = commandTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanText = commandText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanTitle.isEmpty, !cleanText.isEmpty else { return }

        if let id = editingID,
           let index = commands.firstIndex(where: { $0.id == id }) {
            commands[index].title = cleanTitle
            commands[index].text = cleanText
            commands[index].category = commandCategory
            commands[index].adminLevel = commandLevel
        } else {
            commands.append(
                ToolCommand(
                    title: cleanTitle,
                    text: cleanText,
                    category: commandCategory,
                    adminLevel: commandLevel
                )
            )
        }

        clearCommandForm()
    }

    private func clearCommandForm() {
        commandTitle = ""
        commandText = ""
        commandCategory = "Админ"
        commandLevel = 1
        editingID = nil
    }

    // MARK: - Чат-трекер

    private var trackerScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                Image(systemName: "chart.bar.xaxis")
                    .font(.system(size: 42))
                    .foregroundColor(b)

                Text("ЧАТ-ТРЕКЕР")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.white)

                Text("Учёт ответов на репорты")
                    .font(.system(size: 10))
                    .foregroundColor(AppColors.muted)

                VStack(alignment: .leading, spacing: 8) {
                    Text("НИК АДМИНИСТРАТОРА")
                        .captionStyle(b)

                    TextField("Например: Admin_Name", text: $trackerNickname)
                        .textFieldStyleCustom()
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Text("Ник сохраняется автоматически.")
                        .font(.system(size: 9))
                        .foregroundColor(AppColors.muted)
                }
                .card(a, b)

                VStack(spacing: 10) {
                    Text("ОБЛАСТЬ ИГРОВОГО ЧАТА")
                        .captionStyle(b)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    GeometryReader { geometry in
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black.opacity(0.8))

                            VStack(alignment: .leading, spacing: 7) {
                                Text("ПРЕДПРОСМОТР ЧАТА")
                                    .font(.system(size: 8, weight: .black))
                                    .foregroundColor(.green)

                                Text("[Репорт] Игрок: Помогите!")
                                Text("[Админ] \(trackerNickname.isEmpty ? "Admin_Name" : trackerNickname): Принято.")
                                Text("[Репорт] Игрок: Спасибо!")
                            }
                            .font(.system(size: 9))
                            .foregroundColor(.white.opacity(0.85))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(10)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.green.opacity(0.13))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(Color.green, lineWidth: 2)
                                )
                                .frame(
                                    width: min(frameSize.width, geometry.size.width - 12),
                                    height: min(frameSize.height, geometry.size.height - 12)
                                )
                                .overlay(alignment: .bottomTrailing) {
                                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                                        .font(.system(size: 10, weight: .black))
                                        .foregroundColor(.black)
                                        .padding(7)
                                        .background(Color.green)
                                        .clipShape(Circle())
                                        .offset(x: 5, y: 5)
                                        .gesture(
                                            DragGesture()
                                                .onChanged { value in
                                                    frameSize = CGSize(
                                                        width: max(120, min(geometry.size.width - 12, 220 + value.translation.width)),
                                                        height: max(65, min(geometry.size.height - 12, 110 + value.translation.height))
                                                    )
                                                }
                                        )
                                }
                                .offset(frameOffset)
                                .gesture(
                                    DragGesture()
                                        .onChanged { value in
                                            frameOffset = value.translation
                                        }
                                )
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .frame(height: 210)

                    Text("Перетаскивай зелёную рамку. Размер меняется за нижний правый угол.")
                        .font(.system(size: 9))
                        .foregroundColor(AppColors.muted)
                }
                .card(a, b)

                VStack(spacing: 9) {
                    Text("СЧЁТЧИК ОТВЕТОВ")
                        .captionStyle(b)

                    Text("\(trackerCount)")
                        .font(.system(size: 42, weight: .black))
                        .foregroundColor(.white)

                    Text("ответов отмечено вручную")
                        .font(.system(size: 9))
                        .foregroundColor(AppColors.muted)

                    HStack(spacing: 8) {
                        Button {
                            trackerCount += 1
                        } label: {
                            Label("+1 ответ", systemImage: "plus.circle.fill")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(11)
                                .background(Color.green.opacity(0.75))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        Button {
                            trackerCount = 0
                        } label: {
                            Label("Сбросить", systemImage: "arrow.counterclockwise")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(11)
                                .background(AppColors.panel2)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                .card(a, b)

                VStack(alignment: .leading, spacing: 8) {
                    Text("СОСТОЯНИЕ ТРЕКЕРА")
                        .captionStyle(b)

                    Toggle("Включить предпросмотр", isOn: $trackerEnabled)
                        .tint(.green)

                    Text("Переключатель управляет только предпросмотром внутри приложения. Автоматическое чтение игрового чата пока не реализовано.")
                        .font(.system(size: 9))
                        .foregroundColor(AppColors.muted)
                }
                .card(a, b)
            }
            .padding(15)
        }
    }

    // MARK: - Настройки

    private var settingsScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 13) {
                sectionTitle("УРОВЕНЬ АДМИНИСТРАЦИИ")

                VStack(alignment: .leading, spacing: 10) {
                    Text("Текущий уровень: \(adminLevel)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)

                    HStack {
                        ForEach(1...5, id: \.self) { number in
                            Button {
                                adminLevel = number
                            } label: {
                                Text("\(number)")
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(12)
                                    .background(adminLevel == number ? a : AppColors.panel2)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
                .card(a, b)

                sectionTitle("ОФОРМЛЕНИЕ")

                VStack(alignment: .leading, spacing: 10) {
                    ForEach(AppTheme.allCases) { item in
                        Button {
                            selectedTheme = item.rawValue
                        } label: {
                            HStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [item.first, item.second],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 28, height: 28)

                                Text(item.rawValue)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)

                                Spacer()

                                if selectedTheme == item.rawValue {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                }
                .card(a, b)

                sectionTitle("ИНФОРМАЦИЯ")

                VStack(alignment: .leading, spacing: 7) {
                    Text("GTAIphone Tools")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.white)

                    Text("Помощник для Grand Mobile.")
                        .font(.system(size: 10))
                        .foregroundColor(AppColors.muted)

                    Text("Некоторые возможности iOS ограничены системой.")
                        .font(.system(size: 9))
                        .foregroundColor(AppColors.muted)
                }
                .card(a, b)
            }
            .padding(15)
        }
    }

    // MARK: - Компоненты интерфейса

    private func logo(size: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(AppColors.panel2)

            RoundedRectangle(cornerRadius: size * 0.22)
                .stroke(
                    LinearGradient(
                        colors: [a, b],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )

            Text("G")
                .font(.system(size: size * 0.65, weight: .black, design: .rounded))
                .italic()
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, a, b],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .frame(width: size, height: size)
    }

    private func sectionTitle(_ title: String) -> some View {
        HStack {
            RoundedRectangle(cornerRadius: 2)
                .fill(
                    LinearGradient(
                        colors: [a, b],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 4, height: 18)

            Text(title)
                .font(.system(size: 11, weight: .black))
                .foregroundColor(.white)

            Spacer()
        }
    }

    private func feature(
        _ title: String,
        _ subtitle: String,
        _ icon: String,
        _ target: AppPage
    ) -> some View {
        Button {
            page = target
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundColor(b)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(.system(size: 9))
                        .foregroundColor(AppColors.muted)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .black))
                    .foregroundColor(b)
            }
            .card(a, b)
        }
        .buttonStyle(.plain)
    }

    private func emptyState(_ title: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 27))
                .foregroundColor(b)

            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .card(a, b)
    }

    // MARK: - Хранение команд

    private func saveCommands(_ items: [ToolCommand]) {
        guard
            let defaults = UserDefaults(suiteName: appGroup),
            let data = try? JSONEncoder().encode(items)
        else { return }

        defaults.set(data, forKey: "savedCommands")
    }

    private static func loadCommands() -> [ToolCommand] {
        let defaults = UserDefaults(suiteName: "group.com.gtaiphone.tools")

        if let data = defaults?.data(forKey: "savedCommands"),
           let saved = try? JSONDecoder().decode([ToolCommand].self, from: data) {
            return saved
        }

        return [
            ToolCommand(
                title: "Report",
                text: "/report",
                category: "Админ",
                adminLevel: 1
            ),
            ToolCommand(
                title: "Admins",
                text: "/admins",
                category: "Админ",
                adminLevel: 1
            ),
            ToolCommand(
                title: "Приветствие",
                text: "Приветствую! Чем могу помочь?",
                category: "Быстрый ответ",
                adminLevel: 1
            )
        ]
    }

    private static func loadLevel() -> Int {
        let value = UserDefaults(suiteName: "group.com.gtaiphone.tools")?
            .integer(forKey: "adminLevel") ?? 0

        return (1...5).contains(value) ? value : 1
    }
}

// MARK: - Стили

private struct AppCard: ViewModifier {
    let first: Color
    let second: Color

    func body(content: Content) -> some View {
        content
            .padding(12)
            .background(
                LinearGradient(
                    colors: [
                        AppColors.panel2.opacity(0.98),
                        AppColors.panel.opacity(0.98)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [first, second],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

private extension View {
    func card(_ first: Color, _ second: Color) -> some View {
        modifier(AppCard(first: first, second: second))
    }

    func textFieldStyleCustom() -> some View {
        self
            .font(.system(size: 11))
            .padding(11)
            .background(AppColors.panel2)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
    }

    func captionStyle(_ color: Color) -> some View {
        self
            .font(.system(size: 9, weight: .black))
            .tracking(0.5)
            .foregroundColor(color)
    }
}
