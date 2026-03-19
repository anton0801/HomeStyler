import Foundation
import SwiftUI

class AppViewModel: ObservableObject {
    // MARK: - Published Data
    @Published var projects: [Project] = []
    @Published var rooms: [Room] = []
    @Published var furnitureItems: [FurnitureItem] = []
    @Published var shoppingItems: [ShoppingItem] = []
    @Published var budgetEntries: [BudgetEntry] = []
    @Published var measurements: [MeasurementEntry] = []
    @Published var notes: [NoteEntry] = []
    @Published var ideas: [Idea] = []
    @Published var styleBoards: [StyleBoard] = []
    @Published var layoutItems: [LayoutItem] = []
    @Published var photos: [PhotoItem] = []

    @Published var selectedProjectId: UUID?

    // MARK: - Computed
    var selectedProject: Project? {
        projects.first { $0.id == selectedProjectId }
    }

    func rooms(for projectId: UUID) -> [Room] {
        rooms.filter { $0.projectId == projectId }
    }

    func furniture(for projectId: UUID) -> [FurnitureItem] {
        furnitureItems.filter { $0.projectId == projectId }
    }

    func shopping(for projectId: UUID) -> [ShoppingItem] {
        shoppingItems.filter { $0.projectId == projectId }
    }

    func budget(for projectId: UUID) -> [BudgetEntry] {
        budgetEntries.filter { $0.projectId == projectId }
    }

    func measurements(for projectId: UUID) -> [MeasurementEntry] {
        measurements.filter { $0.projectId == projectId }
    }

    func notes(for projectId: UUID) -> [NoteEntry] {
        notes.filter { $0.projectId == projectId }
    }

    func ideas(for projectId: UUID) -> [Idea] {
        ideas.filter { $0.projectId == projectId }
    }

    func styleBoards(for projectId: UUID) -> [StyleBoard] {
        styleBoards.filter { $0.projectId == projectId }
    }

    func photos(for projectId: UUID) -> [PhotoItem] {
        photos.filter { $0.projectId == projectId }
    }

    func layoutItems(for roomId: UUID) -> [LayoutItem] {
        layoutItems.filter { $0.roomId == roomId }
    }

    func totalSpent(for projectId: UUID) -> Double {
        budget(for: projectId).reduce(0) { $0 + $1.amount }
    }

    func budgetRemaining(for projectId: UUID) -> Double {
        guard let project = projects.first(where: { $0.id == projectId }) else { return 0 }
        return project.budget - totalSpent(for: projectId)
    }

    // MARK: - Init
    init() {
        loadAllData()
        if selectedProjectId == nil {
            if let firstId = projects.first?.id {
                selectedProjectId = firstId
            } else {
                seedSampleData()
            }
        }
    }

    // MARK: - Project CRUD
    func addProject(_ project: Project) {
        var p = project
        p.id = UUID()
        projects.append(p)
        if selectedProjectId == nil { selectedProjectId = p.id }
        updateProjectCounts(p.id)
        saveProjects()
    }

