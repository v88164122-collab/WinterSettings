import SwiftUI

struct SnowFlake {
    let seedX: Double
    let seedY: Double
    let radiusFactor: Double
    let speedFactor: Double
    let opacity: Double
    let swayPhase: Double
    let swayFrequency: Double
    let swayAmplitude: Double
}

struct SnowOverlayView: View {
    let isEnabled: Bool
    let intensity: SnowIntensity
    let windEnabled: Bool
    let largeFlakesEnabled: Bool
    let frostEnabled: Bool
    let snowdriftsEnabled: Bool
    
    private let baseFlakes: [SnowFlake] = (0..<240).map { i in
        var g = SeededGenerator(seed: UInt64(i + 1) * 7919)
        return SnowFlake(
            seedX: Double.random(in: 0...1, using: &g),
            seedY: Double.random(in: 0...1, using: &g),
            radiusFactor: Double.random(in: 0...1, using: &g),
            speedFactor: Double.random(in: 0.65...1.45, using: &g),
            opacity: Double.random(in: 0.45...0.95, using: &g),
            swayPhase: Double.random(in: 0...(2 * .pi), using: &g),
            swayFrequency: Double.random(in: 0.6...1.8, using: &g),
            swayAmplitude: Double.random(in: 8...28, using: &g)
        )
    }
    
    private let largeFlakes: [SnowFlake] = (0..<24).map { i in
        var g = SeededGenerator(seed: UInt64(i + 1000) * 104729)
        return SnowFlake(
            seedX: Double.random(in: 0...1, using: &g),
            seedY: Double.random(in: 0...1, using: &g),
            radiusFactor: Double.random(in: 0...1, using: &g),
            speedFactor: Double.random(in: 0.8...1.3, using: &g),
            opacity: Double.random(in: 0.25...0.5, using: &g),
            swayPhase: Double.random(in: 0...(2 * .pi), using: &g),
            swayFrequency: Double.random(in: 0.4...1.0, using: &g),
            swayAmplitude: Double.random(in: 18...42, using: &g)
        )
    }
    
    var body: some View {
        ZStack {
            if frostEnabled {
                FrostVignetteView()
                    .transition(.opacity)
            }
            
            if snowdriftsEnabled {
                VStack {
                    Spacer()
                    BottomSnowdriftView()
                }
                .ignoresSafeArea(edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            if isEnabled {
                TimelineView(.animation) { timeline in
                    let time = timeline.date.timeIntervalSinceReferenceDate
                    
                    Canvas { context, size in
                        let width = size.width
                        let height = size.height
                        let margin = 30.0
                        let activeCount = min(intensity.flakeCount, baseFlakes.count)
                        let rRange = intensity.radiusRange
                        let windDriftSpeed = windEnabled ? (intensity == .blizzard ? 95.0 : 38.0) : 0.0
                        
                        // Основной слой снежинок
                        for i in 0..<activeCount {
                            let flake = baseFlakes[i]
                            let radius = rRange.lowerBound + flake.radiusFactor * (rRange.upperBound - rRange.lowerBound)
                            let fallSpeed = (45.0 + flake.radiusFactor * 45.0) * flake.speedFactor * intensity.speedMultiplier
                            
                            let rawY = flake.seedY * (height + margin * 2) + time * fallSpeed
                            let y = rawY.truncatingRemainder(dividingBy: height + margin * 2) - margin
                            
                            let sway = windEnabled
                                ? sin(time * flake.swayFrequency + flake.swayPhase) * flake.swayAmplitude
                                : sin(time * 0.45 + flake.swayPhase) * 4.0
                            
                            let rawX = flake.seedX * (width + margin * 2) + time * windDriftSpeed * flake.speedFactor + sway
                            let wrappedX = rawX.truncatingRemainder(dividingBy: width + margin * 2)
                            let x = (wrappedX < 0 ? wrappedX + width + margin * 2 : wrappedX) - margin
                            
                            let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                            context.fill(
                                Path(ellipseIn: rect),
                                with: .color(.white.opacity(flake.opacity))
                            )
                        }
                        
                        // Слой крупных, мягко размытых снежинок на переднем плане
                        if largeFlakesEnabled {
                            let largeCount = min(intensity.largeFlakeCount, largeFlakes.count)
                            for i in 0..<largeCount {
                                let flake = largeFlakes[i]
                                let radius = 7.0 + flake.radiusFactor * 9.0
                                let fallSpeed = (75.0 + flake.radiusFactor * 40.0) * flake.speedFactor * intensity.speedMultiplier
                                
                                let rawY = flake.seedY * (height + radius * 4) + time * fallSpeed
                                let y = rawY.truncatingRemainder(dividingBy: height + radius * 4) - radius * 2
                                
                                let sway = windEnabled
                                    ? sin(time * flake.swayFrequency + flake.swayPhase) * flake.swayAmplitude
                                    : sin(time * 0.35 + flake.swayPhase) * 8.0
                                
                                let rawX = flake.seedX * (width + radius * 4) + time * windDriftSpeed * 1.35 + sway
                                let wrappedX = rawX.truncatingRemainder(dividingBy: width + radius * 4)
                                let x = (wrappedX < 0 ? wrappedX + width + radius * 4 : wrappedX) - radius * 2
                                
                                let center = CGPoint(x: x, y: y)
                                let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                                let gradient = Gradient(colors: [
                                    .white.opacity(flake.opacity),
                                    .white.opacity(flake.opacity * 0.35),
                                    .white.opacity(0.0)
                                ])
                                context.fill(
                                    Path(ellipseIn: rect),
                                    with: .radialGradient(gradient, center: center, startRadius: 0, endRadius: radius)
                                )
                            }
                        }
                    }
                }
                .ignoresSafeArea()
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: isEnabled)
        .animation(.easeInOut(duration: 0.35), value: frostEnabled)
        .animation(.easeInOut(duration: 0.35), value: snowdriftsEnabled)
        .allowsHitTesting(false)
    }
}

/// Простой детерминированный генератор для стабильных позиций частиц
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { self.state = seed }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

/// Морозная виньетка (иней) по краям экрана
struct FrostVignetteView: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.clear,
                            Color.clear,
                            Color(red: 0.72, green: 0.88, blue: 1.0).opacity(0.18),
                            Color(red: 0.85, green: 0.95, blue: 1.0).opacity(0.42)
                        ],
                        center: .center,
                        startRadius: 160,
                        endRadius: 520
                    )
                )
            
            Rectangle()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.45),
                            Color(red: 0.7, green: 0.88, blue: 1.0).opacity(0.25),
                            .white.opacity(0.45)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
                .blur(radius: 4)
        }
        .ignoresSafeArea()
    }
}

