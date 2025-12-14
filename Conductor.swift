import SwiftUI
import AudioKit
import AudioKitEX
import AVFoundation
import Combine
import SoundpipeAudioKit

@MainActor
class Conductor: ObservableObject {
    static let shared = Conductor()
    
    // Conductor now uses the AudioEngine from the main AppViewModel
    // so that it can route audio through the same chain.
    var engine: AudioEngine?
    let pluckedString: PluckedString
    
    init() {
        pluckedString = PluckedString()
    }
    
    // Method to set the shared engine from the AppViewModel
    func setEngine(_ engine: AudioEngine) {
        self.engine = engine
        engine.input = pluckedString
    }
    
    // Function to start the audio engine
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
