import Core
import SessionInterface

class DeliveryLocationsLoader: DataLoader, DeliveryLocationsLoaderType {
    private let fetcher: DeliveryLocationsFetcherType
    private let storage: Storage

    init(
        fetcher: DeliveryLocationsFetcherType,
        storage: Storage,
        triggers: [DataLoaderTriggerType]
    ) {
        self.fetcher = fetcher
        self.storage = storage
        super.init(triggers: triggers)
    }

    override func execute(completion: DataLoaderCompletion?) {
        guard let cityId = storage.city.currentCity?.id else {
            completion?(nil)
            return
        }
        fetcher.fetch(
            cityId: cityId
        ) { [weak self] result in
            guard let self else {
                completion?(nil)
                return
            }
            switch result {
            case .success(let locations):
                storage.locations.set(locations)
                completion?(nil)
            case .failure(let error):
                completion?(error)
            }
        }
    }
}

extension DeliveryLocationsLoader {
    struct Storage {
        let locations: DeliveryLocationsStorageType
        let city: SessionCityStorageReaderType
    }
}
