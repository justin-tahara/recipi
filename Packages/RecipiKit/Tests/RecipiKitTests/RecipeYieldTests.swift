import RecipiKit
import Testing

struct RecipeYieldTests {
    @Test(arguments: ["2", "Serves 2", "2 servings", "２人分", "2 人份", "2人"])
    func hasAnAdjustableCount(text: String) {
        let yield = RecipeYield(servings: 2, text: text)
        #expect(yield.servings == 2)
        #expect(yield.original == nil)
    }

    @Test(arguments: [
        ("24 cookies", 24), ("1 sheet pan", 1), ("Serves 4–6", 4),
        ("2〜3人分", 2), ("12个包子", 12), ("約 2 人份", 2), ("125 servings", 125),
    ])
    func preservesRangesAndBatches(text: String, first: Int) {
        let yield = RecipeYield(servings: first, text: text)
        #expect(yield.servings == nil)
        #expect(yield.original == text)
    }

    @Test func keepsManuallyEnteredServings() {
        let yield = RecipeYield(servings: 10, text: "Makes 1 loaf")
        #expect(yield.servings == 10)
        #expect(yield.original == "Makes 1 loaf")
        #expect(RecipeYield(servings: 3, text: nil).servings == 3)
        #expect(RecipeYield(servings: nil, text: "as needed").original == "as needed")
    }
}
