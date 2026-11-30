import SwiftUI

private struct DFToggleGroupPreview: View {
    @State private var selection: Set<String> = ["swift"]

    var body: some View {
        DFToggleGroup(
            options: [
                DFToggleGroupOption(id: "swift", label: "Swift"),
                DFToggleGroupOption(id: "kotlin", label: "Kotlin"),
                DFToggleGroupOption(id: "python", label: "Python"),
                DFToggleGroupOption(id: "rust", label: "Rust"),
                DFToggleGroupOption(id: "typescript", label: "TypeScript")
            ],
            selection: $selection
        )
        .padding()
    }
}

#Preview("DFToggleGroup") {
    DFToggleGroupPreview()
}
