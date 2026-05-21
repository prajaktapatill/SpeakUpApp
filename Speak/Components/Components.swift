import SwiftUI

// MARK: - Progress Bar (linear)

struct LinearProgressBar: View {
    let progress: Double
    var height: CGFloat = 6
    var color: Color = Theme.w1

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.border2).frame(height: height)
                Capsule()
                    .fill(LinearGradient(colors: [color, color.opacity(0.6)],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * progress, height: height)
                    .animation(.easeOut(duration: 0.5), value: progress)
            }
        }
        .frame(height: height)
    }
}

// MARK: - Ring

struct RingProgress: View {
    let progress: Double
    var color: Color = Theme.w1
    var lineWidth: CGFloat = 8

    var body: some View {
        ZStack {
            Circle().stroke(Theme.border2, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.5), value: progress)
        }
    }
}

// MARK: - Section Header

struct Kicker: View {
    let text: String
    var color: Color = Theme.muted2
    var body: some View {
        Text(text)
            .font(.speakMono)
            .tracking(2)
            .foregroundStyle(color)
    }
}

struct FocusPill: View {
    let text: String
    var fg: Color = Theme.w1
    var bg: Color = Theme.w1Bg
    var border: Color? = nil

    var body: some View {
        Text(text)
            .font(.speakMono)
            .tracking(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(bg)
            .foregroundStyle(fg)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .stroke(border ?? fg.opacity(0.3), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 3))
    }
}

struct WeekTag: View {
    let text: String
    var color: Color = Theme.w1
    var body: some View {
        Text(text)
            .font(.speakMono)
            .tracking(0.5)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(color.opacity(0.12))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

// MARK: - Checkbox

struct ExCheckbox: View {
    let isOn: Bool
    let color: Color
    var size: CGFloat = 28
    var body: some View {
        ZStack {
            Circle()
                .stroke(isOn ? color : Theme.border2, lineWidth: 2)
                .frame(width: size, height: size)
            if isOn {
                Circle().fill(color).frame(width: size, height: size)
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.45, weight: .bold))
                    .foregroundStyle(Theme.bg)
            }
        }
        .animation(.easeOut(duration: 0.15), value: isOn)
    }
}

// MARK: - Stat tile

struct StatTile: View {
    let value: String
    let label: String
    var color: Color = Theme.w1
    var icon: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(color)
            }
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.speakCaption)
                .foregroundStyle(Theme.muted2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .speakCard()
    }
}

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
