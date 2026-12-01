//
//  make_icon.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Draws the 1024 pt app icon (light, dark, tinted) into AppIcon.appiconset.
//  An almost-closed ring with a check: a habit that is nearly automatic.
//  Run: swift scripts/make_icon.swift
//
import AppKit

let size: CGFloat = 1024
let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Tend/Resources/Assets.xcassets/AppIcon.appiconset")
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

func render(_ name: String, background: [CGColor]?, glyph: CGColor, track: CGColor) throws {
    let ctx = CGContext(data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    if let background {
        let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: background as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: size), end: CGPoint(x: size, y: 0), options: [])
    }
    let center = CGPoint(x: size / 2, y: size / 2)
    let radius: CGFloat = 300
    ctx.setLineCap(.round)
    ctx.setLineWidth(76)
    // Faint full track, then the bright arc that stops just short of closing.
    ctx.setStrokeColor(track)
    ctx.addArc(center: center, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.strokePath()
    ctx.setStrokeColor(glyph)
    let start = CGFloat.pi / 2
    ctx.addArc(center: center, radius: radius, startAngle: start, endAngle: start - .pi * 2 * 0.82, clockwise: true)
    ctx.strokePath()
    // Check mark.
    ctx.setLineWidth(70)
    ctx.setLineJoin(.round)
    ctx.move(to: CGPoint(x: 392, y: 520))
    ctx.addLine(to: CGPoint(x: 478, y: 432))
    ctx.addLine(to: CGPoint(x: 640, y: 600))
    ctx.strokePath()
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name))
}

try render("icon-light.png", background: [color(0x2F5FE8), color(0x5A8BFF)], glyph: color(0xFFFFFF), track: color(0xFFFFFF, 0.22))
try render("icon-dark.png", background: nil, glyph: color(0x6B95FF), track: color(0x6B95FF, 0.22))
try render("icon-tinted.png", background: nil, glyph: color(0xFFFFFF), track: color(0xFFFFFF, 0.25))

let contents = """
{
  "images" : [
    { "filename" : "icon-light.png", "idiom" : "universal", "platform" : "ios", "size" : "1024x1024" },
    { "appearances" : [ { "appearance" : "luminosity", "value" : "dark" } ], "filename" : "icon-dark.png", "idiom" : "universal", "platform" : "ios", "size" : "1024x1024" },
    { "appearances" : [ { "appearance" : "luminosity", "value" : "tinted" } ], "filename" : "icon-tinted.png", "idiom" : "universal", "platform" : "ios", "size" : "1024x1024" }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
"""
try contents.write(to: out.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
print("icon written")
