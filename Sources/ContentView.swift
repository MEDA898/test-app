import SwiftUI

struct ContentView: View {
    @State private var tapped = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 60) {
                Text("тест")
                    .font(.system(size: 64, weight: .bold))
                    .foregroundStyle(.white)

                Button {
                    tapped.toggle()
                } label: {
                    Text(tapped ? "Нажато" : "Нажми")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 36)
                        .padding(.vertical, 16)
                        .background {
                            ZStack {
                                Capsule().fill(.ultraThinMaterial)
                                Capsule().fill(
                                    LinearGradient(
                                        colors: [
                                            .white.opacity(0.35),
                                            .white.opacity(0.05)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                Capsule().stroke(
                                    LinearGradient(
                                        colors: [
                                            .white.opacity(0.8),
                                            .white.opacity(0.1)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                            }
                            .shadow(color: .white.opacity(0.2), radius: 24, y: 10)
                        }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
