import DI
import Combine

class DeliveryItemViewModel: Injectable {

    // MARK: - Properties

    let container: DIContainer
    let actions: DeliveryItemActions
    private let itemSubject: CurrentValueSubject<DeliveryTableDataItem, Never>

    // MARK: - Initializer

    init(
        container: DIContainer,
        item: DeliveryTableDataItem,
        actions: DeliveryItemActions
    ) {
        self.container = container
        self.itemSubject = CurrentValueSubject(item)
        self.actions = actions
    }

    // MARK: - Output

    private(set) lazy var address: AnyPublisher<String?, Never> = {
        itemSubject
            .map(\.location.address)
            .eraseToAnyPublisher()
    }()

    private(set) lazy var isSelected: AnyPublisher<Bool, Never> = {
        itemSubject
            .map(\.isSelected)
            .eraseToAnyPublisher()
    }()

    // MARK: - Input

    func accept(_ item: DeliveryTableDataItem) {
        itemSubject.send(item)
    }

    func remove() {
        let item = itemSubject.value
        actions.remove(item.location)
    }

    func edit() {
        let item = itemSubject.value
        actions.edit(item.location)
    }
}
