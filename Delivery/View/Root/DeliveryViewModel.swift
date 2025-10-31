import DI
import Core
import Combine
import SessionInterface
import UtilsInterface
import StringEx

private typealias Strings = LocationStrings.Delivery

private enum LoadingKey {
    case overlay
    case pullToRefresh
    case submit
}

class DeliveryViewModel: Injectable {

    // MARK: - Properties

    let container: DIContainer
    let actions: DeliveryActions
    private let isLoadedSubject = CurrentValueSubject<Bool, Never>(false)

    // MARK: - Services

    @Inject private var loadingManager: LoadingManagerType
    @Inject private var dataLoader: DeliveryDataLoaderType
    @Inject private var locationsStorage: DeliveryLocationsStorageType
    @Inject private var cityStorage: DeliveryCityStorageType
    @Inject private var currentLocationStorage: CurrentLocationStorageType
    @Inject private var sessionProvider: SessionStorageReaderType
    @Inject private var sessionCityStorage: SessionCityStorageType
    @Inject private var sessionLocationStorage: SessionLocationStorageType
    @Inject private var removeSender: DeliveryRemoveSenderType
    @Inject private var addressSender: DeliveryAddressSenderType
    @Inject private var confirmManager: ConfirmManagerType
    @Inject private var deliveryManager: DeliveryManagerType

    // MARK: - Initializer

    init(
        container: DIContainer,
        actions: DeliveryActions
    ) {
        self.container = container
        self.actions = actions
    }

    // MARK: - Output

    private(set) lazy var title: String? = {
        if sessionProvider.currentIsAuthorized {
            Strings.Title.authorized
        } else {
            Strings.Title.notAuthorized
        }
    }()

    private(set) lazy var isLoaded: AnyPublisher<Bool, Never> = {
        isLoadedSubject.eraseToAnyPublisher()
    }()

    private(set) lazy var isLoading: AnyPublisher<Bool, Never> = {
        loadingManager.isLoading(LoadingKey.overlay)
    }()

    private(set) lazy var alert: AnyPublisher<Alert, Never> = {
        loadingManager.alert
    }()

    private(set) lazy var isSubmitLoading: AnyPublisher<Bool, Never> = {
        loadingManager.isLoading(LoadingKey.submit)
    }()

    private(set) lazy var isDeliveryAvailable: AnyPublisher<Bool, Never> = {
        cityStorage.city
            .map { $0?.isAvailable ?? false }
            .eraseToAnyPublisher()
    }()

    private(set) lazy var isSubmitHidden: AnyPublisher<Bool, Never> = {
        Publishers.CombineLatest(
            locationsStorage.items,
            isLoadedSubject
        )
        .map { items, isLoaded in
            !isLoaded || items.isEmpty
        }
        .eraseToAnyPublisher()
    }()

    private(set) lazy var isSubmitDisabled: AnyPublisher<Bool, Never> = {
        Publishers.CombineLatest(
            locationsStorage.items,
            currentLocationStorage.locationId
        )
        .map { items, locationId in
            guard let locationId else {
                return true
            }
            return !items.contains { $0.id == locationId }
        }
        .eraseToAnyPublisher()
    }()

    private(set) lazy var tableData: AnyPublisher<DeliveryTableData, Never> = {
        Publishers.CombineLatest4(
            locationsStorage.items,
            currentLocationStorage.locationId,
            isDeliveryAvailable,
            isLoadedSubject
        )
        .map { items, locationId, isDeliveryAvailable, isLoaded in
            DeliveryTableData(
                isLoaded: isLoaded,
                isDeliveryAvailable: isDeliveryAvailable,
                items: items.map {
                    DeliveryTableDataItem(
                        location: $0,
                        isSelected: locationId == $0.id
                    )
                }
            )
        }
        .eraseToAnyPublisher()
    }()

    // MARK: - Input

    func load(_ overlay: Bool = true) {
        let key: LoadingKey = overlay ? .overlay : .pullToRefresh
        loadingManager.start(key)
        dataLoader.load { [weak self] error in
            guard let self else {
                return
            }
            loadingManager.stop(key, error: error)
            if error == nil {
                isLoadedSubject.send(true)
            }
        }
    }

    func pullToRefresh() {
        load(false)
    }

    func select(_ location: DeliveryLocationItem) {
        currentLocationStorage.set(location.id)
    }

    func add() {
        guard let city = cityStorage.currentCity else {
            return
        }
        deliveryManager.show(
            city: city,
            location: nil
        ) { [weak self] location in
            guard let self, let location else {
                return
            }
            locationsStorage.add(location)
            select(location)
        }
    }

    func edit(_ location: DeliveryLocationItem) {
        guard let city = cityStorage.currentCity else {
            return
        }
        deliveryManager.show(
            city: city,
            location: location
        ) { [weak self] location in
            guard let self, let location else {
                return
            }
            locationsStorage.update(location)
        }
    }

    func remove(_ location: DeliveryLocationItem) {
        let message = Strings.Confirm.Remove.text.ex
        message[.tag("address")].insert(location.address)
        confirmManager.show(
            presentation: .init(
                title: Strings.Confirm.Remove.title,
                message: message.string,
                acceptTitle: Strings.Confirm.Remove.accept,
                declineTitle: Strings.Confirm.Remove.decline
            ),
            acceptHandler: { [weak self] in
                guard let self else {
                    return
                }
                loadingManager.start(LoadingKey.overlay)
                removeSender.send(id: location.id) { [weak self] error in
                    guard let self else {
                        return
                    }
                    if error == nil {
                        locationsStorage.remove(id: location.id)
                    }
                    loadingManager.stop(LoadingKey.overlay, error: error)
                }
            },
            declineHandler: nil
        )
    }

    func submit() {
        guard let locationId = currentLocationStorage.currentLocationId else {
            return
        }
        let location = locationsStorage.currentItems.first { $0.id == locationId }
        guard let location else {
            return
        }
        let sessionLocation: SessionLocationDeliveryItem = .create(from: location)
        sessionLocationStorage.set(
            delivery: sessionLocation
        )
        if let city = cityStorage.currentCity, let fiasId = location.fiasId, !fiasId.isEmpty {
            loadingManager.start(LoadingKey.submit)
            let data = DeliveryAddressData(
                cityId: city.id,
                fiasId: fiasId
            )
            addressSender.send(data) { [weak self] _ in
                self?.loadingManager.success(LoadingKey.submit)
                self?.actions.done(sessionLocation)
            }
        } else {
            actions.done(sessionLocation)
        }
    }
}
