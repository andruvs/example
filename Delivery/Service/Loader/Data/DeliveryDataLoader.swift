import Core

class DeliveryDataLoader: DataLoader, DeliveryDataLoaderType {
    private let loader: DataLoaderType

    init(
        loader: Loader
    ) {
        self.loader = BatchDataLoader(
            loaders: [
                loader.locations,
                loader.city
            ]
        )
        super.init(triggers: [])
    }

    override func execute(completion: DataLoaderCompletion?) {
        loader.load(completion: completion)
    }
}

extension DeliveryDataLoader {
    struct Loader {
        let locations: DeliveryLocationsLoaderType
        let city: DeliveryCityLoaderType
    }
}
