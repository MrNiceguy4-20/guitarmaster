import SwiftUI

struct PedalView: View {
    @Binding var pedal: Pedal
    var template: PedalTemplate
    @Binding var knobPositions: [CGPoint]
    @Binding var knobSizes: [CGFloat]
    var onChange: (Pedal) -> Void
    var pedalHeight: CGFloat
    var onRemove: (Pedal) -> Void

    var pedalboardWidth: CGFloat
    var pedalboardHeight: CGFloat
    var pedalWidth: CGFloat
    var pedalSpacing: CGFloat

    @State private var dragOffset: CGSize = .zero

    // MODIFIED: Set gridSize to 10 for finer snapping
    private let gridSize: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height

            // MODIFIED: Changed default x to 600 to allow leftward drag to -500
            let pedalPos = pedal.position ?? CGPoint(x: 700, y: h / 2)

            ZStack {
                Image(template.imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: h)
                    .shadow(radius: 3)
                    .onTapGesture(count: 2) {
                        pedal.enabled.toggle()
                        onChange(pedal)
                    }
                    .opacity(pedal.enabled ? 1.0 : 0.6)

                ForEach(knobPositions.indices, id: \.self) { i in
                    if i < knobSizes.count && i < template.knobNames.count {
                        let knobName = template.knobNames[i]
                        Knob(
                            value: Binding<Float>(
                                get: { pedal.knobValues[knobName] ?? 0.5 },
                                set: { newVal in
                                    pedal.knobValues[knobName] = newVal
                                    onChange(pedal)
                                }
                            ),
                            size: knobSizes[i] * geo.size.width,
                            knobImage: template.knobImageName,
                            label: knobName
                        )
                        .position(x: knobPositions[i].x * geo.size.width,
                                  y: knobPositions[i].y * h)
                        .opacity(pedal.enabled ? 1.0 : 0.4)
                    }
                }

                Circle()
                    .fill(pedal.enabled ? Color.green : Color.red)
                    .frame(width: max(10, h * 0.06), height: max(10, h * 0.06))
                    .offset(x: geo.size.width * 0.36, y: -h * 0.42)
            }
            // MODIFIED: Increased offset to pedalWidth to ensure visibility at x = -500
            .position(x: pedalPos.x + dragOffset.width + pedalWidth, y: pedalPos.y + dragOffset.height)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation
                        // MODIFIED: Added debug logging for drag changes
                        print("Drag changed - translation.width: \(value.translation.width), dragOffset: \(dragOffset.width)")
                    }
                    .onEnded { value in
                        var newX = pedalPos.x + value.translation.width
                        var newY = pedalPos.y + value.translation.height

                        // MODIFIED: Changed minimum x to -500 to allow dragging to the desired negative position
                        newX = min(max(-600, newX), pedalboardWidth - pedalWidth / 2)
                        newY = min(max(pedalHeight / 2, newY), pedalboardHeight - pedalHeight / 2)

                        // MODIFIED: Re-enabled snapping with gridSize = 10
                        let snappedX = (newX / gridSize).rounded() * gridSize
                        let snappedY = (newY / gridSize).rounded() * gridSize
                        // MODIFIED: Enhanced debug logging to track drag behavior
                        print("Drag ended - pedalPos.x: \(pedalPos.x), translation.width: \(value.translation.width), newX: \(newX), snappedX: \(snappedX)")
                        pedal.position = CGPoint(x: snappedX, y: snappedY)

                        onChange(pedal)
                        dragOffset = .zero
                    }
            )
        }
        .frame(height: pedalHeight)
    }
}
