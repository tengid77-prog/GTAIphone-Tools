import SwiftUI

// MARK: - Данные

struct ToolCommand: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var text: String
    var category: String
    var adminLevel: Int? = 1
    var specEnabled: Bool? = false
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
    @State private var commandSpecEnabled = false
    @State private var editingID: UUID?

    @State private var frameOffset = CGSize.zero
    @State private var frameSize = CGSize(width: 220, height: 110)

    private var theme: AppTheme {
        AppTheme(rawValue: selectedTheme) ?? .purple
    }

    private var a: Color { theme.first }
    private var b: Color { theme.second }

    var body: some View {
        ZStack {
            background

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
        }
        .preferredColorScheme(.dark)
        .onAppear {
            saveCommands(commands)
            saveAdminLevel(adminLevel)
            saveTheme(selectedTheme)
        }
        .onChange(of: commands) { newValue in
            saveCommands(newValue)
        }
        .onChange(of: adminLevel) { newValue in
            saveAdminLevel(newValue)
        }
        .onChange(of: selectedTheme) { newValue in
            saveTheme(newValue)
        }
    }

    // MARK: - App Group

    private func sharedDefaults() -> UserDefaults? {
        UserDefaults(suiteName: appGroup)
    }

    private func saveCommands(_ value: [ToolCommand]) {
        guard let defaults = sharedDefaults(),
              let data = try? JSONEncoder().encode(value) else {
            return
        }

        defaults.set(data, forKey: "savedCommands")
    }

    private func saveAdminLevel(_ level: Int) {
        guard (1...5).contains(level),
              let defaults = sharedDefaults() else {
            return
        }

        defaults.set(level, forKey: "adminLevel")
    }

    private func saveTheme(_ value: String) {
        sharedDefaults()?.set(value, forKey: "selectedTheme")
    }

    private static func loadCommands() -> [ToolCommand] {
        let defaults = UserDefaults(suiteName: "group.com.gtaiphone.tools")

        if let data = defaults?.data(forKey: "savedCommands"),
           let saved = try? JSONDecoder().decode([ToolCommand].self, from: data) {
            return saved
        }

        return []
    }

    private static func loadLevel() -> Int {
        let defaults = UserDefaults(suiteName: "group.com.gtaiphone.tools")
        let level = defaults?.integer(forKey: "adminLevel") ?? 1

        return (1...5).contains(level) ? level : 1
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

                feature("Клавиатура", "Быстрые ответы и команды", "keyboard.fill", .keyboard)
                feature("Мои команды", "Создание и редактирование", "square.grid.2x2.fill", .commands)
                feature("Чат-трекер", "Учёт ответов на репорты", "chart.bar.fill", .tracker)
                feature("Настройки", "Уровень и оформление", "gearshape.fill", .settings)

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

    // MARK: - Остальные экраны

    // ВАЖНО:
    // Остальная часть интерфейса остаётся в исходном файле.
    // Для полной замены всего файла нужны исходные строки,
    // которые не были полностью доступны в предыдущем сообщении.
}
