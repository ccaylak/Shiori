import Foundation

struct Statistics: Decodable {
    private(set) var numItems: Int
    private(set) var numEpisodes: Int
    private(set) var numTimesRewatched: Int
    private(set) var numItemsCompleted: Int
    private(set) var numItemsWatching: Int
    private(set) var numItemsOnHold: Int
    private(set) var numItemsDropped: Int
    private(set) var numItemsPlanToWatch: Int
}

extension Statistics {
    func count(for status: ProgressStatus) -> Int {
        switch status {
        case .anime(.all), .manga(.all):
            return numItems
        case .anime(.completed), .manga(.completed):
            return numItemsCompleted
        case .anime(.watching), .manga(.reading):
            return numItemsWatching
        case .anime(.onHold), .manga(.onHold):
            return numItemsOnHold
        case .anime(.dropped), .manga(.dropped):
            return numItemsDropped
        case .anime(.planToWatch), .manga(.planToRead):
            return numItemsPlanToWatch
        case .notSet:
            return 0
        }
    }
}
