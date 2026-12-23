import SwiftUI

enum SnowIntensity: String, CaseIterable, Identifiable {
    case light = "light"
    case normal = "normal"
    case blizzard = "blizzard"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .light: return "Лёгкий"
        case .normal: return "Обычный"
        case .blizzard: return "Метель"
        }
    }
    
    /// Количество обычных снежинок
    var flakeCount: Int {
        switch self {
        case .light: return 45
        case .normal: return 100
        case .blizzard: return 220
        }
    }
    
    /// Множитель скорости падения
    var speedMultiplier: Double {
        switch self {
        case .light: return 0.65
        case .normal: return 1.0
        case .blizzard: return 1.85
        }
    }
    
    /// Диапазон радиусов обычных снежинок
    var radiusRange: ClosedRange<Double> {
        switch self {
        case .light: return 1.2...2.8
        case .normal: return 1.5...3.8
        case .blizzard: return 1.8...4.6
        }
    }
    
    /// Количество крупных размытых снежинок
    var largeFlakeCount: Int {
        switch self {
        case .light: return 6
        case .normal: return 12
        case .blizzard: return 20
        }
    }
}
