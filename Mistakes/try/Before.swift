// Error: Call can throw, but it is not marked with 'try' and the error is not handled
import Foundation

func read(_ file: URL) {
    let data = Data(contentsOf: file)
    print(data.count)
}
