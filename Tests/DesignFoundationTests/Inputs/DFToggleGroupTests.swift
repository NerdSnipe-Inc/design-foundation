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
