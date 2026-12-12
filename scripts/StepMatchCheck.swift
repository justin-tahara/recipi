import Foundation
import RecipiKit

@main
struct StepMatchCheck {
    static func main() async {
        let cases: [(String, String, [String], [Int])] = [
            ("en", "Slice the scallions thinly.", ["1 tbsp sesame oil", "3 green onions", "250 g beef"], [1]),
            ("ja", "豚肉を炒めてから、しょうゆを加える。", ["豚肉 150g", "醤油 大さじ2", "砂糖 小さじ1"], [0, 1]),
            ("zh-Hans", "把西红柿切成小块。", ["番茄 2个", "鸡蛋 3个", "牛奶 250毫升"], [0]),
            ("zh-Hant", "先將馬鈴薯切塊。", ["洋芋 2個", "牛奶 250毫升", "雞蛋 2個"], [0]),
            ("en", "Let the bowl rest for 10 minutes.", ["2 eggs", "1 cup milk"], []),
            ("ja", "蓋をして火を止める。", ["うどん 2玉", "牛肉 200g", "醤油 大さじ2"], []),
        ]
        var failures = 0
        for (language, step, items, expected) in cases {
            let request = StepIngredients(step: step, ingredients: items)
            guard let input = request.modelInput else { exit(1) }
            do {
                guard let ids = try await StepIngredientModel.suggest(input: input, language: language) else {
                    print("No model available for", language, "on this Mac. Direct matches remain available.")
                    failures += 1
                    continue
                }
                let result = request.indices(suggestedIDs: ids)
                print(language, step, "→", result.map { items[$0] })
                if result != expected {
                    print("Review expected ingredients", expected.map { items[$0] })
                    failures += 1
                }
            } catch {
                print("Model call failed for", language, error)
                failures += 1
            }
        }
        print(cases.count - failures, "of", cases.count, "model checks passed")
        if failures > 0 { exit(1) }
    }
}