    func updateProject(_ project: Project) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx] = project
            saveProjects()
        }
    }

    func deleteProject(_ project: Project) {
        projects.removeAll { $0.id == project.id }
        rooms.removeAll { $0.projectId == project.id }
        furnitureItems.removeAll { $0.projectId == project.id }
        shoppingItems.removeAll { $0.projectId == project.id }
        budgetEntries.removeAll { $0.projectId == project.id }
        measurements.removeAll { $0.projectId == project.id }
        notes.removeAll { $0.projectId == project.id }
        ideas.removeAll { $0.projectId == project.id }
        styleBoards.removeAll { $0.projectId == project.id }
        photos.removeAll { $0.projectId == project.id }
        if selectedProjectId == project.id {
            selectedProjectId = projects.first?.id
        }
        saveAllData()
    }

    // MARK: - Room CRUD
    func addRoom(_ room: Room) {
        var r = room
        r.id = UUID()
        rooms.append(r)
        updateProjectCounts(r.projectId)
        saveRooms()
    }

    func updateRoom(_ room: Room) {
        if let idx = rooms.firstIndex(where: { $0.id == room.id }) {
            rooms[idx] = room
            saveRooms()
        }
    }

    func deleteRoom(_ room: Room) {
        rooms.removeAll { $0.id == room.id }
        layoutItems.removeAll { $0.roomId == room.id }
        updateProjectCounts(room.projectId)
        saveRooms()
        saveLayoutItems()
    }

    // MARK: - Furniture CRUD
    func addFurniture(_ item: FurnitureItem) {
        var f = item
        f.id = UUID()
        furnitureItems.append(f)
        updateProjectCounts(f.projectId)
        saveFurniture()
    }

    func updateFurniture(_ item: FurnitureItem) {
        if let idx = furnitureItems.firstIndex(where: { $0.id == item.id }) {
            furnitureItems[idx] = item
            saveFurniture()
        }
    }

    func deleteFurniture(_ item: FurnitureItem) {
        furnitureItems.removeAll { $0.id == item.id }
        updateProjectCounts(item.projectId)
        saveFurniture()
    }

    func toggleFurniturePurchased(_ item: FurnitureItem) {
        if let idx = furnitureItems.firstIndex(where: { $0.id == item.id }) {
            furnitureItems[idx].isPurchased.toggle()
            saveFurniture()
        }
    }

    // MARK: - Shopping CRUD
    func addShoppingItem(_ item: ShoppingItem) {
        var s = item
        s.id = UUID()
        shoppingItems.append(s)
        saveShopping()
    }

    func updateShoppingItem(_ item: ShoppingItem) {
        if let idx = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            shoppingItems[idx] = item
            saveShopping()
        }
    }

    func deleteShoppingItem(_ item: ShoppingItem) {
        shoppingItems.removeAll { $0.id == item.id }
        saveShopping()
    }

    func toggleShoppingPurchased(_ item: ShoppingItem) {
        if let idx = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            shoppingItems[idx].isPurchased.toggle()
            saveShopping()
        }
    }

    // MARK: - Budget CRUD
    func addBudgetEntry(_ entry: BudgetEntry) {
        var e = entry
        e.id = UUID()
        budgetEntries.append(e)
        saveBudget()
    }

    func updateBudgetEntry(_ entry: BudgetEntry) {
        if let idx = budgetEntries.firstIndex(where: { $0.id == entry.id }) {
            budgetEntries[idx] = entry
            saveBudget()
        }
    }

    func deleteBudgetEntry(_ entry: BudgetEntry) {
        budgetEntries.removeAll { $0.id == entry.id }
        saveBudget()
    }

    // MARK: - Measurement CRUD
    func addMeasurement(_ m: MeasurementEntry) {
        var entry = m
        entry.id = UUID()
        measurements.append(entry)
        saveMeasurements()
    }

    func updateMeasurement(_ m: MeasurementEntry) {
        if let idx = measurements.firstIndex(where: { $0.id == m.id }) {
            measurements[idx] = m
            saveMeasurements()
        }
    }

    func deleteMeasurement(_ m: MeasurementEntry) {
        measurements.removeAll { $0.id == m.id }
        saveMeasurements()
    }

    // MARK: - Note CRUD
    func addNote(_ note: NoteEntry) {
        var n = note
        n.id = UUID()
        notes.append(n)
        saveNotes()
    }

    func updateNote(_ note: NoteEntry) {
        if let idx = notes.firstIndex(where: { $0.id == note.id }) {
            notes[idx] = note
            saveNotes()
        }
    }

    func deleteNote(_ note: NoteEntry) {
        notes.removeAll { $0.id == note.id }
        saveNotes()
    }

    func toggleNotePinned(_ note: NoteEntry) {
        if let idx = notes.firstIndex(where: { $0.id == note.id }) {
            notes[idx].isPinned.toggle()
            saveNotes()
        }
    }

    // MARK: - Idea CRUD
    func addIdea(_ idea: Idea) {
        var i = idea
        i.id = UUID()
        ideas.append(i)
        saveIdeas()
    }

    func updateIdea(_ idea: Idea) {
        if let idx = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[idx] = idea
            saveIdeas()
        }
    }

    func deleteIdea(_ idea: Idea) {
        ideas.removeAll { $0.id == idea.id }
        saveIdeas()
    }

    func toggleIdeaFavorite(_ idea: Idea) {
        if let idx = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[idx].isFavorite.toggle()
            saveIdeas()
        }
    }

    // MARK: - StyleBoard CRUD
    func addStyleBoard(_ board: StyleBoard) {
        var b = board
        b.id = UUID()
        styleBoards.append(b)
        saveStyleBoards()
    }

    func updateStyleBoard(_ board: StyleBoard) {
        if let idx = styleBoards.firstIndex(where: { $0.id == board.id }) {
            styleBoards[idx] = board
            saveStyleBoards()
        }
    }

    func deleteStyleBoard(_ board: StyleBoard) {
        styleBoards.removeAll { $0.id == board.id }
        saveStyleBoards()
    }

    // MARK: - Layout CRUD
    func addLayoutItem(_ item: LayoutItem) {
        var li = item
        li.id = UUID()
        layoutItems.append(li)
        saveLayoutItems()
    }

    func updateLayoutItem(_ item: LayoutItem) {
        if let idx = layoutItems.firstIndex(where: { $0.id == item.id }) {
            layoutItems[idx] = item
            saveLayoutItems()
        }
    }

    func deleteLayoutItem(_ item: LayoutItem) {
        layoutItems.removeAll { $0.id == item.id }
        saveLayoutItems()
    }

    // MARK: - Photo CRUD
    func addPhoto(_ photo: PhotoItem) {
        var p = photo
        p.id = UUID()
        photos.append(p)
        savePhotos()
    }

    func deletePhoto(_ photo: PhotoItem) {
        photos.removeAll { $0.id == photo.id }
        savePhotos()
    }

    // MARK: - Helpers
    private func updateProjectCounts(_ projectId: UUID) {
        if let idx = projects.firstIndex(where: { $0.id == projectId }) {
            projects[idx].roomCount = rooms.filter { $0.projectId == projectId }.count
            projects[idx].furnitureCount = furnitureItems.filter { $0.projectId == projectId }.count
            let spent = totalSpent(for: projectId)
            let budget = projects[idx].budget
            projects[idx].progress = budget > 0 ? min(spent / budget, 1.0) : 0
            saveProjects()
        }
    }

    // MARK: - Export
    func exportProjectAsText(_ projectId: UUID) -> String {
        guard let project = projects.first(where: { $0.id == projectId }) else { return "" }
        var text = "=== \(project.name) ===\n"
        text += "Type: \(project.apartmentType)\n"
        text += "Area: \(project.area) m²\n"
        text += "Budget: \(project.budget)\n\n"

        let projectRooms = rooms(for: projectId)
        text += "ROOMS (\(projectRooms.count)):\n"
        for room in projectRooms {
            text += "- \(room.name): \(room.area) m², style: \(room.style)\n"
        }

        let projectFurniture = furniture(for: projectId)
        text += "\nFURNITURE (\(projectFurniture.count)):\n"
        for item in projectFurniture {
            text += "- \(item.name) [\(item.category.rawValue)]: \(item.price)\n"
        }

        text += "\nTOTAL SPENT: \(totalSpent(for: projectId))\n"
        return text
    }

    // MARK: - Persistence Keys
    private enum Keys {
        static let projects = "hs_projects"
        static let rooms = "hs_rooms"
        static let furniture = "hs_furniture"
        static let shopping = "hs_shopping"
        static let budget = "hs_budget"
        static let measurements = "hs_measurements"
        static let notes = "hs_notes"
        static let ideas = "hs_ideas"
        static let styleBoards = "hs_styleBoards"
        static let layoutItems = "hs_layoutItems"
        static let photos = "hs_photos"
        static let selectedProjectId = "hs_selectedProjectId"
    }

    // MARK: - Save
    private func save<T: Codable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load<T: Codable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    func saveProjects() { save(projects, key: Keys.projects) }
    func saveRooms() { save(rooms, key: Keys.rooms) }
    func saveFurniture() { save(furnitureItems, key: Keys.furniture) }
    func saveShopping() { save(shoppingItems, key: Keys.shopping) }
    func saveBudget() { save(budgetEntries, key: Keys.budget) }
    func saveMeasurements() { save(measurements, key: Keys.measurements) }
    func saveNotes() { save(notes, key: Keys.notes) }
    func saveIdeas() { save(ideas, key: Keys.ideas) }
    func saveStyleBoards() { save(styleBoards, key: Keys.styleBoards) }
    func saveLayoutItems() { save(layoutItems, key: Keys.layoutItems) }
    func savePhotos() { save(photos, key: Keys.photos) }

    func saveAllData() {
        saveProjects()
        saveRooms()
        saveFurniture()
        saveShopping()
        saveBudget()
        saveMeasurements()
        saveNotes()
        saveIdeas()
        saveStyleBoards()
        saveLayoutItems()
        savePhotos()
    }

    private func loadAllData() {
        projects = load([Project].self, key: Keys.projects) ?? []
        rooms = load([Room].self, key: Keys.rooms) ?? []
        furnitureItems = load([FurnitureItem].self, key: Keys.furniture) ?? []
        shoppingItems = load([ShoppingItem].self, key: Keys.shopping) ?? []
        budgetEntries = load([BudgetEntry].self, key: Keys.budget) ?? []
        measurements = load([MeasurementEntry].self, key: Keys.measurements) ?? []
        notes = load([NoteEntry].self, key: Keys.notes) ?? []
        ideas = load([Idea].self, key: Keys.ideas) ?? []
        styleBoards = load([StyleBoard].self, key: Keys.styleBoards) ?? []
        layoutItems = load([LayoutItem].self, key: Keys.layoutItems) ?? []
        photos = load([PhotoItem].self, key: Keys.photos) ?? []

        if let idString = UserDefaults.standard.string(forKey: Keys.selectedProjectId),
           let uuid = UUID(uuidString: idString) {
            selectedProjectId = uuid
        }
    }

    func setSelectedProject(_ project: Project) {
        selectedProjectId = project.id
        UserDefaults.standard.set(project.id.uuidString, forKey: Keys.selectedProjectId)
    }

    func clearAllData() {
        projects = []
        rooms = []
        furnitureItems = []
        shoppingItems = []
        budgetEntries = []
        measurements = []
        notes = []
        ideas = []
        styleBoards = []
        layoutItems = []
        photos = []
        selectedProjectId = nil
        let keys = [Keys.projects, Keys.rooms, Keys.furniture, Keys.shopping,
                    Keys.budget, Keys.measurements, Keys.notes, Keys.ideas,
                    Keys.styleBoards, Keys.layoutItems, Keys.photos, Keys.selectedProjectId]
        keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }

    // MARK: - Sample Data
    private func seedSampleData() {
        let projectId = UUID()
        let sampleProject = Project(
            id: projectId,
            name: "My Apartment",
            apartmentType: "2-Bedroom",
            area: 75,
            startDate: Date(),
            budget: 15000,
            notes: "Full renovation project",
            progress: 0.3,
            roomCount: 3,
            furnitureCount: 4
        )
        projects.append(sampleProject)
        selectedProjectId = projectId

        let livingRoomId = UUID()
        let bedroomId = UUID()

        rooms.append(Room(id: livingRoomId, projectId: projectId, name: "Living Room",
                         roomType: .livingRoom, area: 28, style: "Modern", notes: "Main gathering space"))
        rooms.append(Room(id: bedroomId, projectId: projectId, name: "Bedroom",
                         roomType: .bedroom, area: 18, style: "Scandinavian", notes: "Master bedroom"))
        rooms.append(Room(id: UUID(), projectId: projectId, name: "Kitchen",
                         roomType: .kitchen, area: 14, style: "Minimal", notes: "Open plan kitchen"))

        furnitureItems.append(FurnitureItem(id: UUID(), projectId: projectId, roomName: "Living Room",
                                            name: "Corner Sofa", category: .sofa,
                                            width: 260, height: 85, depth: 160, price: 1200,
                                            store: "IKEA", notes: "Light grey fabric"))
        furnitureItems.append(FurnitureItem(id: UUID(), projectId: projectId, roomName: "Bedroom",
                                            name: "King Bed", category: .bed,
                                            width: 200, height: 50, depth: 180, price: 800,
                                            store: "HAY", notes: "Oak frame"))
        furnitureItems.append(FurnitureItem(id: UUID(), projectId: projectId, roomName: "Living Room",
                                            name: "Coffee Table", category: .table,
                                            width: 120, height: 45, depth: 60, price: 350,
                                            store: "West Elm", notes: "Marble top"))
        furnitureItems.append(FurnitureItem(id: UUID(), projectId: projectId, roomName: "Living Room",
                                            name: "Floor Lamp", category: .lighting,
                                            width: 30, height: 160, depth: 30, price: 220,
                                            store: "Muuto", notes: "Brass finish"))

        shoppingItems.append(ShoppingItem(id: UUID(), projectId: projectId, name: "Curtains",
                                          roomName: "Living Room", price: 180, store: "H&M Home",
                                          priority: .high))
        shoppingItems.append(ShoppingItem(id: UUID(), projectId: projectId, name: "Area Rug",
                                          roomName: "Living Room", price: 450, store: "IKEA",
                                          priority: .medium))
        shoppingItems.append(ShoppingItem(id: UUID(), projectId: projectId, name: "Bedside Tables",
                                          roomName: "Bedroom", price: 320, store: "Article",
                                          priority: .medium))

        budgetEntries.append(BudgetEntry(id: UUID(), projectId: projectId, name: "Corner Sofa",
                                         category: .furniture, amount: 1200, date: Date()))
        budgetEntries.append(BudgetEntry(id: UUID(), projectId: projectId, name: "King Bed",
                                         category: .furniture, amount: 800, date: Date()))
        budgetEntries.append(BudgetEntry(id: UUID(), projectId: projectId, name: "Wall Paint",
                                         category: .renovation, amount: 340, date: Date()))
        budgetEntries.append(BudgetEntry(id: UUID(), projectId: projectId, name: "Pendant Light",
                                         category: .lighting, amount: 185, date: Date()))

        measurements.append(MeasurementEntry(id: UUID(), projectId: projectId, roomName: "Living Room",
                                             name: "Main wall length", width: 5.4, height: 2.7, depth: 0, unit: "m"))
        measurements.append(MeasurementEntry(id: UUID(), projectId: projectId, roomName: "Bedroom",
                                             name: "Window width", width: 1.2, height: 1.5, depth: 0, unit: "m"))

        notes.append(NoteEntry(id: UUID(), projectId: projectId, title: "Wall Colors",
                               content: "Living room: warm white or sage green\nBedroom: dusty blue or terracotta",
                               category: .colors, isPinned: true))
        notes.append(NoteEntry(id: UUID(), projectId: projectId, title: "Lighting Plan",
                               content: "Install dimmable LED strips behind TV.\nFloor lamp near reading chair.",
                               category: .lighting))

        ideas.append(Idea(id: UUID(), projectId: projectId, title: "Gallery Wall",
                         description: "Create a gallery wall in the living room with mixed frames in brass and black.",
                         tags: ["wall", "decor", "art"], style: .modern, isFavorite: true))
        ideas.append(Idea(id: UUID(), projectId: projectId, title: "Indoor Plant Corner",
                         description: "Set up a plant corner near the window with monstera, pothos, and a fiddle leaf fig.",
                         tags: ["plants", "green", "nature"], style: .scandinavian))

        styleBoards.append(StyleBoard(id: UUID(), projectId: projectId, name: "Living Room Mood",
                                      style: .modern, description: "Clean lines, warm tones, natural materials",
                                      colors: ["FFF6ED", "E76F51", "8F9779", "2B2D42", "E9C46A"]))
        styleBoards.append(StyleBoard(id: UUID(), projectId: projectId, name: "Bedroom Serenity",
                                      style: .scandinavian, description: "Calm, cozy, Nordic-inspired",
                                      colors: ["F0F4F8", "6FA3EF", "FFFFFF", "2B2D42", "8F9779"]))

        layoutItems.append(LayoutItem(id: UUID(), roomId: livingRoomId, type: .sofa, x: 50, y: 80,
                                      itemWidth: 140, itemHeight: 70, label: "Sofa"))
        layoutItems.append(LayoutItem(id: UUID(), roomId: livingRoomId, type: .table, x: 80, y: 170,
                                      itemWidth: 80, itemHeight: 50, label: "Coffee Table"))
        layoutItems.append(LayoutItem(id: UUID(), roomId: bedroomId, type: .bed, x: 60, y: 60,
                                      itemWidth: 120, itemHeight: 100, label: "Bed"))

        saveAllData()
        UserDefaults.standard.set(projectId.uuidString, forKey: Keys.selectedProjectId)
    }
}
