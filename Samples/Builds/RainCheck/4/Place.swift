import Foundation

enum Place: String, CaseIterable {
    case berlin = "Berlin"
    case lima = "Lima"
    case mumbai = "Mumbai"
    case seattle = "Seattle"

    var latitude: Double {
        switch self {
        case .berlin: 52.52
        case .lima: -12.05
        case .mumbai: 19.08
        case .seattle: 47.61
        }
    }

    var longitude: Double {
        switch self {
        case .berlin: 13.41
        case .lima: -77.04
        case .mumbai: 72.88
        case .seattle: -122.33
        }
    }
}
