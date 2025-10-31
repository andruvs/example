import API

class DeliveryRemoveSender: DeliveryRemoveSenderType {
    private let apiFetcher: APIFetcherType

    init(
        apiFetcher: APIFetcherType
    ) {
        self.apiFetcher = apiFetcher
    }

    func send(id: Int, completion: ((Error?) -> Void)?) {
        let endpoint = API.Location.Delivery.remove(
            id: id
        )
        self.apiFetcher.request(endpoint) { result in
            switch result {
            case .success:
                completion?(nil)
            case .failure(let error):
                completion?(error)
            }
        }
    }
}
