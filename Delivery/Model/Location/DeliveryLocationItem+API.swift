import SwiftyJSON
import GeoInterface

private enum APIParameter {
    static let id = "id"
    static let address = "address"
    static let street = "street"
    static let house = "home"
    static let coordinate = "coordinates"
    static let flat = "flat"
    static let entrance = "entrance"
    static let floor = "floor"
    static let intercom = "intercom"
    static let comment = "comment"
    static let fiasId = "fiasId"
}

enum DeliveryLocationItemCreateFromAPIError: Error {
    case incorrectId
    case emptyAddress
    case emptyStreet
    case emptyHouse
}

extension DeliveryLocationItem {
    static func create(
        from json: JSON,
        coordinateParser: CoordinateParserType
    ) throws -> Self {
        guard let id = json[APIParameter.id].int, id > 0 else {
            throw DeliveryLocationItemCreateFromAPIError.incorrectId
        }
        guard let address = json[APIParameter.address].string, !address.isEmpty else {
            throw DeliveryLocationItemCreateFromAPIError.emptyAddress
        }
        guard let street = json[APIParameter.street].string, !street.isEmpty else {
            throw DeliveryLocationItemCreateFromAPIError.emptyStreet
        }
        guard let house = json[APIParameter.house].string, !house.isEmpty else {
            throw DeliveryLocationItemCreateFromAPIError.emptyHouse
        }

        return .init(
            id: id,
            coordinate: try coordinateParser.parse(json[APIParameter.coordinate]),
            address: address,
            street: street,
            house: house,
            flat: json[APIParameter.flat].string,
            entrance: json[APIParameter.entrance].string,
            floor: json[APIParameter.floor].string,
            intercom: json[APIParameter.intercom].string,
            comment: json[APIParameter.comment].string,
            fiasId: json[APIParameter.fiasId].string
        )
    }
}
