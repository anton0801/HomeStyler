import Foundation
import SwiftUI

// MARK: - Project
struct Project: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var apartmentType: String
    var area: Double
    var startDate: Date
    var budget: Double
    var notes: String
    var progress: Double = 0.0
    var createdAt: Date = Date()

    var roomCount: Int = 0
    var furnitureCount: Int = 0
}

// MARK: - Room
struct Room: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var roomType: RoomType
    var area: Double
    var style: String
    var notes: String = ""
    var createdAt: Date = Date()
}

enum RoomType: String, Codable, CaseIterable {
    case livingRoom = "Living Room"
    case bedroom = "Bedroom"
    case kitchen = "Kitchen"
    case bathroom = "Bathroom"
    case hallway = "Hallway"
    case office = "Office"
    case diningRoom = "Dining Room"
    case other = "Other"

    var icon: String {
        switch self {
        case .livingRoom: return "sofa"
        case .bedroom: return "bed.double"
        case .kitchen: return "fork.knife"
        case .bathroom: return "shower"
        case .hallway: return "door.left.hand.open"
        case .office: return "desktopcomputer"
        case .diningRoom: return "table.furniture"
        case .other: return "square.dashed"
        }
    }
}

// MARK: - FurnitureItem
struct FurnitureItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var roomName: String
    var name: String
    var category: FurnitureCategory
    var width: Double
    var height: Double
    var depth: Double
    var price: Double
    var store: String
    var notes: String
    var isPurchased: Bool = false
    var createdAt: Date = Date()
}

enum FurnitureCategory: String, Codable, CaseIterable {
    case sofa = "Sofa"
    case bed = "Bed"
    case table = "Table"
    case chair = "Chair"
    case wardrobe = "Wardrobe"
    case lighting = "Lighting"
    case decor = "Decor"
    case storage = "Storage"
    case other = "Other"

    var icon: String {
        switch self {
        case .sofa: return "sofa"
        case .bed: return "bed.double"
        case .table: return "table.furniture"
        case .chair: return "chair"
        case .wardrobe: return "cabinet"
        case .lighting: return "lamp.ceiling"
        case .decor: return "sparkles"
        case .storage: return "archivebox"
        case .other: return "square.dashed"
        }
    }

    var color: Color {
        switch self {
        case .sofa: return Color.appTerracotta
        case .bed: return Color.appDustyBlue
        case .table: return Color.appOlive
        case .chair: return Color.appSand
        case .wardrobe: return Color(hex: "A8C5DA")
        case .lighting: return Color.appSand
        case .decor: return Color(hex: "D4A5A5")
        case .storage: return Color.appOlive
        case .other: return Color.secondary
        }
    }
}

// MARK: - ShoppingItem
struct ShoppingItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var roomName: String
    var price: Double
    var store: String
    var isPurchased: Bool = false
    var priority: ShoppingPriority = .medium
    var notes: String = ""
    var createdAt: Date = Date()
}

enum ShoppingPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return Color.appSand
        case .high: return Color.appTerracotta
        }
    }
}

// MARK: - BudgetEntry
struct BudgetEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var category: BudgetCategory
    var amount: Double
    var date: Date = Date()
}

enum BudgetCategory: String, Codable, CaseIterable {
    case furniture = "Furniture"
    case decor = "Decor"
    case lighting = "Lighting"
    case textiles = "Textiles"
    case accessories = "Accessories"
    case renovation = "Renovation"
    case other = "Other"

    var icon: String {
        switch self {
        case .furniture: return "sofa"
        case .decor: return "sparkles"
        case .lighting: return "lamp.ceiling"
        case .textiles: return "square.grid.3x3"
        case .accessories: return "tag"
        case .renovation: return "hammer"
        case .other: return "ellipsis.circle"
        }
    }

    var color: Color {
        switch self {
        case .furniture: return Color.appTerracotta
        case .decor: return Color.appOlive
        case .lighting: return Color.appSand
        case .textiles: return Color.appDustyBlue
        case .accessories: return Color(hex: "D4A5A5")
        case .renovation: return Color(hex: "95A5A6")
        case .other: return Color.secondary
        }
    }
}

