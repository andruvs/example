import SwiftyJSON
import GeoInterface

class DeliveryLocationParser: DeliveryLocationParserType {
    private let coordinateParser: CoordinateParserType

    init(
        coordinateParser: CoordinateParserType
    ) {
        self.coordinateParser = coordinateParser
    }

    func parse(_ json: JSON) throws -> DeliveryLocationItem {
        try DeliveryLocationItem.create(
            from: json,
            coordinateParser: coordinateParser
        )
    }
}
