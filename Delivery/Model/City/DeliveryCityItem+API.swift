import SwiftyJSON
import GeoInterface

private enum APIParameter {
    static let id = "id"
    static let name = "name"
    static let coordinate = "coordinates"
    static let isAvailable = "hasDelivery"
}

enum DeliveryCityItemCreateFromAPIError: Error {
    case incorrectId
    case emptyName
}

extension DeliveryCityItem {
    static func create(
        from json: JSON,
        coordinateParser: CoordinateParserType
    ) throws -> Self {
        guard let id = json[APIParameter.id].int, id > 0 else {
            throw DeliveryCityItemCreateFromAPIError.incorrectId
        }
        guard let name = json[APIParameter.name].string, !name.isEmpty else {
            throw DeliveryCityItemCreateFromAPIError.emptyName
        }

        return .init(
            id: id,
            name: name,
            coordinate: try? coordinateParser.parse(json[APIParameter.coordinate]),
            isAvailable: json[APIParameter.isAvailable].boolValue
        )
    }
}
