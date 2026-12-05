import SwiftUI

@main
struct GTAIphoneApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 20) {
                Text("GTAIPHONE TOOLS")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)

                Text("Клавиатура готовится к запуску")
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 0.1, green: 0.05, blue: 0.18))
        }
    }
}
