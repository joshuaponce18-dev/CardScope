import ActivityKit

struct CardAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var price: String
        var card: String
    }
    var label: String
}
