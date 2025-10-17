import SwiftUI

struct PredictionRowView: View {
    let prediction: ItemPrediction

    private var depletionText: String {
        if let formatted = prediction.formattedDepletionDate {
            return formatted
        }
        return "Soon"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(prediction.itemText)
                    .font(.headline)
                Spacer()
                Text(prediction.formattedConfidence)
                    .font(.subheadline)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1), in: Capsule())
            }

            HStack(spacing: 6) {
                Image(systemName: "clock.arrow.circlepath")
                    .foregroundStyle(.secondary)
                Text("Likely needed by \(depletionText)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text(prediction.rationale)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    List {
        PredictionRowView(prediction: PreviewData.samplePredictions.first!)
    }
}

