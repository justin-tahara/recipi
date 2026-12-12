import Foundation

/// Imported recipes often store the first number in the yield as a serving
/// count. Keep ranges and quantities like "24 cookies" intact for reading.
public struct RecipeYield: Sendable, Equatable {
    public let servings: Int?
    public let original: String?

    public init(servings: Int?, text: String?) {
        let label = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let valid = servings.flatMap { (1...99).contains($0) ? $0 : nil }
        guard !label.isEmpty else {
            self.servings = valid
            original = valid == nil ? servings.map(String.init) : nil
            return
        }
        let compact = label.folding(options: [.caseInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .filter { !$0.isWhitespace }
        if let valid, [
            "\(valid)", "serves\(valid)", "serves:\(valid)", "\(valid)serving", "\(valid)servings",
            "\(valid)people", "\(valid)portions", "\(valid)人", "\(valid)人分", "\(valid)人份", "\(valid)名分",
        ].contains(compact) {
            self.servings = valid
            original = nil
        } else {
            // An independently entered count (e.g. 10 servings from one
            // loaf) is still useful alongside the original yield.
            self.servings = RecipeValues.servings(in: label) == valid ? nil : valid
            original = label
        }
    }
}
