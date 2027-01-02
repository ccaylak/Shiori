import SwiftUI

struct StatisticsView: View {
    
    let score: Double
    let rank: Int
    let popularity: Int
    let users: Int
    
    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            HStack(alignment: .top, spacing: 0) {
                if score != 0.0 {
                    VStack(spacing: 4) {
                        Image(systemName: "star")
                            .font(.body)
                            .foregroundStyle(.yellow)
                            .frame(height: 24)

                        Text(verbatim: score.formatted())
                            .font(.body.weight(.medium))
                            .foregroundStyle(.primary)
                            .frame(height: 24)

                        Text("Score")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                if rank != 0 {
                    VStack(spacing: 4) {
                        Image(systemName: "number")
                            .font(.body)
                            .foregroundStyle(.indigo)
                            .frame(height: 24)

                        Text(rank, format: .number)
                            .font(.body.weight(.medium))
                            .foregroundStyle(.primary)
                            .frame(height: 24)

                        Text("Rank")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                VStack(spacing: 4) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.body)
                        .foregroundStyle(.blue)
                        .frame(height: 24)

                    Text(popularity, format: .number)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                        .frame(height: 24)

                    Text("Popularity")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }

            if users != 0 {
                Divider()
                    .padding(.horizontal, 12)

                Text("Score based on \(users, format: .number.notation(.compactName).precision(.fractionLength(0...2))) user ratings")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    private func statSection(icon: String, label: LocalizedStringResource, value: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.subheadline)
            Text(label)
                .font(.caption)
            Text(value)
                .font(.body)
        }
    }
}
