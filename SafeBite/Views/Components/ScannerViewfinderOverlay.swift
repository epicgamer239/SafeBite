import SwiftUI

struct ScannerViewfinderOverlay: View {
    var isScanning: Bool = true

    private let bracketColor = Color(red: 1.0, green: 0.84, blue: 0.0)
    private let cornerLength: CGFloat = 44
    private let lineWidth: CGFloat = 6

    var body: some View {
        GeometryReader { geometry in
            let frameWidth = geometry.size.width * 0.82
            let frameHeight = frameWidth * 0.42
            let originX = (geometry.size.width - frameWidth) / 2
            let originY = geometry.size.height * 0.30

            ZStack {
                cornerBracket(rotation: 0)
                    .position(x: originX + cornerLength / 2, y: originY + cornerLength / 2)

                cornerBracket(rotation: 90)
                    .position(x: originX + frameWidth - cornerLength / 2, y: originY + cornerLength / 2)

                cornerBracket(rotation: 180)
                    .position(x: originX + frameWidth - cornerLength / 2, y: originY + frameHeight - cornerLength / 2)

                cornerBracket(rotation: 270)
                    .position(x: originX + cornerLength / 2, y: originY + frameHeight - cornerLength / 2)

                if isScanning {
                    ScanPulseLine(width: frameWidth * 0.7)
                        .position(x: geometry.size.width / 2, y: originY + frameHeight / 2)
                }
            }

            Text("Center barcode in frame")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.45), radius: 4, y: 1)
                .position(x: geometry.size.width / 2, y: originY + frameHeight + 36)
        }
        .allowsHitTesting(false)
    }

    private func cornerBracket(rotation: Double) -> some View {
        ZStack(alignment: .topLeading) {
            Capsule()
                .fill(bracketColor)
                .frame(width: cornerLength, height: lineWidth)

            Capsule()
                .fill(bracketColor)
                .frame(width: lineWidth, height: cornerLength)
        }
        .frame(width: cornerLength, height: cornerLength)
        .rotationEffect(.degrees(rotation))
    }
}

private struct ScanPulseLine: View {
    let width: CGFloat
    @State private var offset: CGFloat = -1

    private let lineColor = Color(red: 1.0, green: 0.84, blue: 0.0)

    var body: some View {
        Capsule()
            .fill(lineColor.opacity(0.9))
            .frame(width: width * 0.35, height: 3)
            .offset(x: offset * width * 0.3)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    offset = 1
                }
            }
    }
}

#Preview {
    ZStack {
        Color.black
        ScannerViewfinderOverlay()
    }
}
