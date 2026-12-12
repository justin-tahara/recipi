import Foundation

/// Suggestions are references to existing ingredient lines. The cook always
/// sees the recipe's own amounts with the current scale and units applied.
public struct StepIngredients: Equatable, Sendable {
    private let step: String
    private let names: [String]

    public init(step: String, ingredients: [String]) {
        self.step = step
        self.names = ingredients.map { line in
            let name = IngredientScaling.itemName(of: IngredientParser.parse(line))
            return name.isEmpty ? line : name
        }
    }

    /// Keep matches in recipe order, including direct mentions when the
    /// model is unavailable. Model IDs start at 1. Invalid IDs are ignored.
    public func indices(suggestedIDs: [Int] = []) -> [Int] {
        let ids = Set(suggestedIDs)
        let instruction = Self.normalized(step)
        return names.indices.filter { index in
            if ids.contains(index + 1) { return true }
            let name = Self.normalized(names[index])
            guard !name.isEmpty else { return false }
            // Kana and Han text generally has no word separators.
            if name.unicodeScalars.contains(where: { (0x3040...0x30ff).contains($0.value) || (0x3400...0x9fff).contains($0.value) }) {
                return instruction.contains(name)
            }
            let words = " " + instruction + " "
            if words.contains(" " + name + " ") { return true }
            // Common English singular/plural changes, without partial hits
            // such as "oil" in "boil" or "rice" in "licorice".
            guard name.count > 2 else { return false }
            let variant = name.hasSuffix("s") ? String(name.dropLast()) : name + "s"
            return words.contains(" " + variant + " ")
        }
    }

    private static func normalized(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .split { !$0.isLetter && !$0.isNumber }
            .joined(separator: " ")
    }

    /// Only the current instruction and item names are used. Skip very
    /// long inputs instead of truncating a recipe or splitting across calls.
    public var modelInput: String? {
        struct Item: Encodable { let id: Int; let name: String }
        struct Input: Encodable { let instruction: String; let items: [Item] }
        guard !names.isEmpty, names.count <= 40, !step.isEmpty, step.utf8.count <= 1200,
              names.allSatisfy({ $0.utf8.count <= 240 }) else { return nil }
        let items = names.enumerated().map { Item(id: $0.offset + 1, name: $0.element) }
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(Input(instruction: step, items: items)),
              data.count <= 3000 else { return nil }
        return String(decoding: data, as: UTF8.self)
    }
}
