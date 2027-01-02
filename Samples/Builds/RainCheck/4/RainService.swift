import Foundation

// Talks to the weather service, so the screens don't have to know how that works.
struct RainService {
    func days(for place: Place) async throws -> [Day] {
        let url = URL(string: "https://api.open-meteo.com/v1/forecast")!
            .appending(queryItems: [
                URLQueryItem(name: "latitude", value: "\(place.latitude)"),
                URLQueryItem(name: "longitude", value: "\(place.longitude)"),
                URLQueryItem(name: "daily", value: "precipitation_probability_max"),
                URLQueryItem(name: "forecast_days", value: "3"),
                // Days start at midnight in that place, and not in Greenwich.
                URLQueryItem(name: "timezone", value: "auto")
            ])

        let (data, response) = try await URLSession.shared.data(from: url)
        // A server's "not found" is an answer too, so it isn't thrown as an error.
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(Forecast.self, from: data).days
    }
}
