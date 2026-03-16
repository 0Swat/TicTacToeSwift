import SwiftUI

// MARK: - Menu Główne
struct MainMenuView: View {
    @ObservedObject var gameManager: GameManager

    var body: some View {
        VStack(spacing: 30) {
            Text("Kółko i Krzyżyk")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .padding(.bottom, 20)

            menuButton(title: "Graj na jednym telefonie", color: .blue) {
                gameManager.startLocalGame()
            }

            menuButton(title: "Graj w sieci Wi-Fi", color: .blue) {
                gameManager.startMatchmaking()
            }

            menuButton(title: "Wyjście", color: .red) {
                exit(0)
            }
        }
    }

    @ViewBuilder
    private func menuButton(title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.title3).bold()
                .frame(maxWidth: .infinity)
                .padding()
                .background(color)
                .foregroundColor(.white)
                .cornerRadius(15)
        }
        .padding(.horizontal, 40)
    }
}
