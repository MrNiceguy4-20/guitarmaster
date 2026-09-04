import SwiftUI
import AudioKit
import AudioKitEX
import AVFoundation
import Combine
import SoundpipeAudioKit

@MainActor
class Conductor: ObservableObject {
    static let shared = Conductor()

    var engine: AudioEngine?
    let pluckedString: PluckedString

    init() {
        pluckedString = PluckedString()
    }

    func setEngine(_ engine: AudioEngine) {
        self.engine = engine
        engine.input = pluckedString
    }

    func start() {
        engine?.start()
    }

    func play(noteNumber: MIDINoteNumber, amplitude: Float = 0.5) {
        let frequency = 440.0 * pow(2.0, (Float(noteNumber) - 69) / 12)
        pluckedString.trigger(frequency: AUValue(frequency), amplitude: AUValue(amplitude))
    }

    func stop() {
        engine?.stop()
    }
}
