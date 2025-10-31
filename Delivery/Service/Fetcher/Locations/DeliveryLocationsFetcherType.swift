protocol DeliveryLocationsFetcherType {
    func fetch(
        cityId: Int,
        completion: ((Result<[DeliveryLocationItem], Error>) -> Void)?
    )
}
