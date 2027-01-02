import Foundation

/// A complete Swift file that learners can use in Xcode as it is.
///
/// The files are in the Samples folder, which is copied into the app instead of being
/// compiled into it. `Tools/check-samples.sh` compiles them, so what's on screen works.
struct Sample: Identifiable, Hashable {
    /// Within the Samples folder, such as "Lessons/button/ContentView.swift".
    let path: String

    init(_ path: String) { self.path = path }

    var id: String { path }
    /// What to call the file in Xcode.
    var name: String { String(path.split(separator: "/").last ?? "") }

    /// Nil if the file is missing, which a test checks for.
    func url(in folder: URL) -> URL? {
        let url = folder.appending(path: path)
        return FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) ? url : nil
    }
}
