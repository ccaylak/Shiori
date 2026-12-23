import Foundation

struct Config {
    private static func secrets() -> [String: Any] {
            let fileName = "secrets"
            let path = Bundle.main.path(forResource: fileName, ofType: "json")!
            let data = try! Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
            return try! JSONSerialization.jsonObject(with: data) as! [String: Any]
        }
    
    static var malKey: String {
        return secrets()["MAL_KEY"] as! String
    }
    
    static var anilistKey: String {
        return secrets()["ANILIST_KEY"] as! String
    }
    
    static var telemetryDeck: String {
        return secrets()["TELEMETRY_DECK"] as! String
    }
    
    static var tenraiKey: String {
        return secrets()["TENRAI_KEY"] as! String
    }
}