// MARK: - MeasurementEntry
struct MeasurementEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var roomName: String
    var name: String
    var width: Double
    var height: Double
    var depth: Double
    var unit: String = "m"
    var notes: String = ""
    var createdAt: Date = Date()
}

// MARK: - NoteEntry
struct NoteEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var title: String
    var content: String
    var category: NoteCategory = .general
    var date: Date = Date()
    var isPinned: Bool = false
}

enum NoteCategory: String, Codable, CaseIterable {
    case general = "General"
    case colors = "Colors"
    case materials = "Materials"
    case lighting = "Lighting"
    case furniture = "Furniture"
    case budget = "Budget"

    var icon: String {
        switch self {
        case .general: return "note.text"
        case .colors: return "paintpalette"
        case .materials: return "square.3.layers.3d"
        case .lighting: return "lamp.ceiling"
        case .furniture: return "sofa"
        case .budget: return "dollarsign.circle"
        }
    }

    var color: Color {
        switch self {
        case .general: return Color.appOlive
        case .colors: return Color.appTerracotta
        case .materials: return Color.appSand
        case .lighting: return Color(hex: "E9C46A")
        case .furniture: return Color.appDustyBlue
        case .budget: return Color(hex: "8F9779")
        }
    }
}

// MARK: - Idea
struct Idea: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var title: String
    var description: String
    var tags: [String] = []
    var style: DesignStyle = .modern
    var date: Date = Date()
    var isFavorite: Bool = false
}

enum DesignStyle: String, Codable, CaseIterable {
    case modern = "Modern"
    case scandinavian = "Scandinavian"
    case minimal = "Minimal"
    case loft = "Loft"
    case classic = "Classic"
    case boho = "Boho"
    case industrial = "Industrial"

    var icon: String {
        switch self {
        case .modern: return "square.3.layers.3d"
        case .scandinavian: return "snowflake"
        case .minimal: return "minus.square"
        case .loft: return "building.2"
        case .classic: return "crown"
        case .boho: return "leaf"
        case .industrial: return "wrench.and.screwdriver"
        }
    }

    var color: Color {
        switch self {
        case .modern: return Color.appDustyBlue
        case .scandinavian: return Color(hex: "A8C5DA")
        case .minimal: return Color.secondary
        case .loft: return Color(hex: "95A5A6")
        case .classic: return Color.appSand
        case .boho: return Color.appTerracotta
        case .industrial: return Color(hex: "7F8C8D")
        }
    }
}

// MARK: - StyleBoard
struct StyleBoard: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var style: DesignStyle
    var description: String
    var colors: [String] = []
    var notes: String = ""
    var createdAt: Date = Date()
}

// MARK: - LayoutItem
struct LayoutItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var roomId: UUID
    var type: LayoutItemType
    var x: Double
    var y: Double
    var itemWidth: Double = 80
    var itemHeight: Double = 80
    var rotation: Double = 0
    var label: String = ""
}

enum LayoutItemType: String, Codable, CaseIterable {
    case sofa = "Sofa"
    case bed = "Bed"
    case table = "Table"
    case chair = "Chair"
    case wardrobe = "Wardrobe"
    case lamp = "Lamp"
    case desk = "Desk"
    case tv = "TV"

    var icon: String {
        switch self {
        case .sofa: return "sofa"
        case .bed: return "bed.double"
        case .table: return "table.furniture"
        case .chair: return "chair"
        case .wardrobe: return "cabinet"
        case .lamp: return "lamp.ceiling"
        case .desk: return "desktopcomputer"
        case .tv: return "tv"
        }
    }

    var defaultW: Double { return 80 }
    var defaultH: Double { return 80 }
}

// MARK: - PhotoItem
struct PhotoItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var projectId: UUID
    var roomName: String
    var category: PhotoCategory
    var caption: String = ""
    var date: Date = Date()
    var imageData: Data?
}

enum PhotoCategory: String, Codable, CaseIterable {
    case before = "Before"
    case designIdeas = "Design Ideas"
    case after = "After"
    case inspiration = "Inspiration"

    var icon: String {
        switch self {
        case .before: return "camera"
        case .designIdeas: return "lightbulb"
        case .after: return "checkmark.circle"
        case .inspiration: return "star"
        }
    }
}
