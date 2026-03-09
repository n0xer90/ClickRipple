import Cocoa

func renderIcon(size: Int) -> NSImage {
    let img = NSImage(size: NSSize(width: size, height: size))
    img.lockFocus()

    let ctx = NSGraphicsContext.current!.cgContext
    let s = CGFloat(size)
    let center = CGPoint(x: s / 2, y: s / 2)

    // Background — rounded rect
    let bgRect = CGRect(x: s * 0.1, y: s * 0.1, width: s * 0.8, height: s * 0.8)
    let bgPath = CGPath(roundedRect: bgRect, cornerWidth: s * 0.2, cornerHeight: s * 0.2, transform: nil)
    ctx.addPath(bgPath)
    ctx.setFillColor(NSColor(red: 0.12, green: 0.12, blue: 0.14, alpha: 1.0).cgColor)
    ctx.fillPath()

    // Outer ring
    let outerRadius = s * 0.30
    ctx.addEllipse(in: CGRect(x: center.x - outerRadius, y: center.y - outerRadius,
                               width: outerRadius * 2, height: outerRadius * 2))
    ctx.setStrokeColor(NSColor.systemBlue.withAlphaComponent(0.35).cgColor)
    ctx.setLineWidth(s * 0.02)
    ctx.strokePath()

    // Middle ring
    let midRadius = s * 0.21
    ctx.addEllipse(in: CGRect(x: center.x - midRadius, y: center.y - midRadius,
                               width: midRadius * 2, height: midRadius * 2))
    ctx.setStrokeColor(NSColor.systemBlue.withAlphaComponent(0.55).cgColor)
    ctx.setLineWidth(s * 0.025)
    ctx.strokePath()

    // Inner filled dot
    let dotRadius = s * 0.1
    ctx.addEllipse(in: CGRect(x: center.x - dotRadius, y: center.y - dotRadius,
                               width: dotRadius * 2, height: dotRadius * 2))
    ctx.setFillColor(NSColor.systemBlue.withAlphaComponent(0.9).cgColor)
    ctx.fillPath()

    img.unlockFocus()
    return img
}

let sizes = [16, 32, 64, 128, 256, 512, 1024]
let iconsetPath = "/tmp/ClickRipple.iconset"

let fm = FileManager.default
try? fm.removeItem(atPath: iconsetPath)
try! fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

for size in sizes {
    let img = renderIcon(size: size)
    guard let tiff = img.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else { continue }

    // 1x variant
    try? png.write(to: URL(fileURLWithPath: "\(iconsetPath)/icon_\(size)x\(size).png"))

    // @2x variant (this size image as retina for half the logical size)
    if size >= 32 {
        let halfSize = size / 2
        try? png.write(to: URL(fileURLWithPath: "\(iconsetPath)/icon_\(halfSize)x\(halfSize)@2x.png"))
    }
}

// Generate .icns
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconsetPath, "-o", "AppIcon.icns"]
try! task.run()
task.waitUntilExit()

if task.terminationStatus == 0 {
    print("AppIcon.icns generated successfully")
} else {
    print("iconutil failed with status \(task.terminationStatus)")
}
