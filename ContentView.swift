import SwiftUI
import UniformTypeIdentifiers
import AudioKit

struct ContentView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showGuitarWindow = false
    @State private var selectedPedalType: String = "TubeScreamer"

    var body: some View {
        GeometryReader { geometry in
            let totalH = geometry.size.height
            let dropdownH = totalH * 0.20
            let ampH = totalH * 0.40
            let pedalboardH = totalH * 0.40
            let pedalSpacing: CGFloat = 20
            let pedalWidth: CGFloat = (pedalboardH - 40) * 0.6

            VStack(spacing: 0) {
                // --- Top Controls ---
                HStack {
                    Text("🎸 Guitar Rig")
                        .font(.system(size: dropdownH * 0.22, weight: .bold))
                    Spacer()
                    Toggle("Bypass", isOn: $viewModel.isBypassed)
                        .toggleStyle(SwitchToggleStyle(tint: .red))
                        .frame(width: 80)

                    if !viewModel.presets.isEmpty {
                        let presetBinding = Binding(
                            get: { viewModel.currentPreset ?? viewModel.presets.first! },
                            set: { preset in viewModel.selectPreset(preset) }
                        )
                        Picker("Select Song Preset", selection: presetBinding) {
                            ForEach(viewModel.presets, id: \.self) { preset in
                                Text("\(preset.artist.isEmpty ? "Blank" : preset.artist) – \(preset.name)")
                                    .tag(preset)
                            }
                        }
                        .pickerStyle(PopUpButtonPickerStyle())
                        .frame(width: geometry.size.width * 0.28, height: dropdownH * 0.5)
                    }

                    VStack(spacing: 5) {
                        Text("Master Volume: \(Int(viewModel.masterVolume * 100))%")
                        Slider(value: $viewModel.masterVolume, in: 0...1)
                    }
                    .frame(width: geometry.size.width * 0.15)

                    Button("Open Guitar Window") {
                        showGuitarWindow = true
                    }
                    .padding()
                    .sheet(isPresented: $showGuitarWindow) {
                        GuitarWindow()
                    }
                }
                .padding(.horizontal, 20)
                .frame(height: dropdownH)

                Divider()

                // --- Amp Section ---
                if let currentPreset = viewModel.currentPreset {
                    VStack {
                        HStack {
                            if let _ = AmpLibrary.templates[currentPreset.amp.name] {
                                let ampNameBinding = Binding(
                                    get: { currentPreset.amp.name },
                                    set: { newAmpName in
                                        if let template = AmpLibrary.templates[newAmpName],
                                           let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }) {
                                            viewModel.presets[index].amp = Amp(
                                                name: template.type,
                                                imageName: template.imageName,
                                                knobImageName: template.knobImageName,
                                                sliderImageName: template.sliderImageName,
                                                knobValues: [:]
                                            )
                                            viewModel.presets[index].ampKnobPositions = template.knobPositions
                                            viewModel.presets[index].ampKnobSizes = template.knobSizes
                                            viewModel.currentPreset = viewModel.presets[index]
                                            viewModel.updateEngineParameters()
                                        }
                                    }
                                )
                                Picker("Select Amp", selection: ampNameBinding) {
                                    ForEach(Array(AmpLibrary.templates.keys), id: \.self) { key in
                                        Text(key).tag(key)
                                    }
                                }
                                .frame(width: geometry.size.width * 0.2)
                            }
                        }

                        let ampBinding = Binding(
                            get: { viewModel.currentPreset!.amp },
                            set: { newAmp in
                                if let index = viewModel.presets.firstIndex(where: { $0.id == viewModel.currentPreset!.id }) {
                                    viewModel.presets[index].amp = newAmp
                                    viewModel.currentPreset = viewModel.presets[index]
                                    viewModel.updateEngineParameters()
                                }
                            }
                        )
                        let ampKnobPositionsBinding = Binding(
                            get: { viewModel.currentPreset!.ampKnobPositions },
                            set: { newVal in
                                if let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }) {
                                    viewModel.presets[index].ampKnobPositions = newVal
                                    viewModel.currentPreset = viewModel.presets[index]
                                }
                            }
                        )
                        let ampKnobSizesBinding = Binding(
                            get: { viewModel.currentPreset!.ampKnobSizes },
                            set: { newVal in
                                if let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }) {
                                    viewModel.presets[index].ampKnobSizes = newVal
                                    viewModel.currentPreset = viewModel.presets[index]
                                }
                            }
                        )

                        if let ampTemplate = AmpLibrary.templates[currentPreset.amp.name] {
                            AmpView(
                                amp: ampBinding,
                                ampKnobPositions: ampKnobPositionsBinding,
                                ampKnobSizes: ampKnobSizesBinding,
                                ampTemplate: ampTemplate
                            )
                            .frame(height: ampH)
                            .opacity(viewModel.isBypassed ? 0.4 : 1.0)
                        }
                    }
                } else {
                    Text("Select a preset to view amp")
                        .frame(height: ampH)
                        .foregroundColor(.secondary)
                }

                Divider()

                // --- Pedal Section ---
                VStack(spacing: 10) {
                    if let currentPreset = viewModel.currentPreset {
                        HStack {
                            Text("Add Pedal:")
                            Picker("Select Pedal", selection: $selectedPedalType) {
                                ForEach(Array(PedalLibrary.templates.keys), id: \.self) { key in
                                    Text(key).tag(key)
                                }
                            }
                            .pickerStyle(PopUpButtonPickerStyle())

                            Button("Add") {
                                if let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }) {
                                    // MODIFIED: Changed xPos to 600 to allow leftward drag to -500
                                    let xPos: CGFloat = 400
                                    let yPos = pedalboardH / 2

                                    var newPedal = viewModel.makePedal(type: selectedPedalType)
                                    newPedal.position = CGPoint(x: xPos, y: yPos)

                                    viewModel.presets[index].pedals.append(newPedal)
                                    let knobData = viewModel.getPedalKnobData(for: viewModel.presets[index].pedals)
                                    viewModel.presets[index].pedalsKnobPositions = knobData.positions
                                    viewModel.presets[index].pedalsKnobSizes = knobData.sizes
                                    viewModel.currentPreset = viewModel.presets[index]
                                    viewModel.updateEngineParameters()
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    ZStack {
                        Image("background_pedal")
                            .resizable()
                            .frame(width: geometry.size.width, height: pedalboardH)
                        // MODIFIED: Removed padding to ensure background image fills the section

                        if let currentPreset = viewModel.currentPreset {
                            ForEach(currentPreset.pedals.indices, id: \.self) { i in
                                if let template = PedalLibrary.templates[currentPreset.pedals[i].type] {
                                    PedalView(
                                        pedal: Binding(
                                            get: { currentPreset.pedals[i] },
                                            set: { newPedal in
                                                if let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }) {
                                                    viewModel.presets[index].pedals[i] = newPedal
                                                    viewModel.currentPreset = viewModel.presets[index]
                                                    viewModel.updateEngineParameters()
                                                }
                                            }
                                        ),
                                        template: template,
                                        knobPositions: Binding(
                                            get: { currentPreset.pedalsKnobPositions[i] },
                                            set: { newVal in
                                                if let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }) {
                                                    viewModel.presets[index].pedalsKnobPositions[i] = newVal
                                                    viewModel.currentPreset = viewModel.presets[index]
                                                }
                                            }
                                        ),
                                        knobSizes: Binding(
                                            get: { currentPreset.pedalsKnobSizes[i] },
                                            set: { newVal in
                                                if let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }) {
                                                    viewModel.presets[index].pedalsKnobSizes[i] = newVal
                                                    viewModel.currentPreset = viewModel.presets[index]
                                                }
                                            }
                                        ),
                                        onChange: { _ in viewModel.updateEngineParameters() },
                                        pedalHeight: (pedalboardH - 40) * 0.9,
                                        onRemove: { removedPedal in
                                            if let index = viewModel.presets.firstIndex(where: { $0.id == currentPreset.id }),
                                               let pedalIndex = viewModel.presets[index].pedals.firstIndex(of: removedPedal) {
                                                viewModel.presets[index].pedals.remove(at: pedalIndex)
                                                viewModel.currentPreset = viewModel.presets[index]
                                                viewModel.updateEngineParameters()
                                            }
                                        },
                                        pedalboardWidth: geometry.size.width,
                                        pedalboardHeight: pedalboardH,
                                        pedalWidth: pedalWidth,
                                        pedalSpacing: pedalSpacing
                                    )
                                    .frame(width: pedalWidth)
                                }
                            }
                        } else {
                            Text("Select a preset to view pedals")
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(height: pedalboardH)
                }

                Divider()
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .edgesIgnoringSafeArea(.all)
    }
}
