import SwiftUI

struct AmpTemplate: Codable, Hashable {
    let type: String
    let imageName: String
    let knobImageName: String
    let sliderImageName: String?
    let knobNames: [String]
    let knobPositions: [CGPoint]
    let knobSizes: [CGFloat]
}

struct AmpLibrary {
    static let templates: [String: AmpTemplate] = [
        "Mesa Boogie Mark IV": AmpTemplate(
            type: "Mesa Boogie Mark IV",
            imageName: "mesaboogiemarkiv",
            knobImageName: "mesaboogiemarkiv_knob",
            sliderImageName: "mesa_slider",
            knobNames: [
                "RHY GAIN", "LEAD GAIN",
                "RHY BASS", "RHY TREBLE", "RHY MID",
                "LEAD DRIVE", "LEAD TREBLE", "LEAD BASS", "LEAD MID", "LEAD PRESENCE",
                "EQ 80Hz", "EQ 240Hz", "EQ 750Hz", "EQ 2.2kHz", "EQ 6.6kHz",
                "RHY VOL", "LEAD VOL",
                "PRESENCE",
                "OUTPUT"
            ],
            knobPositions: [

                CGPoint(x: 0.175, y: 0.19),
                CGPoint(x: 0.22, y: 0.19),

                CGPoint(x: 0.28, y: 0.19),
                CGPoint(x: 0.325, y: 0.19),
                CGPoint(x: 0.37, y: 0.19),

                CGPoint(x: 0.43, y: 0.19),
                CGPoint(x: 0.475, y: 0.19),
                CGPoint(x: 0.52, y: 0.19),
                CGPoint(x: 0.565, y: 0.19),
                CGPoint(x: 0.61, y: 0.19),

                CGPoint(x: 0.70, y: 0.28),
                CGPoint(x: 0.73, y: 0.28),
                CGPoint(x: 0.76, y: 0.28),
                CGPoint(x: 0.79, y: 0.28),
                CGPoint(x: 0.82, y: 0.28),

                CGPoint(x: 0.87, y: 0.19),
                CGPoint(x: 0.915, y: 0.19),

                CGPoint(x: 0.94, y: 0.19),
                CGPoint(x: 0.965, y: 0.19)
            ],
            knobSizes: [
                0.04, 0.04,
                0.04, 0.04, 0.04,
                0.04, 0.04, 0.04, 0.04, 0.04,
                0.06, 0.06, 0.06, 0.06, 0.06,
                0.04, 0.04,
                0.04,
                0.04
            ]
        ),

        "Marshall JCM800": AmpTemplate(
            type: "Marshall JCM800",
            imageName: "marshalljcm800",
            knobImageName: "marshalljcm800_knob",
            sliderImageName: nil,
            knobNames: [
                "Preamp Gain", "Bass", "Mid", "Treble", "Master Volume", "Presence"
            ],
            knobPositions: [
                CGPoint(x: 0.25, y: 0.45), CGPoint(x: 0.35, y: 0.45), CGPoint(x: 0.45, y: 0.45),
                CGPoint(x: 0.55, y: 0.45), CGPoint(x: 0.65, y: 0.45), CGPoint(x: 0.75, y: 0.45)
            ],
            knobSizes: Array(repeating: 0.1, count: 6)
        )
    ]
}
