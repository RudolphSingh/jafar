// Models/Park.swift

import Foundation

enum Park: String, CaseIterable, Identifiable, Codable {
    case magicKingdom    = "80007944"
    case epcot           = "80007838"
    case hollywoodStudios = "80007998"
    case animalKingdom   = "80007823"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .magicKingdom:      return "Magic Kingdom"
        case .epcot:             return "EPCOT"
        case .hollywoodStudios:  return "Hollywood Studios"
        case .animalKingdom:     return "Animal Kingdom"
        }
    }
}
