import SwiftUI

struct AmpKnob: View {
    @Binding var value: Float
    var size: CGFloat
    var label: String
    var knobImage: String
    var onChange: (Float) -> Void // Added for real-time updates
    
    @State private var angle: Double = 0
    @State private var knobValueText: String = ""
    
    // Rotation limits
    private let minAngle: Double = -135
    private let maxAngle: Double = 135
    private let sensitivity: Double = 0.5 // Added for gesture sensitivity
    
    var body: some View {
        VStack {
            Image(knobImage)
                .resizable()
                .frame(width: size, height: size)
                .rotationEffect(Angle(degrees: angle))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            let dx = gesture.translation.width * sensitivity
                            let dy = gesture.translation.height * sensitivity
                            var newAngle = atan2(-dy, dx) * 180 / .pi
                            newAngle = min(max(newAngle, minAngle), maxAngle)
                            angle = newAngle
                            
                            let normalizedValue = Float((angle - minAngle) / (maxAngle - minAngle))
                            value = min(max(normalizedValue, 0), 1)
                            knobValueText = String(format: "%.2f", value)
                            onChange(value)
                        }
                )
                .onAppear {
                    angle = Double(value) * (maxAngle - minAngle) + minAngle
                    knobValueText = String(format: "%.2f", value)
                }
                .accessibilityLabel(label)
                .accessibilityValue("\(knobValueText)")
                .accessibilityAdjustableAction { direction in
                    let increment = direction == .increment ? 0.1 : -0.1
                    let newValue = min(max(value + Float(increment), 0), 1)
                    value = newValue
                    angle = Double(newValue) * (maxAngle - minAngle) + minAngle
                    knobValueText = String(format: "%.2f", newValue)
                    onChange(newValue)
                }
            
            Text(label)
                .font(.caption)
            Text(knobValueText)
                .font(.caption2)
        }
    }
}
