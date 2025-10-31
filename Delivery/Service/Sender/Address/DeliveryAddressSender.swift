import API

class DeliveryAddressSender: DeliveryAddressSenderType {
    private let apiFetcher: APIFetcherType

    init(
        apiFetcher: APIFetcherType
    ) {
        self.apiFetcher = apiFetcher
    }

    func send(_ data: DeliveryAddressData, completion: ((Error?) -> Void)?) {
        let endpoint = API.Address.sendAddress(
            cityId: data.cityId,
            fiasId: data.fiasId
        )
        self.apiFetcher.request(endpoint) { result in
            switch result {
            case .success(let json):
                completion?(nil)
            case .failure(let error):
                completion?(error)
            }
        }
    }
}
