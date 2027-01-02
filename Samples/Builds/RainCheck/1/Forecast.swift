import Foundation

// The part of the answer that this app needs. Everything else in it is ignored.
struct Forecast: Decodable {
    let daily: Daily

    struct Daily: Decodable {
        // In percent, one number for each day. The first one is today.
        let rainChance: [Int]

        // What it's called in the JSON.
        enum CodingKeys: String, CodingKey {
            case rainChance = "precipitation_probability_max"
        }
    }

    var days: [Day] {
        zip(["Today", "Tomorrow", "In two days"], daily.rainChance).map { name, chance in
            Day(name: name, rainChance: chance)
        }
    }

    // A real answer, shortened. With it, you don't need the internet to work on the screen.
    static let example = """
    {
        "timezone": "Europe/Berlin",
        "daily": {
            "time": ["2027-01-02", "2027-01-03", "2027-01-04"],
            "precipitation_probability_max": [100, 25, 3]
        }
    }
    """
}

struct Day: Identifiable {
    let name: String
    let rainChance: Int

    var id: String { name }

    var advice: String {
        switch rainChance {
        case 60...: "Take an umbrella"
        case 30..<60: "It may rain"
        default: "Leave the umbrella at home"
        }
    }

    var symbol: String {
        switch rainChance {
        case 60...: "cloud.rain.fill"
        case 30..<60: "cloud.fill"
        default: "sun.max.fill"
        }
    }
}
