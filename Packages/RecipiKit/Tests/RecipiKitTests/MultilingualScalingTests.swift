import Testing
@testable import RecipiKit

struct MultilingualScalingTests {
    @Test(arguments: [
        ("1-1/2 cups flour", "3 cups flour"),
        ("2-1⁄4 tsp sugar", "4½ tsp sugar"),
        ("0,125 kg de beurre", "¼ kg de beurre"),
        ("1,250 g flour", "2500 g flour"),
        ("1-2 eggs", "2–4 eggs"),
        ("1/2-3/4 cup sugar", "1–1½ cup sugar"),
        ("ご飯 2杯分", "ご飯 4杯分"),
        ("ごはん １杯", "ごはん 2杯"),
        ("鸡蛋 2个", "鸡蛋 4个"),
        ("雞蛋 2個", "雞蛋 4個"),
        ("牛奶 250毫升", "牛奶 500毫升"),
        ("醬油 １大匙", "醬油 2大匙"),
        ("蒜 2〜3瓣", "蒜 4–6瓣"),
        ("鹽 0.5克", "鹽 1克"),
        ("糖 1茶匙", "糖 2茶匙"),
        ("鲜奶 1公升", "鲜奶 2公升"),
        ("葱 2根", "葱 4根"),
        ("高汤 2碗", "高汤 4碗"),
    ])
    func amountsInOriginalOrder(source: String, doubled: String) {
        let item = IngredientParser.parse(source)
        #expect(item.scaled(by: 1) == source)
        #expect(item.scaled(by: 2) == doubled)
        #expect(item.display(scaledBy: 2, in: .asWritten) == doubled)
        let parts = item.displayParts(scaledBy: 2, in: .asWritten)
        #expect(parts.lead + parts.amount + parts.rest == doubled)
    }

    @Test func avoidsGuessingRegionalUnits() {
        #expect(IngredientParser.parse("ご飯 2杯分").display(scaledBy: 2, in: .us) == "ご飯 4杯分")
        #expect(IngredientParser.parse("米 1杯").display(scaledBy: 2, in: .metric) == "米 2杯")
        #expect(IngredientParser.parse("酱油 少许").quantity == nil)
        #expect(IngredientParser.parse("鸡蛋 2个（可选）").quantity == nil)
        #expect(IngredientParser.parse("500克面粉").unit == "g")
        #expect(IngredientParser.parse("牛奶 250毫升").unit == "ml")
        #expect(IngredientParser.parse("高湯 2公升").unit == "l")
        #expect(IngredientParser.parse("牛奶 250毫升").display(scaledBy: 2, in: .us) == "牛奶 2 cups")
    }

    @Test func tinyPositiveAmountsRemainVisible() {
        #expect(IngredientParser.parse("⅛ tsp yeast").scaled(by: 0.125) != "0 tsp yeast")
        #expect(QuantityFormatter.string(from: 0.001) == "0.001")
    }
}
