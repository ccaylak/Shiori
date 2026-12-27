import SwiftUI

struct ExpandableText: View {

    let text: String
    let lineLimit: Int
    let title: String?

    @State private var isTruncated = false
    @State private var isPresented = false

    init(_ text: String, lineLimit: Int, title: String? = nil) {
        self.text = text
        self.lineLimit = lineLimit
        self.title = title
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(text)
                .font(.subheadline)
                .lineLimit(lineLimit)
                .truncationMode(.tail)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    GeometryReader { visible in
                        Text(text)
                            .font(.subheadline)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(
                                width: visible.size.width,
                                alignment: .leading
                            )
                            .background {
                                GeometryReader { full in
                                    Color.clear.preference(
                                        key: TextTruncationKey.self,
                                        value: full.size.height > visible.size.height + 0.5
                                    )
                                }
                            }
                            .hidden()
                            .accessibilityHidden(true)
                    }
                }
                .onPreferenceChange(TextTruncationKey.self) {
                    isTruncated = $0
                }

            if isTruncated {
                Button("Show more") {
                    isPresented = true
                }
                .font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: $isPresented) {
            ScrollView {
                VStack(alignment: .leading) {
                    if let title {
                        Text(title)
                            .font(.headline)
                            .padding(.bottom)
                    }

                    Text(text)
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .scrollIndicators(.automatic)
            .presentationDetents([.large, .medium])
            .presentationBackgroundInteraction(.automatic)
        }
    }
}

private struct TextTruncationKey: PreferenceKey {

    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = nextValue() || value
    }
}
