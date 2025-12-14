import SwiftUI
import AppKit

struct AmpView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Binding var amp: Amp
    @Binding var ampKnobPositions: [CGPoint]
    @Binding var ampKnobSizes: [CGFloat]
    var ampTemplate: AmpTemplate

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            
            ZStack {
                Image(amp.imageName)
                    .resizable()
                    .frame(width: w, height: h)
                    .clipped()
                    .cornerRadius(10)
                    .shadow(radius: 6)
                
                Text(amp.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .shadow(color: .black, radius: 2)
                    .position(x: w * 0.5, y: h * 0.2)
                
                ForEach(Array(ampTemplate.knobNames.enumerated()), id: \.offset) { index, knobName in
                    let knobValueBinding = Binding<Float>(
                        get: { amp.knobValues[knobName] ?? 0.5 },
                        set: { newVal in
                            amp.knobValues[knobName] = newVal
                            // Call viewModel method instead of accessing audioEngine directly
                            viewModel.updateEngineParameters()
                        }
                    )
                    
                    if let sliderImage = ampTemplate.sliderImageName,
                       NSImage(named: sliderImage) != nil,
                       knobName.hasPrefix("EQ") {
                        SliderKnob(
                            value: knobValueBinding,
                            size: ampTemplate.knobSizes[index] * h,
                            knobImage: sliderImage,
                            label: knobName,
                            onChange: { _ in
                                viewModel.updateEngineParameters()
                            }
                        )
                        .position(x: ampTemplate.knobPositions[index].x * w, y: ampTemplate.knobPositions[index].y * h)
                    } else {
                        AmpKnob(
                            value: knobValueBinding,
                            size: ampTemplate.knobSizes[index] * w,
                            label: knobName,
                            knobImage: ampTemplate.knobImageName,
                            onChange: { _ in
                                viewModel.updateEngineParameters()
                            }
                        )
                        .position(x: ampTemplate.knobPositions[index].x * w, y: ampTemplate.knobPositions[index].y * h)
                    }
                }
            }
        }
    }
}
