import SwiftUI

struct SliderKnob: View {
    @Binding var value: Float
    var size: CGFloat
    var knobImage: String
    var label: String
    var onChange: (Float) -> Void // Added for real-time updates
    
    @State private var knobValueText: String = ""
    @State private var dragStartValue: Float?
    
    var body: some View {
        VStack {
            Image(knobImage)
                .resizable()
                .frame(width: 8, height: size)
                .offset(y: CGFloat(1.0 - value) * -(size - 8))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            let totalHeight = size - 8
                            let dragY = -gesture.translation.height / totalHeight
                            
                            if dragStartValue == nil {
                                dragStartValue = value
                            }
                            
                            var newVal = (dragStartValue ?? 0) + Float(dragY)
                            newVal = min(max(newVal, 0), 1)
                            value = newVal
                            knobValueText = String(format: "%.2f", value)
                            onChange(newVal)
                        }
                        .onEnded { _ in
                            dragStartValue = nil
                        }
                )
                .onAppear {
                    knobValueText = String(format: "%.2f", value)
                    dragStartValue = value
                }
                .accessibilityLabel(label)
                .accessibilityValue("\(knobValueText)")
                .accessibilityAdjustableAction { direction in
                    let increment = direction == .increment ? 0.1 : -0.1
                    let newValue = min(max(value + Float(increment), 0), 1)
                    value = newValue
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
