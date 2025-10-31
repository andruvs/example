import API

class DeliveryCityFetcher: DeliveryCityFetcherType {
    private let apiFetcher: APIFetcherType
    private let parser: DeliveryCityParserType

    init(
        apiFetcher: APIFetcherType,
        parser: DeliveryCityParserType
    ) {
        self.apiFetcher = apiFetcher
        self.parser = parser
    }

    func fetch(
        cityId: Int,
        completion: ((Result<DeliveryCityItem, Error>) -> Void)?
    ) {
        let endpoint = API.Location.Delivery.fetchCity(
            cityId: cityId
        )
        apiFetcher.request(endpoint) { [weak self] result in
            switch result {
            case .success(let json):
                let city = try? self?.parser.parse(json)
                if let city {
                    completion?(.success(city))
                } else {
                    completion?(.failure(APIResponseError.unknown))
                }
            case .failure(let error):
                completion?(.failure(error))
            }
        }
    }
}
