import SwiftyJSON
import GeoInterface

class DeliveryCityParser: DeliveryCityParserType {
    private let coordinateParser: CoordinateParserType

    init(
        coordinateParser: CoordinateParserType
    ) {
        self.coordinateParser = coordinateParser
    }

    func parse(_ json: JSON) throws -> DeliveryCityItem {
        try DeliveryCityItem.create(
            from: json,
            coordinateParser: coordinateParser
        )
    }
}
