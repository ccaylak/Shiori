import SwiftUI

struct RepeatStatusLabel: View {

    let isRepeating: Bool
    let count: Int
    let type: MediaType

    private var isManga: Bool {
        if case .manga = type {
            return true
        }
        return false
    }
    
    private var title: LocalizedStringKey {
        if isRepeating {
            if count > 0 {
                return isManga ? "Rereading (\(count))" : "Rewatching (\(count))"
            }

            return isManga ? "Rereading" : "Rewatching"
        }

        return isManga ? "\(count) Rereads" : "\(count) Rewatches"
    }

    var body: some View {
        if isRepeating || count > 0 {
            HStack(spacing: 4) {
                Image(systemName: "arrow.trianglehead.2.clockwise.rotate.90")

                Text(title)
            }
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(isRepeating ? Color.accentColor : Color.secondary)
        }
    }
}
