import SwiftyJSON

protocol DeliveryLocationParserType {
    func parse(_ json: JSON) throws -> DeliveryLocationItem
}
