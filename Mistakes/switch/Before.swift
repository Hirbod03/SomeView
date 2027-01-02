// Error: Switch must be exhaustive
enum Size { case small, medium, large }

func price(of size: Size) -> Double {
    switch size {
    case .small: 3.0
    case .medium: 4.0
    }
}
