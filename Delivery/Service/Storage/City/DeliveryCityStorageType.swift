import Combine

protocol DeliveryCityStorageReaderType {
    var city: AnyPublisher<DeliveryCityItem?, Never> { get }
    var currentCity: DeliveryCityItem? { get }
}

protocol DeliveryCityStorageWriterType {
    func set(_ city: DeliveryCityItem?)
}

protocol DeliveryCityStorageType: DeliveryCityStorageWriterType, DeliveryCityStorageReaderType {
}
