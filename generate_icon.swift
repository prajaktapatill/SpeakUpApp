import AppKit
import CoreGraphics
import CoreText

let size = CGSize(width: 1024, height: 1024)

guard let cs = CGColorSpace(name: CGColorSpace.sRGB) else { exit(1) }
guard let ctx = CGContext(
    data: nil, width: 1024, height: 1024,
    bitsPerComponent: 8, bytesPerRow: 0,
    space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else { exit(1) }

// Background — near-black
ctx.setFillColor(CGColor(red: 8/255, green: 8/255, blue: 8/255, alpha: 1))
ctx.fill(CGRect(origin: .zero, size: size))

// Subtle gold radial glow top-right (matches HTML cover)
let glow = CGGradient(colorsSpace: cs, colors: [
    CGColor(red: 212/255, green: 168/255, blue: 83/255, alpha: 0.18),
    CGColor(red: 0, green: 0, blue: 0, alpha: 0.0),
] as CFArray, locations: [0, 1])!
ctx.drawRadialGradient(glow,
    startCenter: CGPoint(x: 850, y: 850), startRadius: 0,
    endCenter:   CGPoint(x: 850, y: 850), endRadius:  500,
    options: [])

// Sound wave bars (4 bars rising) on the left
let gold = CGColor(red: 212/255, green: 168/255, blue: 83/255, alpha: 1)
ctx.setFillColor(gold)
let barWidth: CGFloat = 28
let baseX: CGFloat = 250
let baseY: CGFloat = 512
let barHeights: [CGFloat] = [120, 220, 320, 200]
for (i, h) in barHeights.enumerated() {
    let x = baseX + CGFloat(i) * (barWidth + 16)
    let rect = CGRect(x: x, y: baseY - h/2, width: barWidth, height: h)
    let path = CGPath(roundedRect: rect, cornerWidth: 14, cornerHeight: 14, transform: nil)
    ctx.addPath(path); ctx.fillPath()
}

// Serif "S" — big, italic, gold
let attrs: [NSAttributedString.Key: Any] = [
    .font: NSFontManager.shared.font(
        withFamily: "Times New Roman",
        traits: [.italicFontMask, .boldFontMask],
        weight: 9,
        size: 640
    ) ?? NSFont.systemFont(ofSize: 640, weight: .black),
    .foregroundColor: NSColor(calibratedRed: 212/255, green: 168/255, blue: 83/255, alpha: 1),
]
let text = NSAttributedString(string: "S", attributes: attrs)
let line = CTLineCreateWithAttributedString(text)
let bounds = CTLineGetBoundsWithOptions(line, [.useOpticalBounds])

let textX = 1024 - bounds.width - 120 - bounds.origin.x
let textY = (1024 - bounds.height) / 2 - bounds.origin.y
ctx.textPosition = CGPoint(x: textX, y: textY)
CTLineDraw(line, ctx)

// Tiny "28 DAYS" mono label at bottom
let labelAttrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.monospacedSystemFont(ofSize: 56, weight: .bold),
    .foregroundColor: NSColor(calibratedRed: 136/255, green: 136/255, blue: 136/255, alpha: 1),
    .kern: 8,
]
let labelText = NSAttributedString(string: "28 DAYS", attributes: labelAttrs)
let labelLine = CTLineCreateWithAttributedString(labelText)
let labelBounds = CTLineGetBoundsWithOptions(labelLine, [.useOpticalBounds])
ctx.textPosition = CGPoint(
    x: (1024 - labelBounds.width) / 2 - labelBounds.origin.x,
    y: 110
)
CTLineDraw(labelLine, ctx)

// Save
guard let img = ctx.makeImage() else { exit(1) }
let bmp = NSBitmapImageRep(cgImage: img)
guard let png = bmp.representation(using: .png, properties: [:]) else { exit(1) }
let url = URL(fileURLWithPath: CommandLine.arguments[1])
try png.write(to: url)
print("Wrote \(url.path)")
