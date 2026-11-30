import Testing
import SwiftUI
@testable import DesignFoundation

@Suite("DFToggleGroupOption")
struct DFToggleGroupOptionTests {
    @Test("stores id and label")
    func storesFields() {
        let option = DFToggleGroupOption(id: "swift", label: "Swift")
        #expect(option.id == "swift")
        #expect(option.label == "Swift")
    }
}

@Suite("DFToggleGroup")
struct DFToggleGroupTests {
    @Test("toggling an unselected option selects it")
    @MainActor
    func toggleSelects() {
        var selected = Set<String>()
        let binding = Binding<Set<String>>(get: { selected }, set: { selected = $0 })
        let options = [DFToggleGroupOption(id: "swift", label: "Swift"), DFToggleGroupOption(id: "kotlin", label: "Kotlin")]
        let group = DFToggleGroup(options: options, selection: binding)
        group.toggle(optionID: "swift")
        #expect(selected == ["swift"])
    }

    @Test("toggling an already-selected option deselects it")
    @MainActor
    func toggleDeselects() {
        var selected: Set<String> = ["swift"]
        let binding = Binding<Set<String>>(get: { selected }, set: { selected = $0 })
        let options = [DFToggleGroupOption(id: "swift", label: "Swift")]
        let group = DFToggleGroup(options: options, selection: binding)
        group.toggle(optionID: "swift")
        #expect(selected.isEmpty)
    }

    @Test("toggling an id absent from options still inserts it")
    @MainActor
    func toggleUnknownID() {
        var selected = Set<String>()
        let binding = Binding<Set<String>>(get: { selected }, set: { selected = $0 })
        let group = DFToggleGroup(options: [], selection: binding)
        group.toggle(optionID: "ghost")
        #expect(selected == ["ghost"])
    }

    @Test("empty options array builds without crashing")
    @MainActor
    func emptyOptionsBuilds() {
        let binding = Binding<Set<String>>(get: { [] }, set: { _ in })
        let group = DFToggleGroup(options: [], selection: binding)
        _ = group.body
    }
}

@Suite("DFFlowLayoutMath")
struct DFFlowLayoutMathTests {
    @Test("empty widths produce no rows")
    func emptyWidths() {
        #expect(DFFlowLayoutMath.rowBreaks(widths: [], maxWidth: 100, spacing: 8) == [])
    }

    @Test("a single item is its own row")
    func singleItem() {
        #expect(DFFlowLayoutMath.rowBreaks(widths: [50], maxWidth: 100, spacing: 8) == [0..<1])
    }

    @Test("two items that exactly fit share a row")
    func exactFitSharesRow() {
        // 40 + 8 (spacing) + 52 == 100 == maxWidth
        #expect(DFFlowLayoutMath.rowBreaks(widths: [40, 52], maxWidth: 100, spacing: 8) == [0..<2])
    }

    @Test("one unit over maxWidth wraps to a new row")
    func overflowByOneWraps() {
        // 40 + 8 (spacing) + 53 == 101 > 100
        #expect(DFFlowLayoutMath.rowBreaks(widths: [40, 53], maxWidth: 100, spacing: 8) == [0..<1, 1..<2])
    }

    @Test("an item wider than maxWidth still gets its own row, never dropped")
    func oversizedItemGetsOwnRow() {
        #expect(DFFlowLayoutMath.rowBreaks(widths: [150, 10], maxWidth: 100, spacing: 8) == [0..<1, 1..<2])
    }

    @Test("four items wrap into two rows of two")
    func multipleRows() {
        #expect(DFFlowLayoutMath.rowBreaks(widths: [30, 30, 30, 30], maxWidth: 70, spacing: 8) == [0..<2, 2..<4])
    }
}
