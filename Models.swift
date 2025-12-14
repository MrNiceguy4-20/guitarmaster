import SwiftUI

struct Pedal: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var type: String
    var knobValues: [String: Float] = [:]
    var enabled: Bool = true
    var position: CGPoint? = nil   // Add this to track pedalboard position
}

struct Amp: Codable, Hashable {
    var name: String
    var imageName: String
    var knobImageName: String
    var sliderImageName: String?
    var knobValues: [String: Float] = [:]
}

struct SongPreset: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var artist: String
    var amp: Amp
    var pedals: [Pedal]
    var ampKnobPositions: [CGPoint]
    var ampKnobSizes: [CGFloat]
    var pedalsKnobPositions: [[CGPoint]]
    var pedalsKnobSizes: [[CGFloat]]
}
