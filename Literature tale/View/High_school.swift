import SwiftUI

struct High_school_view: View {
    @Environment(\.accessibilityReduceMotion) var reduzirMovimento

    var body: some View {
        TimelineView(.animation(paused: reduzirMovimento)) { tempo in
            let t = tempo.date.timeIntervalSinceReferenceDate

            ZStack {
                Image("High_school")
                       .resizable()
                       .scaledToFill()
                       .scaleEffect(1.06)
                    .ignoresSafeArea()
                
                    .offset(x: reduzirMovimento ? 0 : sin(t * 40) * 1.5)
                    
                    .opacity(reduzirMovimento ? 1 : 0.94 + sin(t * 25) * 0.06)
                    .accessibilityHidden(true)

                GeometryReader { geo in
                    LinearGradient(colors: [.clear, .white.opacity(0.15), .clear],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: geo.size.height * 0.15)
                        .offset(y: CGFloat((t * 0.25).truncatingRemainder(dividingBy: 1.2) - 0.1) * geo.size.height)
                        .opacity(reduzirMovimento ? 0 : 1)
                }
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
            .accessibilityHidden(true)
        }
    }
}

#Preview(traits: .landscapeRight) {
    High_school_view()
}