/// Нижний сугроб у края экрана
struct BottomSnowdriftView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            BottomSnowdriftShape(offset: 0.15, amplitude: 14)
                .fill(Color(white: 0.86).opacity(0.85))
                .frame(height: 54)
            
            BottomSnowdriftShape(offset: 0.65, amplitude: 11)
                .fill(
                    LinearGradient(
                        colors: [.white, Color(red: 0.91, green: 0.95, blue: 1.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 40)
        }
    }
}

struct BottomSnowdriftShape: Shape {
    var offset: CGFloat
    var amplitude: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        
        path.move(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: 0, y: h * 0.45))
        
        let steps = 60
        for i in 0...steps {
            let progress = CGFloat(i) / CGFloat(steps)
            let x = progress * w
            let wave1 = sin((progress + offset) * .pi * 2.5) * amplitude
            let wave2 = cos((progress + offset * 0.5) * .pi * 5.0) * (amplitude * 0.3)
            let y = h * 0.42 + wave1 + wave2
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: w, y: h))
        path.closeSubpath()
        return path
    }
}

/// Снежная шапка на верхнем крае карточки
struct CardSnowCapView: View {
    var body: some View {
        CardSnowCapShape()
            .fill(
                LinearGradient(
                    colors: [.white, Color(red: 0.90, green: 0.95, blue: 1.0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(height: 16)
            .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
            .offset(y: -5)
            .allowsHitTesting(false)
    }
}

struct CardSnowCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        
        path.move(to: CGPoint(x: 8, y: h * 0.65))
        path.addQuadCurve(to: CGPoint(x: 24, y: 1), control: CGPoint(x: 10, y: 0))
        path.addLine(to: CGPoint(x: w - 24, y: 1))
        path.addQuadCurve(to: CGPoint(x: w - 8, y: h * 0.65), control: CGPoint(x: w - 10, y: 0))
        
        // Нижняя волнистая кромка снега
        path.addCurve(
            to: CGPoint(x: w * 0.72, y: h * 0.58),
            control1: CGPoint(x: w - 28, y: h * 1.15),
            control2: CGPoint(x: w * 0.80, y: h * 0.35)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.42, y: h * 0.78),
            control1: CGPoint(x: w * 0.60, y: h * 1.15),
            control2: CGPoint(x: w * 0.52, y: h * 0.95)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.18, y: h * 0.55),
            control1: CGPoint(x: w * 0.32, y: h * 0.60),
            control2: CGPoint(x: w * 0.25, y: h * 1.05)
        )
        path.addQuadCurve(
            to: CGPoint(x: 8, y: h * 0.65),
            control: CGPoint(x: 12, y: h * 0.35)
        )
        path.closeSubpath()
        return path
    }
}
