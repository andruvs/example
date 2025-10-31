protocol DeliveryRemoveSenderType {
    func send(id: Int, completion: ((Error?) -> Void)?)
}
