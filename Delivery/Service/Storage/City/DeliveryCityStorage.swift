import Combine

class DeliveryCityStorage: DeliveryCityStorageType {
    private let subject = CurrentValueSubject<DeliveryCityItem?, Never>(nil)

    private(set) lazy var city: AnyPublisher<DeliveryCityItem?, Never> = {
        subject
            .eraseToAnyPublisher()
    }()

    var currentCity: DeliveryCityItem? {
        subject.value
    }

    func set(_ city: DeliveryCityItem?) {
        subject.send(city)
    }
}
