import RecipiDesign
import RecipiKit
import SwiftUI

/// Look up ingredients only when requested. No generated text is displayed
/// and the model has no tools or write access to the recipe or checklist.
struct StepIngredientSuggestions: View {
    let step: String
    let lines: [String]
    let language: String?
    let scale: Double
    let units: MeasurementPreference
    let isCurrent: Bool
    let showAll: () -> Void

    @State private var expanded = false
    @State private var lastRequest: StepIngredients?
    @State private var modelIDs: [Int] = []
    @State private var searching = false

    var body: some View {
        let request = expanded && isCurrent ? StepIngredients(step: step, ingredients: lines) : nil
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button {
                expanded.toggle()
            } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    Text("Ingredients for this step")
                        .multilineTextAlignment(.leading)
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .accessibilityHidden(true)
                }
                .font(Theme.Fonts.meta.weight(.semibold))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Theme.Colors.accent)
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            .accessibilityIdentifier("cooking.stepIngredients")

            if let request {
                let ids = request == lastRequest ? modelIDs : []
                let indices = request.indices(suggestedIDs: ids)
                if !indices.isEmpty {
                    Text("Suggested matches · full recipe amounts")
                        .font(Theme.Fonts.label)
                        .foregroundStyle(Theme.Colors.textSecondary)
                    ForEach(indices, id: \.self) { index in
                        Text(IngredientParser.parse(lines[index]).display(scaledBy: scale, in: units))
                            .font(Theme.Fonts.body)
                            .foregroundStyle(Theme.Colors.textPrimary)
                    }
                } else if !searching {
                    Text("No clear matches. Check the full list.")
                        .font(Theme.Fonts.meta)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
                if searching {
                    ProgressView("Checking on device…")
                        .controlSize(.small)
                        .font(Theme.Fonts.meta)
                }
                Button(action: showAll) {
                    Text("All ingredients")
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .foregroundStyle(Theme.Colors.accent)
            }
        }
        .task(id: request) {
            searching = false
            guard let request, request != lastRequest else { return }
            let suggestions = await suggest(for: request)
            guard !Task.isCancelled else { return }
            modelIDs = suggestions
            lastRequest = request
            searching = false
        }
    }

    @MainActor
    private func suggest(for request: StepIngredients) async -> [Int] {
        #if DEBUG
        if TestSupport.isActive { return [] }
        #endif
        guard let input = request.modelInput, request.indices().count < lines.count else { return [] }
        searching = true
        // A cancelled request, unavailable model or guardrail leaves direct
        // matches and the full list intact.
        return (try? await StepIngredientModel.suggest(input: input, language: language)) ?? []
    }
}
