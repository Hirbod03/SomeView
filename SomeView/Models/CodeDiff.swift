import Foundation

/// Compares two versions of a snippet by line, to show what a setting did to it.
enum CodeDiff {
    static func lines(of code: String) -> [String] {
        code.components(separatedBy: "\n")
    }

    /// The number of spaces a line starts with.
    static func indentation(of line: String) -> Int {
        line.prefix { $0 == " " }.count
    }

    /// The indices of the lines in `new` that are new or different. A line that was
    /// only removed leaves nothing to point at.
    static func changedLines(from old: String, to new: String) -> Set<Int> {
        let changes = lines(of: new).difference(from: lines(of: old))
        return Set(changes.insertions.map { change in
            switch change {
            case .insert(let offset, _, _), .remove(let offset, _, _): offset
            }
        })
    }
}
