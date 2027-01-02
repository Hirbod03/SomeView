import Foundation

func read(_ file: URL) {
    do {
        let data = try Data(contentsOf: file)
        print(data.count)
    } catch {
        print(error)
    }
}
