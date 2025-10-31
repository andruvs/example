import SwiftyJSON

protocol DeliveryCityParserType {
    func parse(_ json: JSON) throws -> DeliveryCityItem
}
