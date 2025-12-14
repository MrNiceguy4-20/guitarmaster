import SwiftUI

struct PedalTemplate: Codable, Hashable {
    let type: String
    let imageName: String
    let knobPositions: [CGPoint]
    let knobImageName: String
    let knobSizes: [CGFloat]
    let knobNames: [String]
}

struct PedalLibrary {
    static let templates: [String: PedalTemplate] = [
        "TubeScreamer": PedalTemplate(
            type: "TubeScreamer",
            imageName: "TubeScreamer",
            knobPositions: [CGPoint(x:0.25,y:0.28), CGPoint(x:0.50,y:0.28), CGPoint(x:0.75,y:0.28)],
            knobImageName: "tubescreamer_knob",
            knobSizes: Array(repeating: 0.18, count: 3),
            knobNames: ["Drive", "Tone", "Level"]
        ),
        "BossCE2": PedalTemplate(
            type: "BossCE2",
            imageName: "BossCE2",
            knobPositions: [CGPoint(x:0.37,y:0.28), CGPoint(x:0.63,y:0.28)],
            knobImageName: "bossce2_knob",
            knobSizes: Array(repeating: 0.18, count: 2),
            knobNames: ["Rate", "Depth"]
        ),
        "BossRV3": PedalTemplate(
            type: "BossRV3",
            imageName: "bossdigitalreverbanddelay-rv3",
            knobPositions: [CGPoint(x:0.25,y:0.25), CGPoint(x:0.5,y:0.25), CGPoint(x:0.75,y:0.25), CGPoint(x:0.5,y:0.5)],
            knobImageName: "bossdigitalreverbanddelay-rv3_knob",
            knobSizes: Array(repeating: 0.18, count: 4),
            knobNames: ["Balance", "Tone", "Time", "Mode"]
        ),
        "BossDD2": PedalTemplate(
            type: "BossDD2",
            imageName: "bossdigitaldelaydd2",
            knobPositions: [
                CGPoint(x:0.25,y:0.28),
                CGPoint(x:0.50,y:0.28),
                CGPoint(x:0.75,y:0.28),
                CGPoint(x:0.50,y:0.50)
            ],
            knobImageName: "bossdigitaldelaydd2_knob",
            knobSizes: Array(repeating: 0.18, count: 4),
            knobNames: ["Time", "Feedback", "Level", "Mode"]
        ),
        "IbanezDF7": PedalTemplate(
            type: "IbanezDF7",
            imageName: "ibanezdigitalflanger",
            knobPositions: [
                CGPoint(x:0.20,y:0.25),
                CGPoint(x:0.40,y:0.25),
                CGPoint(x:0.60,y:0.25),
                CGPoint(x:0.80,y:0.25),
                CGPoint(x:0.50,y:0.50)
            ],
            knobImageName: "ibanezdigitalflanger_knob",
            knobSizes: Array(repeating: 0.16, count: 5),
            knobNames: ["Speed", "Width", "D-Mode", "Regen", "D-Time"]
        ),
        "BossTR2": PedalTemplate(
            type: "BossTR2",
            imageName: "bosstremolotr-2",
            knobPositions: [
                CGPoint(x: 0.25, y: 0.28),
                CGPoint(x: 0.50, y: 0.28),
                CGPoint(x: 0.75, y: 0.28)
            ],
            knobImageName: "bosstremolotr-2_knob",
            knobSizes: Array(repeating: 0.18, count: 3),
            knobNames: ["Rate", "Depth", "Wave"]
        ),
        "BossPolyShifterXS1": PedalTemplate(
            type: "BossPolyShifterXS1",
            imageName: "bosspolyshifterxs-1",
            knobPositions: [
                CGPoint(x: 0.50, y: 0.28), // Shift (center)
                CGPoint(x: 0.75, y: 0.28), // Balance (right)
                CGPoint(x: 0.50, y: 0.50)  // Detune (bottom)
            ],
            knobImageName: "bossce2_knob",
            knobSizes: Array(repeating: 0.18, count: 3),
            knobNames: ["Shift", "Balance", "Detune"]
        )
    ]
}
