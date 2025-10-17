import Foundation

struct ItemPrediction: Identifiable, Codable, Hashable {
    let id: String
    var itemID: Int64?
    var itemText: String
    var predictedOutOfStockAt: Date?
    var confidence: Double
    var rationale: String

    private static func makeIdentifier(from itemID: Int64?, fallback: UUID = UUID()) -> String {
        if let itemID {
            return "prediction-\(itemID)"
        }
        return "prediction-\(fallback.uuidString)"
    }

    init(id: UUID = UUID(),
         itemID: Int64? = nil,
         itemText: String,
         predictedOutOfStockAt: Date? = nil,
         confidence: Double,
         rationale: String) {
        self.itemID = itemID
        self.itemText = itemText
        self.predictedOutOfStockAt = predictedOutOfStockAt
        self.confidence = confidence
        self.rationale = rationale
        self.id = ItemPrediction.makeIdentifier(from: itemID, fallback: id)
    }

    enum CodingKeys: String, CodingKey {
        case itemID = "itemId"
        case itemText
        case predictedOutOfStockAt
        case confidence
        case rationale
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let itemID = try container.decodeIfPresent(Int64.self, forKey: .itemID)
        let itemText = try container.decode(String.self, forKey: .itemText)

        var predictedOutOfStockAt: Date?
        if let rawDate = try container.decodeIfPresent(String.self, forKey: .predictedOutOfStockAt) {
            predictedOutOfStockAt = DateParser.date(from: rawDate)
        }

        let confidence = try container.decode(Double.self, forKey: .confidence)
        let rationale = try container.decode(String.self, forKey: .rationale)

        self.init(itemID: itemID,
                  itemText: itemText,
                  predictedOutOfStockAt: predictedOutOfStockAt,
                  confidence: confidence,
                  rationale: rationale)
    }
}

extension ItemPrediction {
    var formattedConfidence: String {
        NumberFormatter.percentFormatter.string(from: NSNumber(value: confidence)) ?? "\(Int(confidence * 100))%"
    }

    var formattedDepletionDate: String? {
        guard let predictedOutOfStockAt else { return nil }
        return DateFormatter.relativeDaysFormatter.string(from: predictedOutOfStockAt)
    }
}

