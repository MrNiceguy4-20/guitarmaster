import Foundation
import DevoloopAudioKit
import AudioKit
import AudioKitEX
import DunneAudioKit
import SoundpipeAudioKit
import AVFoundation

class AudioEngine {
    let engine = AudioKit.AudioEngine()
    
    var input: Node     // Can be PluckedString or mic
    
    private var wetMixer: Mixer
    private var dryMixer: Mixer
    private var effectNodes: [Node] = []
    private var ampNodes: [Node] = []

    init() {
        wetMixer = Mixer()
        dryMixer = Mixer()
        engine.output = Mixer(wetMixer, dryMixer)
        
        if let inputNode = engine.input {
            input = Fader(inputNode)
        } else {
            input = Fader(Mixer())
        }
    }
    
    func start() {
        do {
            try engine.start()
            setBypass(false)
        } catch {
            print("AudioEngine failed to start: \(error.localizedDescription)")
        }
    }
    
    func stop() {
        engine.stop()
    }
    
    func setBypass(_ isBypassed: Bool) {
        wetMixer.volume = isBypassed ? 0.0 : 1.0
        dryMixer.volume = isBypassed ? 1.0 : 0.0
    }

    func setMasterVolume(_ volume: Float) {
        if let mixer = engine.output as? Mixer {
            mixer.volume = AUValue(volume)
        }
    }

    // --- Build audio chain including only enabled pedals ---
    func buildChain(for preset: SongPreset) {
        engine.stop()
        wetMixer.removeAllInputs()
        dryMixer.removeAllInputs()
        effectNodes = []
        ampNodes = []

        var currentNode: Node = input

        // --- Pedal Chain ---
        for pedal in preset.pedals where pedal.enabled {
            var newEffectNode: Node?
            switch pedal.type {
            case "TubeScreamer":
                let screamer = RhinoGuitarProcessor(currentNode)
                let toneFilter = ToneFilter(screamer)
                newEffectNode = toneFilter
                effectNodes.append(screamer)
                effectNodes.append(toneFilter)
                currentNode = toneFilter
                continue
            case "BossCE2":
                newEffectNode = DunneAudioKit.Chorus(currentNode)
            case "BossTR2":  // Boss TR-2 Tremolo
                let soundpipeTremolo = SoundpipeAudioKit.Tremolo(currentNode)
                soundpipeTremolo.frequency = AUValue(pedal.knobValues["Rate"] ?? 0.5)
                soundpipeTremolo.depth = AUValue(pedal.knobValues["Depth"] ?? 0.5)
                let waveValue = AUValue(pedal.knobValues["Wave"] ?? 0.5)
                let waveform = waveValue < 0.5 ? Table(.sine) : Table(.triangle)
                soundpipeTremolo.setWaveform(waveform)
                newEffectNode = soundpipeTremolo
            case "RV-3":
                let reverb = CostelloReverb(currentNode)
                reverb.feedback = AUValue(pedal.knobValues["Mix"] ?? 0.5)
                reverb.cutoffFrequency = AUValue(5000 + (pedal.knobValues["Tone"] ?? 0.5) * 8000)
                
                let delay = Delay(reverb)
                delay.time = AUValue(0.1 + (pedal.knobValues["DelayTime"] ?? 0.5) * 1.0)
                delay.feedback = AUValue((pedal.knobValues["Feedback"] ?? 0.5) * 0.8)
                delay.dryWetMix = AUValue(pedal.knobValues["Mix"] ?? 0.5)
                
                newEffectNode = delay
            case "BossDD2":
                let delay = Delay(currentNode)
                delay.time = AUValue(0.1 + (pedal.knobValues["Time"] ?? 0.5) * 1.0)
                delay.feedback = AUValue((pedal.knobValues["Feedback"] ?? 0.5) * 0.95)
                delay.dryWetMix = AUValue(pedal.knobValues["Level"] ?? 0.5)
                
                let mode = pedal.knobValues["Mode"] ?? 0.0
                let modeIndex = min(Int(mode * 4), 3)
                switch modeIndex {
                case 0: delay.time = 0.125
                case 1: delay.time = 0.25
                case 2: delay.time = 0.5
                case 3: delay.time = 1.0
                default: break
                }
                newEffectNode = delay
            case "IbanezDF7":
                let flanger = Flanger(currentNode)
                flanger.depth = AUValue(pedal.knobValues["Width"] ?? 0.5)
                flanger.feedback = AUValue(pedal.knobValues["Regen"] ?? 0.5)
                flanger.frequency = AUValue(0.1 + (pedal.knobValues["Speed"] ?? 0.5) * 5.0)
                flanger.dryWetMix = AUValue(pedal.knobValues["Speed"] ?? 0.5)
                newEffectNode = flanger
            case "BossPolyShifterXS1":
                let pitchShifter = PitchShifter(currentNode)
                let shiftValue = pedal.knobValues["Shift"] ?? 0.5
                let coarseSemitones = Float(shiftValue * 72 - 36) // -36 to +36 semitones
                let detuneCents = Float(pedal.knobValues["Detune"] ?? 0.5) * 40 - 20 // -20 to +20 cents
                let totalPitch = coarseSemitones + (detuneCents / 100.0)
                pitchShifter.shift = AUValue(totalPitch)
                pitchShifter.dryWetMix = AUValue(pedal.knobValues["Balance"] ?? 0.5)
                newEffectNode = pitchShifter
            default:
                break
            }
            if let node = newEffectNode {
                currentNode = node
                effectNodes.append(node)
            }
        }

        // --- Amp Chain ---
        switch preset.amp.name {
        case "Marshall JCM800":
            let ampSim = TanhDistortion(currentNode)
            let toneFilter = ToneFilter(ampSim)
            currentNode = toneFilter
            ampNodes = [ampSim, toneFilter]
        case "Mesa Boogie Mark IV":
            let leadGain = TanhDistortion(currentNode)
            var eqNodes: [EqualizerFilter] = []
            for _ in 0..<5 {
                let eq = EqualizerFilter(leadGain)
                eqNodes.append(eq)
            }
            let masterPresence = EqualizerFilter(eqNodes.last!)
            let masterVol = Fader(masterPresence)
            
            currentNode = masterVol
            ampNodes = [leadGain] + eqNodes + [masterPresence, masterVol]
        default:
            break
        }

        wetMixer.addInput(currentNode)
        dryMixer.addInput(input)
        updateNodeParameters(for: preset)
        do { try engine.start() } catch { print(error) }
    }

