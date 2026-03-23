// Models/Attraction.swift

import Foundation

struct Attraction: Identifiable, Codable, Hashable {
    let id: String          // Disney entity ID
    let name: String
    let parkId: String

    // Populated from availability response
    var waitMinutes: Int?
    var isOpen: Bool = true
}

// Subset of popular LL-eligible attractions per park.
// Add/remove based on what you capture from the API.
extension Attraction {
    static let magicKingdom: [Attraction] = [
        Attraction(id: "80010208", name: "Space Mountain", parkId: Park.magicKingdom.rawValue),
        Attraction(id: "80010177", name: "Seven Dwarfs Mine Train", parkId: Park.magicKingdom.rawValue),
        Attraction(id: "80010110", name: "TRON Lightcycle / Run", parkId: Park.magicKingdom.rawValue),
        Attraction(id: "80010189", name: "Big Thunder Mountain Railroad", parkId: Park.magicKingdom.rawValue),
        Attraction(id: "80010190", name: "Haunted Mansion", parkId: Park.magicKingdom.rawValue),
    ]

    static let epcot: [Attraction] = [
        Attraction(id: "80010114", name: "Guardians of the Galaxy: Cosmic Rewind", parkId: Park.epcot.rawValue),
        Attraction(id: "80010115", name: "Test Track", parkId: Park.epcot.rawValue),
        Attraction(id: "80010116", name: "Remy's Ratatouille Adventure", parkId: Park.epcot.rawValue),
        Attraction(id: "80010117", name: "Frozen Ever After", parkId: Park.epcot.rawValue),
    ]

    static let hollywoodStudios: [Attraction] = [
        Attraction(id: "80010120", name: "Star Wars: Rise of the Resistance", parkId: Park.hollywoodStudios.rawValue),
        Attraction(id: "80010121", name: "Mickey & Minnie's Runaway Railway", parkId: Park.hollywoodStudios.rawValue),
        Attraction(id: "80010122", name: "Slinky Dog Dash", parkId: Park.hollywoodStudios.rawValue),
    ]

    static let animalKingdom: [Attraction] = [
        Attraction(id: "80010130", name: "Avatar Flight of Passage", parkId: Park.animalKingdom.rawValue),
        Attraction(id: "80010131", name: "Na'vi River Journey", parkId: Park.animalKingdom.rawValue),
        Attraction(id: "80010132", name: "Expedition Everest", parkId: Park.animalKingdom.rawValue),
    ]

    static func attractions(for park: Park) -> [Attraction] {
        switch park {
        case .magicKingdom:      return magicKingdom
        case .epcot:             return epcot
        case .hollywoodStudios:  return hollywoodStudios
        case .animalKingdom:     return animalKingdom
        }
    }
}
