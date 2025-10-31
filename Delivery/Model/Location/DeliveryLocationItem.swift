import GeoInterface

struct DeliveryLocationItem: Equatable {
    let id: Int
    let coordinate: Coordinate
    let address: String
    let street: String
    let house: String
    let flat: String?
    let entrance: String?
    let floor: String?
    let intercom: String?
    let comment: String?
    let fiasId: String?

    var shortAddress: String {
        "\(street), \(house)"
    }

    var isPrivateHouse: Bool {
        (flat ?? "").isEmpty && (entrance ?? "").isEmpty
    }
}