    func updateNodeParameters(for preset: SongPreset) {
        var pedalNodeIndex = 0
        for pedal in preset.pedals where pedal.enabled {
            guard pedalNodeIndex < effectNodes.count else { break }
            let node = effectNodes[pedalNodeIndex]
            switch pedal.type {
            case "TubeScreamer":
                if let screamer = node as? RhinoGuitarProcessor {
                    screamer.preGain  = (pedal.knobValues["Drive"] ?? 0.5) * 10.0
                    screamer.postGain = (pedal.knobValues["Level"] ?? 0.5) * 2.0
                }
                if pedalNodeIndex + 1 < effectNodes.count,
                   let toneFilter = effectNodes[pedalNodeIndex + 1] as? ToneFilter {
                    toneFilter.halfPowerPoint = AUValue(1000 + (pedal.knobValues["Tone"] ?? 0.5) * 4000)
                }
                pedalNodeIndex += 2
            case "BossCE2":
                if let chorus = node as? DunneAudioKit.Chorus {
                    chorus.frequency = AUValue((pedal.knobValues["Rate"] ?? 0.5) * 5.0)
                    chorus.depth     = AUValue(pedal.knobValues["Depth"] ?? 0.5)
                    chorus.feedback  = 0.25
                }
                pedalNodeIndex += 1
            case "BossTR2":
                if let tremolo = node as? SoundpipeAudioKit.Tremolo {
                    tremolo.frequency = AUValue(pedal.knobValues["Rate"] ?? 0.5)
                    tremolo.depth = AUValue(pedal.knobValues["Depth"] ?? 0.5)
                    let waveValue = AUValue(pedal.knobValues["Wave"] ?? 0.5)
                    let waveform = waveValue < 0.5 ? Table(.sine) : Table(.triangle)
                    tremolo.setWaveform(waveform)
                }
                pedalNodeIndex += 1
            case "RV-3":
                if let delay = node as? Delay {
                    delay.time = AUValue(0.1 + (pedal.knobValues["DelayTime"] ?? 0.5) * 1.0)
                    delay.feedback = AUValue((pedal.knobValues["Feedback"] ?? 0.5) * 0.8)
                    delay.dryWetMix = AUValue(pedal.knobValues["Mix"] ?? 0.5)
                }
                if pedalNodeIndex > 0, let reverb = effectNodes[pedalNodeIndex - 1] as? CostelloReverb {
                    reverb.feedback = AUValue(pedal.knobValues["Mix"] ?? 0.5)
                    reverb.cutoffFrequency = AUValue(5000 + (pedal.knobValues["Tone"] ?? 0.5) * 8000)
                }
                pedalNodeIndex += 1
            case "BossDD2":
                if let delay = node as? Delay {
                    delay.time = AUValue(0.1 + (pedal.knobValues["Time"] ?? 0.5) * 1.0)
                    delay.feedback = AUValue((pedal.knobValues["Feedback"] ?? 0.5) * 0.95)
                    delay.dryWetMix = AUValue(pedal.knobValues["Level"] ?? 0.5)
                    let mode = pedal.knobValues["Mode"] ?? 0.0
                    let modeIndex = min(Int(mode * 4), 3)
                    switch modeIndex {
                    case 0: delay.time = 0.125
                    case 1: delay.time = 0.25
                    case 2: delay.time = 0.5
                    case 3: delay.time = 1.0
                    default: break
                    }
                }
                pedalNodeIndex += 1
            case "IbanezDF7":
                if let flanger = node as? Flanger {
                    flanger.depth = AUValue(pedal.knobValues["Width"] ?? 0.5)
                    flanger.feedback = AUValue(pedal.knobValues["Regen"] ?? 0.5)
                    flanger.frequency = AUValue(0.1 + (pedal.knobValues["Speed"] ?? 0.5) * 5.0)
                    flanger.dryWetMix = AUValue(pedal.knobValues["Speed"] ?? 0.5)
                }
                pedalNodeIndex += 1
            case "BossPolyShifterXS1":
                if let pitchShifter = node as? PitchShifter {
                    let shiftValue = pedal.knobValues["Shift"] ?? 0.5
                    let coarseSemitones = Float(shiftValue * 72 - 36) // -36 to +36 semitones
                    let detuneCents = Float(pedal.knobValues["Detune"] ?? 0.5) * 40 - 20 // -20 to +20 cents
                    let totalPitch = coarseSemitones + (detuneCents / 100.0)
                    pitchShifter.shift = AUValue(totalPitch)
                    pitchShifter.dryWetMix = AUValue(pedal.knobValues["Balance"] ?? 0.5)
                }
                pedalNodeIndex += 1
            default:
                pedalNodeIndex += 1
            }
        }

        // --- Amp parameter updates ---
        switch preset.amp.name {
        case "Marshall JCM800":
            if let ampSim = ampNodes.first(where: { $0 is TanhDistortion }) as? TanhDistortion,
               let toneFilter = ampNodes.first(where: { $0 is ToneFilter }) as? ToneFilter {
                ampSim.pregain  = (preset.amp.knobValues["Preamp Gain"] ?? 0.5) * 10.0
                ampSim.postgain = (preset.amp.knobValues["Master Volume"] ?? 0.5) * 2.0
                toneFilter.halfPowerPoint = AUValue(1000 + (preset.amp.knobValues["Treble"] ?? 0.5) * 4000)
            }
        case "Mesa Boogie Mark IV":
            if let leadGain = ampNodes.first as? TanhDistortion, ampNodes.count >= 6 {
                leadGain.pregain  = (preset.amp.knobValues["LEAD GAIN"] ?? 0.5) * 15.0
                leadGain.postgain = (preset.amp.knobValues["LEAD VOL"] ?? 0.5) * 2.0
                for i in 1..<6 {
                    if let eq = ampNodes[i] as? EqualizerFilter {
                        let freqs: [Float] = [80, 240, 750, 2200, 6600]
                        let knobKeys: [String] = ["EQ 80Hz","EQ 240Hz","EQ 750Hz","EQ 2.2kHz","EQ 6.6kHz"]
                        eq.centerFrequency = AUValue(freqs[i-1])
                        eq.bandwidth = 1.5
                        eq.gain = AUValue((preset.amp.knobValues[knobKeys[i-1]] ?? 0.5) * 24 - 12)
                    }
                }
            }
        default: break
        }
    }
}
