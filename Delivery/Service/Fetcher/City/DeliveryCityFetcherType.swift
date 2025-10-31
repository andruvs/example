protocol DeliveryCityFetcherType {
    func fetch(
        cityId: Int,
        completion: ((Result<DeliveryCityItem, Error>) -> Void)?
    )
}
