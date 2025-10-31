protocol DeliveryAddressSenderType {
    func send(_ data: DeliveryAddressData, completion: ((Error?) -> Void)?)
}
