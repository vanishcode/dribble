// 自绘篮球图标(无版权素材):深色背景 + 橙色渐变篮球 + 球缝
// 用法: swift generate_icon.swift <输出路径>
import AppKit

let size: CGFloat = 1024
let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon-1024.png"

let image = NSImage(size: NSSize(width: size, height: size))
image.lockFocus()
guard let ctx = NSGraphicsContext.current?.cgContext else { fatalError("no context") }

// 背景:深藏青
ctx.setFillColor(NSColor(calibratedRed: 0.09, green: 0.09, blue: 0.15, alpha: 1).cgColor)
ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))

// 篮球本体:径向渐变(左上高光 -> 右下深橙)
let inset: CGFloat = 100
let rect = CGRect(x: inset, y: inset, width: size - 2 * inset, height: size - 2 * inset)
let highlight = NSColor(calibratedRed: 1.00, green: 0.66, blue: 0.27, alpha: 1).cgColor
let shadow = NSColor(calibratedRed: 0.80, green: 0.33, blue: 0.03, alpha: 1).cgColor
let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                          colors: [highlight, shadow] as CFArray,
                          locations: [0, 1])!

ctx.saveGState()
ctx.addEllipse(in: rect)
ctx.clip()
ctx.drawRadialGradient(gradient,
                       startCenter: CGPoint(x: size * 0.38, y: size * 0.62), startRadius: 0,
                       endCenter: CGPoint(x: size / 2, y: size / 2), endRadius: rect.width * 0.75,
                       options: [])

// 球缝:竖线、横线、两侧弧线
ctx.setStrokeColor(NSColor(calibratedRed: 0.22, green: 0.10, blue: 0.03, alpha: 1).cgColor)
ctx.setLineWidth(24)
ctx.setLineCap(.round)

ctx.move(to: CGPoint(x: size / 2, y: inset))
ctx.addLine(to: CGPoint(x: size / 2, y: size - inset))
ctx.move(to: CGPoint(x: inset, y: size / 2))
ctx.addLine(to: CGPoint(x: size - inset, y: size / 2))

let sideRadius = rect.width * 0.72
ctx.addArc(center: CGPoint(x: size / 2 - rect.width * 1.05, y: size / 2),
           radius: sideRadius * 1.35,
           startAngle: -.pi / 4, endAngle: .pi / 4, clockwise: false)
ctx.addArc(center: CGPoint(x: size / 2 + rect.width * 1.05, y: size / 2),
           radius: sideRadius * 1.35,
           startAngle: .pi * 0.75, endAngle: .pi * 1.25, clockwise: false)
ctx.strokePath()
ctx.restoreGState()

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("PNG 编码失败")
}
try png.write(to: URL(fileURLWithPath: outputPath))
print("已生成: \(outputPath)")
