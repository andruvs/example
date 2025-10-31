import DI
import Coordinator
import SessionInterface
import Hooks
import API
import GeoInterface

final class DeliveryContainer: DIContainer {
    init(
        parent: DIContainer,
        callerCoordinator: AnyCoordinatorType?
    ) {
        super.init(parent: parent) {

            // MARK: - Storage

            Service { _ in
                DeliveryLocationsStorage() as DeliveryLocationsStorageType
            }
            .alias(DeliveryLocationsStorageReaderType.self)
            .alias(DeliveryLocationsStorageWriterType.self)
            .lifetime(.container)

            Service { _ in
                DeliveryCityStorage() as DeliveryCityStorageType
            }
            .alias(DeliveryCityStorageReaderType.self)
            .alias(DeliveryCityStorageWriterType.self)
            .lifetime(.container)

            // MARK: - Parser

            Service { resolver in
                DeliveryLocationParser(
                    coordinateParser: resolver.resolve(CoordinateParserType.self)
                ) as DeliveryLocationParserType
            }
            .lifetime(.container)

            Service { resolver in
                DeliveryCityParser(
                    coordinateParser: resolver.resolve(CoordinateParserType.self)
                ) as DeliveryCityParserType
            }
            .lifetime(.container)

            // MARK: - Fetcher

            Service { resolver in
                DeliveryLocationsFetcher(
                    apiFetcher: resolver.resolve(APIFetcherType.self),
                    parser: resolver.resolve(DeliveryLocationParserType.self)
                ) as DeliveryLocationsFetcherType
            }
            .lifetime(.container)

            Service { resolver in
                DeliveryCityFetcher(
                    apiFetcher: resolver.resolve(APIFetcherType.self),
                    parser: resolver.resolve(DeliveryCityParserType.self)
                ) as DeliveryCityFetcherType
            }
            .lifetime(.container)

            // MARK: - Loader

            Service { resolver in
                DeliveryLocationsLoader(
                    fetcher: resolver.resolve(DeliveryLocationsFetcherType.self),
                    storage: .init(
                        locations: resolver.resolve(DeliveryLocationsStorageType.self),
                        city: resolver.resolve(SessionCityStorageReaderType.self)
                    ),
                    triggers: [
                        CityChangeTrigger(
                            hooksManager: resolver.resolve(HooksManagerType.self)
                        )
                    ]
                ) as DeliveryLocationsLoaderType
            }
            .lifetime(.container)

            Service { resolver in
                DeliveryCityLoader(
                    fetcher: resolver.resolve(DeliveryCityFetcherType.self),
                    storage: .init(
                        city: resolver.resolve(DeliveryCityStorageType.self),
                        session: resolver.resolve(SessionCityStorageReaderType.self)
                    ),
                    triggers: [
                        CityChangeTrigger(
                            hooksManager: resolver.resolve(HooksManagerType.self)
                        )
                    ]
                ) as DeliveryCityLoaderType
            }
            .lifetime(.container)

            Service { resolver in
                DeliveryDataLoader(
                    loader: .init(
                        locations: resolver.resolve(DeliveryLocationsLoaderType.self),
                        city: resolver.resolve(DeliveryCityLoaderType.self)
                    )
                ) as DeliveryDataLoaderType
            }
            .lifetime(.container)

            // MARK: - Sender

            Service { resolver in
                DeliveryRemoveSender(
                    apiFetcher: resolver.resolve(APIFetcherType.self)
                ) as DeliveryRemoveSenderType
            }
            .lifetime(.container)

            Service { resolver in
                DeliveryAddressSender(
                    apiFetcher: resolver.resolve(APIFetcherType.self)
                ) as DeliveryAddressSenderType
            }
            .lifetime(.container)

            // MARK: - Manager

            Service { [weak callerCoordinator] _ in
                DateTimeManager(
                    container: DateTimeManagerContainer(
                        parent: .main
                    ),
                    callerCoordinator: callerCoordinator
                ) as DateTimeManagerType
            }
        }
    }
}
