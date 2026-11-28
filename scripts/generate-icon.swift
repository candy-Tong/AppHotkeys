import AppKit

let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let size = 1024.0
let canvas = NSRect(x: 0, y: 0, width: size, height: size)
let design = NSImage(size: canvas.size, flipped: false) { _ in
    let tile = NSBezierPath(roundedRect: NSRect(x: 92, y: 102, width: 840, height: 840), xRadius: 184, yRadius: 184)
    NSGradient(starting: NSColor(srgbRed: 0.20, green: 0.15, blue: 0.13, alpha: 1),
               ending: NSColor(srgbRed: 0.09, green: 0.077, blue: 0.073, alpha: 1))?.draw(in: tile, angle: -65)
    NSColor.white.withAlphaComponent(0.12).setStroke()
    tile.lineWidth = 4
    tile.stroke()

    let mark = NSBezierPath()
    mark.move(to: NSPoint(x: 297, y: 677))
    mark.line(to: NSPoint(x: 470, y: 677))
    mark.line(to: NSPoint(x: 633, y: 417))
    mark.line(to: NSPoint(x: 731, y: 417))
    mark.move(to: NSPoint(x: 568, y: 677))
    mark.line(to: NSPoint(x: 731, y: 677))
    mark.lineWidth = 66
    mark.lineCapStyle = .round
    mark.lineJoinStyle = .round
    NSColor(srgbRed: 1, green: 0.69, blue: 0.44, alpha: 1).setStroke()
    mark.stroke()

    for index in 0..<5 {
        let dot = NSRect(x: 379 + 59 * index, y: 256, width: 30, height: 30)
        let color = NSColor.white.withAlphaComponent(index == 0 ? 0.86 : 0.32)
        color.setFill()
        NSBezierPath(ovalIn: dot).fill()
    }
    return true
}

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = points * scale
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                                      bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                      colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        NSGraphicsContext.current?.imageInterpolation = .high
        design.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels), from: canvas,
                    operation: .copy, fraction: 1)
        NSGraphicsContext.restoreGraphicsState()
        let suffix = scale == 2 ? "@2x" : ""
        let name = "icon_\(points)x\(points)\(suffix).png"
        try bitmap.representation(using: .png, properties: [:])!.write(to: directory.appendingPathComponent(name))
    }
}
