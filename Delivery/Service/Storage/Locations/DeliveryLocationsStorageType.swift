import Combine

protocol DeliveryLocationsStorageReaderType {
    var items: AnyPublisher<[DeliveryLocationItem], Never> { get }
    var currentItems: [DeliveryLocationItem] { get }
}

protocol DeliveryLocationsStorageWriterType {
    func set(_ items: [DeliveryLocationItem])
    func add(_ item: DeliveryLocationItem)
    func update(_ item: DeliveryLocationItem)
    func remove(id: Int)
    func reset()
}

protocol DeliveryLocationsStorageType: DeliveryLocationsStorageWriterType, DeliveryLocationsStorageReaderType {
}
