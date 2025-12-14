import SwiftUI
import Combine

@MainActor
class AppViewModel: ObservableObject {
    @Published var presets: [SongPreset] = []
    @Published var currentPreset: SongPreset?
    @Published var isBypassed: Bool = false
    @Published var masterVolume: Float = 0.8

    private let audioEngine = AudioEngine()
    private var cancellables = Set<AnyCancellable>()

    init() {
        // Connect the conductor to the audio engine
        Conductor.shared.setEngine(audioEngine)
        loadBuiltInPresets()
        addBlankPreset() // <- New blank preset with default amp

        Task { @MainActor in
            audioEngine.start()
        }

        // Observe bypass toggle
        $isBypassed
            .sink { [weak self] bypassed in
                guard let self else { return }
                Task { @MainActor in
                    self.audioEngine.setBypass(bypassed)
                }
            }
            .store(in: &cancellables)

        // Update engine when current preset changes
        $currentPreset
            .debounce(for: .milliseconds(50), scheduler: RunLoop.main)
            .sink { [weak self] preset in
                guard let self else { return }
                Task { @MainActor in
                    if let preset {
                        self.audioEngine.buildChain(for: preset) // Build chain includes only enabled pedals
                    }
                }
            }
            .store(in: &cancellables)

        // Update engine when master volume changes
        $masterVolume
            .debounce(for: .milliseconds(50), scheduler: RunLoop.main)
            .sink { [weak self] volume in
                guard let self else { return }
                Task { @MainActor in
                    self.audioEngine.setMasterVolume(volume)
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Add Blank Preset (updated with default amp)
    func addBlankPreset() {
        // Use a default amp template (Mesa Boogie Mark IV)
        let defaultAmpTemplate = AmpLibrary.templates["Mesa Boogie Mark IV"]!
        
        // Set neutral knob values (0.5 for all)
        var neutralKnobs: [String: Float] = [:]
        for knobName in ["LEAD GAIN", "LEAD VOL", "EQ 80Hz", "EQ 240Hz", "EQ 750Hz", "EQ 2.2kHz", "EQ 6.6kHz"] {
            neutralKnobs[knobName] = 0.5
        }

        let blankAmp = Amp(
            name: defaultAmpTemplate.type,
            imageName: defaultAmpTemplate.imageName,
            knobImageName: defaultAmpTemplate.knobImageName,
            sliderImageName: defaultAmpTemplate.sliderImageName,
            knobValues: neutralKnobs
        )

        let blankPreset = SongPreset(
            name: "Blank Preset",
            artist: "",
            amp: blankAmp,
            pedals: [],
            ampKnobPositions: defaultAmpTemplate.knobPositions,
            ampKnobSizes: defaultAmpTemplate.knobSizes,
            pedalsKnobPositions: [],
            pedalsKnobSizes: []
        )

        presets.insert(blankPreset, at: 0)
        currentPreset = blankPreset

        Task { @MainActor in
            audioEngine.buildChain(for: blankPreset)
        }
    }

    // MARK: - Engine Parameter Update
    func updateEngineParameters() {
        guard let preset = currentPreset else { return }
        Task { @MainActor in
            audioEngine.buildChain(for: preset) // Always rebuild chain with current enabled pedals
        }
    }

    // MARK: - Pedal Helpers (Public)
    func makePedal(type: String) -> Pedal {
        guard let template = PedalLibrary.templates[type] else {
            return Pedal(type: type)
        }
        var knobValues: [String: Float] = [:]
        for knobName in template.knobNames {
            knobValues[knobName] = 0.5
        }

        // Special handling for RV-3 default values
        if type == "BossRV3" {
            knobValues = ["Reverb": 0.5, "Delay": 0.5, "Effect Level": 0.5]
        }

        return Pedal(type: type, knobValues: knobValues)
    }

    func getPedalKnobData(for pedals: [Pedal]) -> (positions: [[CGPoint]], sizes: [[CGFloat]]) {
        var positionsArray: [[CGPoint]] = []
        var sizesArray: [[CGFloat]] = []

        for pedal in pedals {
            if let template = PedalLibrary.templates[pedal.type] {
                positionsArray.append(template.knobPositions)
                sizesArray.append(template.knobSizes)
            } else {
                positionsArray.append([])
                sizesArray.append([])
            }
        }

        return (positions: positionsArray, sizes: sizesArray)
    }

    // MARK: - Preset Management
    func loadBuiltInPresets() {
        // --- TOOL PRESET ---
        let mesaTemplate = AmpLibrary.templates["Mesa Boogie Mark IV"]!
        let mesaKnobValues: [String: Float] = [
            "RHY GAIN": 0.7, "LEAD GAIN": 0.8,
            "RHY BASS": 0.5, "RHY TREBLE": 0.8, "RHY MID": 0.6,
            "LEAD DRIVE": 0.9, "LEAD TREBLE": 0.7, "LEAD BASS": 0.6, "LEAD MID": 0.7, "LEAD PRESENCE": 0.8,
            "EQ 80Hz": 0.6, "EQ 240Hz": 0.8, "EQ 750Hz": 0.7, "EQ 2.2kHz": 0.9, "EQ 6.6kHz": 0.8,
            "RHY VOL": 0.6, "LEAD VOL": 0.8,
            "PRESENCE": 0.8, "OUTPUT": 0.9
        ]

        let toolPedals = [
            makePedal(type: "BossCE2"),
            makePedal(type: "TubeScreamer")
        ]
        let toolPedalKnobData = getPedalKnobData(for: toolPedals)

        let toolPreset = SongPreset(
            name: "Pneuma",
            artist: "Tool",
            amp: Amp(
                name: mesaTemplate.type,
                imageName: mesaTemplate.imageName,
                knobImageName: mesaTemplate.knobImageName,
                sliderImageName: mesaTemplate.sliderImageName,
                knobValues: mesaKnobValues
            ),
            pedals: toolPedals,
            ampKnobPositions: mesaTemplate.knobPositions,
            ampKnobSizes: mesaTemplate.knobSizes,
            pedalsKnobPositions: toolPedalKnobData.positions,
            pedalsKnobSizes: toolPedalKnobData.sizes
        )

        // --- AC/DC PRESET ---
        let marshallTemplate = AmpLibrary.templates["Marshall JCM800"]!
        let marshallKnobValues: [String: Float] = [
            "Preamp Gain": 0.8, "Bass": 0.6, "Mid": 0.5, "Treble": 0.7,
            "Master Volume": 0.95, "Presence": 0.6
        ]

        let acdcPedals = [
            makePedal(type: "TubeScreamer")
        ]
        let acdcPedalKnobData = getPedalKnobData(for: acdcPedals)

        let acdcPreset = SongPreset(
            name: "Thunderstruck",
            artist: "AC/DC",
            amp: Amp(
                name: marshallTemplate.type,
                imageName: marshallTemplate.imageName,
                knobImageName: marshallTemplate.knobImageName,
                sliderImageName: marshallTemplate.sliderImageName,
                knobValues: marshallKnobValues
            ),
            pedals: acdcPedals,
            ampKnobPositions: marshallTemplate.knobPositions,
            ampKnobSizes: marshallTemplate.knobSizes,
            pedalsKnobPositions: acdcPedalKnobData.positions,
            pedalsKnobSizes: acdcPedalKnobData.sizes
        )

        presets.append(contentsOf: [toolPreset, acdcPreset])
        currentPreset = presets.first
        Task { @MainActor in
            audioEngine.buildChain(for: presets.first!)
        }
    }

    func selectPreset(_ preset: SongPreset) {
        if let index = presets.firstIndex(where: { $0.id == preset.id }) {
            currentPreset = presets[index]
            Task { @MainActor in
                audioEngine.buildChain(for: presets[index])
            }
        }
    }

    func importPreset(from url: URL) {
        if let data = try? Data(contentsOf: url),
           let preset = try? JSONDecoder().decode(SongPreset.self, from: data) {
            presets.append(preset)
            currentPreset = preset
        }
    }

    func savePreset(to url: URL) {
        guard let preset = currentPreset,
              let data = try? JSONEncoder().encode(preset) else { return }
        try? data.write(to: url)
    }
}
