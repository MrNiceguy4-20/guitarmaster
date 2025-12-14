import SwiftUI
import AudioKit

struct GuitarWindow: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var conductor = Conductor.shared

    var body: some View {
        VStack(spacing: 20) {
            Text("Guitar Test Window")
                .font(.title)
            
            HStack(spacing: 5) {
                ForEach(60..<72, id: \.self) { midiNote in
                    Button("\(midiNote)") {
                        conductor.play(noteNumber: MIDINoteNumber(midiNote))
                    }
                    .frame(width: 40, height: 80)
                    .background(Color.gray.opacity(0.3))
                    .cornerRadius(5)
                }
            }
            
            HStack(spacing: 20) {
                Button("Start") {
                    conductor.start()
                }
                .padding()

                Button("Stop") {
                    conductor.stop()
                }
                .padding()
            }

            Button("Close") {
                dismiss()
            }
            .padding(.top)
        }
        .padding()
        .frame(width: 600, height: 250)
    }
}
