import API

class DeliveryLocationsFetcher: DeliveryLocationsFetcherType {
    private let apiFetcher: APIFetcherType
    private let parser: DeliveryLocationParserType

    init(
        apiFetcher: APIFetcherType,
        parser: DeliveryLocationParserType
    ) {
        self.apiFetcher = apiFetcher
        self.parser = parser
    }

    func fetch(
        cityId: Int,
        completion: ((Result<[DeliveryLocationItem], Error>) -> Void)?
    ) {
        let endpoint = API.Location.Delivery.fetchLocations(
            cityId: cityId
        )
        apiFetcher.request(endpoint) { [weak self] result in
            switch result {
            case .success(let json):
                let locations = json.arrayValue.compactMap {
                    try? self?.parser.parse($0)
                }
                completion?(.success(locations))
            case .failure(let error):
                completion?(.failure(error))
            }
        }
    }
}
