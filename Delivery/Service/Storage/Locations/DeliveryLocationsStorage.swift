import Combine

class DeliveryLocationsStorage: DeliveryLocationsStorageType {
    private let subject = CurrentValueSubject<[DeliveryLocationItem], Never>([])

    private(set) lazy var items: AnyPublisher<[DeliveryLocationItem], Never> = {
        subject.eraseToAnyPublisher()
    }()

    var currentItems: [DeliveryLocationItem] {
        subject.value
    }

    func set(_ items: [DeliveryLocationItem]) {
        subject.send(items)
    }

    func add(_ item: DeliveryLocationItem) {
        var items = currentItems
        items.append(item)
        subject.send(items)
    }

    func update(_ item: DeliveryLocationItem) {
        var items = currentItems
        let index = items.firstIndex { $0.id == item.id }
        if let index {
            items[index] = item
            subject.send(items)
        }
    }

    func remove(id: Int) {
        var items = currentItems
        items.removeAll { $0.id == id }
        subject.send(items)
    }

    func reset() {
        subject.send([])
    }
}
