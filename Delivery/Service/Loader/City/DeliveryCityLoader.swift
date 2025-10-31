import Core
import SessionInterface

class DeliveryCityLoader: DataLoader, DeliveryCityLoaderType {
    private let fetcher: DeliveryCityFetcherType
    private let storage: Storage

    init(
        fetcher: DeliveryCityFetcherType,
        storage: Storage,
        triggers: [DataLoaderTriggerType]
    ) {
        self.fetcher = fetcher
        self.storage = storage
        super.init(triggers: triggers)
    }

    override func execute(completion: DataLoaderCompletion?) {
        guard let cityId = storage.session.currentCity?.id else {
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
            case .success(let city):
                storage.city.set(city)
                completion?(nil)
            case .failure(let error):
                completion?(error)
            }
        }
    }
}

extension DeliveryCityLoader {
    struct Storage {
        let city: DeliveryCityStorageType
        let session: SessionCityStorageReaderType
    }
}
