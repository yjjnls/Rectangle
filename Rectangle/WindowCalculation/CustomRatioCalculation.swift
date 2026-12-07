/// CustomRatioCalculation.swift

import Foundation

enum CustomRatioSide {
    case left
    case right
}

/// Places the window on one side of the screen using a user-defined fraction
/// of the screen width. The left action uses the configured fraction directly,
/// the right action uses the remainder (1 - fraction), so a pair of shortcuts
/// always tiles two windows exactly side by side without a gap.
final class CustomRatioCalculation: WindowCalculation {

    private let slot: Int
    private let side: CustomRatioSide

    init(slot: Int, side: CustomRatioSide) {
        self.slot = slot
        self.side = side
    }

    override func calculateRect(_ params: RectCalculationParameters) -> RectResult {
        let frame = params.visibleFrameOfScreen
        let fraction = CustomRatioPreferences.fraction(forSlot: slot)
        let leftWidth = min(max(frame.width - 1, 1), max(1, (frame.width * fraction).rounded()))
        let width = side == .left ? leftWidth : max(1, frame.width - leftWidth)
        var rect = frame
        rect.size.width = width
        rect.origin.x = side == .left ? frame.minX : frame.maxX - width
        return RectResult(rect)
    }
}

/// Stores the four configurable fractions that back the custom ratio actions.
enum CustomRatioPreferences {

    static let slotCount = 4
    static let range: ClosedRange<Double> = 0.05...0.95

    static func fraction(forSlot slot: Int) -> CGFloat {
        return CGFloat(min(max(rawFraction(forSlot: slot), range.lowerBound), range.upperBound))
    }

    static func setFraction(_ value: Double, forSlot slot: Int) {
        let clamped = min(max(value, range.lowerBound), range.upperBound)
        switch slot {
        case 1: Defaults.customRatio1.value = clamped
        case 2: Defaults.customRatio2.value = clamped
        case 3: Defaults.customRatio3.value = clamped
        case 4: Defaults.customRatio4.value = clamped
        default: break
        }
    }

    private static func rawFraction(forSlot slot: Int) -> Double {
        switch slot {
        case 1: return Defaults.customRatio1.value
        case 2: return Defaults.customRatio2.value
        case 3: return Defaults.customRatio3.value
        case 4: return Defaults.customRatio4.value
        default: return 0.5
        }
    }
}
