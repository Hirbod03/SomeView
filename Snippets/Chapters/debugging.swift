import Foundation

func average(of ratings: [Int]) -> Double {
    // Shows up in Xcode's console
    print("ratings:", ratings)

    var sum = 0
    for rating in ratings {
        sum += rating
        print("added \(rating), sum is \(sum)")
    }
    return Double(sum) / Double(ratings.count)
}
