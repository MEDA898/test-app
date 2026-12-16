import SwiftUI

struct WeatherResponse: Codable {
    struct Current: Codable {
        let temperature_2m: Double
        let weather_code: Int
        let wind_speed_10m: Double
    }
    let current: Current
}

struct ContentView: View {
    @State private var temp: Double?
    @State private var weatherCode: Int = 0
    @State private var wind: Double = 0
    @State private var isLoading = true
    @State private var errorText: String?

    private let cityName = "Москва"
    private let lat = 55.7558
    private let lon = 37.6173

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.black, Color(red: 0.08, green: 0.12, blue: 0.25)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text(cityName)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white)

                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.5)
                        .padding(.top, 60)
                } else if let errorText {
                    Text(errorText)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                } else if let temp {
                    Image(systemName: iconName(for: weatherCode))
                        .font(.system(size: 90))
                        .foregroundStyle(.white)
                        .symbolEffect(.pulse)

                    Text("\(Int(temp.rounded()))°")
                        .font(.system(size: 110, weight: .bold))
                        .foregroundStyle(.white)

                    Text(description(for: weatherCode))
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.8))

                    HStack(spacing: 6) {
                        Image(systemName: "wind")
                        Text("\(Int(wind.rounded())) км/ч")
                    }
                    .foregroundStyle(.white.opacity(0.6))
                }

                Spacer()
            }
            .padding(.top, 80)
        }
        .task {
            await loadWeather()
        }
    }

    private func loadWeather() async {
        isLoading = true
        errorText = nil

        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,weather_code,wind_speed_10m"
        guard let url = URL(string: urlString) else {
            errorText = "Неверный URL"
            isLoading = false
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(WeatherResponse.self, from: data)
            self.temp = decoded.current.temperature_2m
            self.weatherCode = decoded.current.weather_code
            self.wind = decoded.current.wind_speed_10m
        } catch {
            self.errorText = "Ошибка загрузки: \(error.localizedDescription)"
        }
        isLoading = false
    }

    private func iconName(for code: Int) -> String {
        switch code {
        case 0: return "sun.max.fill"
        case 1, 2: return "cloud.sun.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51, 53, 55, 56, 57: return "cloud.drizzle.fill"
        case 61, 63, 65, 66, 67: return "cloud.rain.fill"
        case 71, 73, 75, 77: return "cloud.snow.fill"
        case 80, 81, 82: return "cloud.heavyrain.fill"
        case 85, 86: return "cloud.snow.fill"
        case 95, 96, 99: return "cloud.bolt.rain.fill"
        default: return "cloud.fill"
        }
    }

    private func description(for code: Int) -> String {
        switch code {
        case 0: return "Ясно"
        case 1, 2: return "Малооблачно"
        case 3: return "Пасмурно"
        case 45, 48: return "Туман"
        case 51, 53, 55: return "Морось"
        case 61, 63, 65: return "Дождь"
        case 71, 73, 75: return "Снег"
        case 80, 81, 82: return "Ливень"
        case 95, 96, 99: return "Гроза"
        default: return "Погода"
        }
    }
}

#Preview {
    ContentView()
}
