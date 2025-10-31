import GeoInterface

struct DeliveryCityItem: Equatable {
    let id: Int
    let name: String
    let coordinate: Coordinate?
    let isAvailable: Bool
}
