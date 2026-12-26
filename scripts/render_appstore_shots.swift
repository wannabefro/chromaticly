#!/usr/bin/env swift
import AppKit
import CoreGraphics
import CoreText
import Foundation

// MARK: - Models

struct ShotCopy: Decodable {
    let index: Int
    let slug: String
    let theme: String
    let eyebrow: String
    let headline: String
    let subheadline: String
}

struct HeaderCopy: Decodable {
    let eyebrow: String
    let headline: String
    let subheadline: String
    let disclaimer: String
}

struct LocaleCopy: Decodable {
    let ascLocale: String
    let rawVariant: String
    let appName: String
    let appSubtitle: String
    let shots: [ShotCopy]
    let header: HeaderCopy
}

struct CopyCatalog: Decodable {
    let locales: [String: LocaleCopy]
}

// MARK: - Color & Font Helpers

func srgb(_ hex: UInt32, alpha: CGFloat = 1.0) -> NSColor {
    NSColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255.0,
        green: CGFloat((hex >> 8) & 0xFF) / 255.0,
        blue: CGFloat(hex & 0xFF) / 255.0,
        alpha: alpha
    )
}

func headlineFont(for locale: String, size: CGFloat) -> NSFont {
    let preferred: [String]
    switch locale {
    case "ja":
        preferred = ["HiraMinProN-W6", "HiraginoSans-W6"]
    case "zh-Hant":
        preferred = ["PingFangTC-Semibold", "PingFangTC-Medium"]
    case "zh-Hans":
        preferred = ["PingFangSC-Semibold", "PingFangSC-Medium"]
    default:
        let base = NSFont.systemFont(ofSize: size, weight: .bold)
        if let desc = base.fontDescriptor.withDesign(.serif),
           let serif = NSFont(descriptor: desc, size: size) {
            return serif
        }
        return base
    }
    for name in preferred {
        if let f = NSFont(name: name, size: size) { return f }
    }
    return NSFont.systemFont(ofSize: size, weight: .bold)
}

func bodyFont(for locale: String, size: CGFloat, weight: NSFont.Weight = .medium) -> NSFont {
    let preferred: [String]
    switch locale {
    case "ja":
        preferred = weight == .semibold || weight == .bold ? ["HiraginoSans-W6", "HiraginoSans-W5"] : ["HiraginoSans-W4", "HiraginoSans-W3"]
    case "zh-Hant":
        preferred = weight == .semibold || weight == .bold ? ["PingFangTC-Semibold", "PingFangTC-Medium"] : ["PingFangTC-Regular"]
    case "zh-Hans":
        preferred = weight == .semibold || weight == .bold ? ["PingFangSC-Semibold", "PingFangSC-Medium"] : ["PingFangSC-Regular"]
    default:
        return NSFont.systemFont(ofSize: size, weight: weight)
    }
    for name in preferred {
        if let f = NSFont(name: name, size: size) { return f }
    }
    return NSFont.systemFont(ofSize: size, weight: weight)
}

// MARK: - Graphics Helpers

func makeBitmapContext(width: Int, height: Int) -> CGContext {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: space,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    return ctx
}

func loadCGImage(_ path: String) -> CGImage {
    let url = URL(fileURLWithPath: path)
    guard let img = NSImage(contentsOf: url) else {
        fatalError("Missing image at \(path)")
    }
    var rect = CGRect(origin: .zero, size: img.size)
    guard let cg = img.cgImage(forProposedRect: &rect, context: nil, hints: nil) else {
        fatalError("Could not decode CGImage at \(path)")
    }
    return cg
}

func savePNG(_ ctx: CGContext, to path: String) {
    guard let image = ctx.makeImage() else { fatalError("Failed to create image for \(path)") }
    let rep = NSBitmapImageRep(cgImage: image)
    guard let data = rep.representation(using: .png, properties: [:]) else {
        fatalError("Failed to encode PNG for \(path)")
    }
    let url = URL(fileURLWithPath: path)
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: url)
}

func drawAspectFill(_ ctx: CGContext, image: CGImage, in target: CGRect) {
    let iw = CGFloat(image.width)
    let ih = CGFloat(image.height)
    let scale = max(target.width / iw, target.height / ih)
    let dw = iw * scale
    let dh = ih * scale
    let drawRect = CGRect(
        x: target.midX - dw / 2,
        y: target.midY - dh / 2,
        width: dw,
        height: dh
    )
    ctx.saveGState()
    ctx.clip(to: target)
    ctx.draw(image, in: drawRect)
    ctx.restoreGState()
}

func roundedRectPath(_ rect: CGRect, radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func drawHardwareMockup(
    in ctx: CGContext,
    screenshot: CGImage,
    screenRect: CGRect,
    bezelThickness: CGFloat,
    screenCornerRadius: CGFloat,
    isTablet: Bool = false,
    tiltDegrees: CGFloat = 0
) {
    let outerRect = screenRect.insetBy(dx: -bezelThickness, dy: -bezelThickness)
    let outerRadius = screenCornerRadius + bezelThickness * 0.92
    let cx = outerRect.midX
    let cy = outerRect.midY

    ctx.saveGState()
    if tiltDegrees != 0 {
        ctx.translateBy(x: cx, y: cy)
        ctx.rotate(by: tiltDegrees * .pi / 180.0)
        ctx.translateBy(x: -cx, y: -cy)
    }

    // Multi-layer studio drop shadow
    ctx.saveGState()
    let ambientShadow = srgb(0x0B1528, alpha: 0.16).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -outerRect.height * 0.022), blur: outerRect.width * 0.075, color: ambientShadow)
    ctx.addPath(roundedRectPath(outerRect, radius: outerRadius))
    ctx.setFillColor(srgb(0x1B1F27).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    let contactShadow = srgb(0x0B1528, alpha: 0.22).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -outerRect.height * 0.008), blur: outerRect.width * 0.025, color: contactShadow)
    ctx.addPath(roundedRectPath(outerRect, radius: outerRadius))
    ctx.setFillColor(srgb(0x1B1F27).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // Outer anodized titanium/graphite frame
    ctx.saveGState()
    ctx.addPath(roundedRectPath(outerRect, radius: outerRadius))
    ctx.clip()
    let frameGrad = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        colors: [
            srgb(0x373D49).cgColor,
            srgb(0x1C2027).cgColor,
            srgb(0x111419).cgColor,
        ] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )!
    ctx.drawLinearGradient(
        frameGrad,
        start: CGPoint(x: outerRect.minX, y: outerRect.maxY),
        end: CGPoint(x: outerRect.maxX, y: outerRect.minY),
        options: []
    )
    ctx.restoreGState()

    // Subtle specular rim highlight
    ctx.addPath(roundedRectPath(outerRect.insetBy(dx: 1.0, dy: 1.0), radius: outerRadius - 1.0))
    ctx.setStrokeColor(srgb(0xFFFFFF, alpha: 0.26).cgColor)
    ctx.setLineWidth(isTablet ? 2.0 : 2.2)
    ctx.strokePath()

    // Real simulator capture clipped inside screen bezel
    ctx.saveGState()
    ctx.addPath(roundedRectPath(screenRect, radius: screenCornerRadius))
    ctx.clip()
    drawAspectFill(ctx, image: screenshot, in: screenRect)
    ctx.restoreGState()

    // Crisp inner screen hairline
    ctx.addPath(roundedRectPath(screenRect, radius: screenCornerRadius))
    ctx.setStrokeColor(srgb(0x000000, alpha: 0.35).cgColor)
    ctx.setLineWidth(1.5)
    ctx.strokePath()

    ctx.restoreGState()
}

func drawAttributedText(
    _ ctx: CGContext,
    string: String,
    font: NSFont,
    color: NSColor,
    rect: CGRect,
    alignment: NSTextAlignment,
    lineHeightMultiple: CGFloat = 1.12,
    kern: CGFloat = 0
) {
    let para = NSMutableParagraphStyle()
    para.alignment = alignment
    para.lineHeightMultiple = lineHeightMultiple
    para.lineBreakMode = .byWordWrapping

    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: para,
        .kern: kern,
    ]
    let attrStr = NSAttributedString(string: string, attributes: attrs)
    let framesetter = CTFramesetterCreateWithAttributedString(attrStr)
    let path = CGPath(rect: rect, transform: nil)
    let frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(0, attrStr.length), path, nil)
    ctx.saveGState()
    ctx.textMatrix = .identity
    CTFrameDraw(frame, ctx)
    ctx.restoreGState()
}

func measureTextHeight(
    string: String,
    font: NSFont,
    width: CGFloat,
    lineHeightMultiple: CGFloat = 1.12,
    kern: CGFloat = 0
) -> CGFloat {
    let para = NSMutableParagraphStyle()
    para.lineHeightMultiple = lineHeightMultiple
    para.lineBreakMode = .byWordWrapping
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .paragraphStyle: para,
        .kern: kern,
    ]
    let attrStr = NSAttributedString(string: string, attributes: attrs)
    let framesetter = CTFramesetterCreateWithAttributedString(attrStr)
    let size = CTFramesetterSuggestFrameSizeWithConstraints(
        framesetter,
        CFRangeMake(0, attrStr.length),
        nil,
        CGSize(width: width, height: 4000),
        nil
    )
    return ceil(size.height)
}

func drawEyebrowPill(
    _ ctx: CGContext,
    text: String,
    locale: String,
    centerX: CGFloat?,
    leftX: CGFloat?,
    topY: CGFloat,
    fontSize: CGFloat,
    isDark: Bool
) -> CGFloat {
    let f = bodyFont(for: locale, size: fontSize, weight: .semibold)
    let kern: CGFloat = (locale == "ja" || locale.hasPrefix("zh")) ? fontSize * 0.08 : fontSize * 0.14
    let attrs: [NSAttributedString.Key: Any] = [.font: f, .kern: kern]
    let textSize = (text as NSString).size(withAttributes: attrs)
    let padX = fontSize * 0.95
    let padY = fontSize * 0.42
    let pillW = ceil(textSize.width + padX * 2)
    let pillH = ceil(textSize.height + padY * 2)
    let pillX = centerX.map { $0 - pillW / 2 } ?? (leftX ?? 0)
    let pillRect = CGRect(x: pillX, y: topY - pillH, width: pillW, height: pillH)

    let fill = isDark ? srgb(0xFFFFFF, alpha: 0.16) : srgb(0x1E4FD6, alpha: 0.09)
    let stroke = isDark ? srgb(0xFFFFFF, alpha: 0.28) : srgb(0x1E4FD6, alpha: 0.18)
    let ink = isDark ? srgb(0xFFFFFF) : srgb(0x1E4FD6)

    ctx.addPath(roundedRectPath(pillRect, radius: pillH / 2))
    ctx.setFillColor(fill.cgColor)
    ctx.fillPath()
    ctx.addPath(roundedRectPath(pillRect, radius: pillH / 2))
    ctx.setStrokeColor(stroke.cgColor)
    ctx.setLineWidth(max(1.5, fontSize * 0.06))
    ctx.strokePath()

    let line = CTLineCreateWithAttributedString(
        NSAttributedString(string: text, attributes: [.font: f, .foregroundColor: ink, .kern: kern])
    )
    var ascent: CGFloat = 0
    var descent: CGFloat = 0
    var leading: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
    ctx.saveGState()
    ctx.textMatrix = .identity
    ctx.textPosition = CGPoint(x: pillRect.midX - w / 2, y: pillRect.midY - (ascent - descent) / 2)
    CTLineDraw(line, ctx)
    ctx.restoreGState()

    return pillH
}

func drawMarketingFrame(
    locale: String,
    shot: ShotCopy,
    backdrop: CGImage,
    screenshot: CGImage,
    canvasWidth: Int,
    canvasHeight: Int,
    sidePadding: CGFloat,
    eyebrowSize: CGFloat,
    headlineSize: CGFloat,
    subheadlineSize: CGFloat,
    topMargin: CGFloat,
    deviceTopGap: CGFloat,
    deviceWidthFraction: CGFloat,
    bezelThickness: CGFloat,
    screenCornerRadius: CGFloat,
    isTablet: Bool = false
) -> CGContext {
    let W = CGFloat(canvasWidth)
    let H = CGFloat(canvasHeight)
    let ctx = makeBitmapContext(width: canvasWidth, height: canvasHeight)
    drawAspectFill(ctx, image: backdrop, in: CGRect(x: 0, y: 0, width: W, height: H))

    let isDark = shot.theme == "dark"
    let primaryInk = isDark ? srgb(0xFFFFFF) : srgb(0x14171F)
    let secondaryInk = isDark ? srgb(0xE8EEFF, alpha: 0.90) : srgb(0x464B57)
    let textW = W - sidePadding * 2

    var cursorY = H - topMargin
    let pillH = drawEyebrowPill(
        ctx,
        text: shot.eyebrow,
        locale: locale,
        centerX: W / 2,
        leftX: nil,
        topY: cursorY,
        fontSize: eyebrowSize,
        isDark: isDark
    )
    cursorY -= (pillH + headlineSize * 0.30)

    let hFont = headlineFont(for: locale, size: headlineSize)
    let hKern: CGFloat = (locale == "ja" || locale.hasPrefix("zh")) ? 0 : -headlineSize * 0.02
    let hH = measureTextHeight(string: shot.headline, font: hFont, width: textW, lineHeightMultiple: 1.06, kern: hKern) + 8
    drawAttributedText(
        ctx,
        string: shot.headline,
        font: hFont,
        color: primaryInk,
        rect: CGRect(x: sidePadding, y: cursorY - hH, width: textW, height: hH),
        alignment: .center,
        lineHeightMultiple: 1.06,
        kern: hKern
    )
    cursorY -= (hH + subheadlineSize * 0.32)

    let sFont = bodyFont(for: locale, size: subheadlineSize, weight: .medium)
    let sH = measureTextHeight(string: shot.subheadline, font: sFont, width: textW * 0.94, lineHeightMultiple: 1.24) + 8
    drawAttributedText(
        ctx,
        string: shot.subheadline,
        font: sFont,
        color: secondaryInk,
        rect: CGRect(x: (W - textW * 0.94) / 2, y: cursorY - sH, width: textW * 0.94, height: sH),
        alignment: .center,
        lineHeightMultiple: 1.24
    )
    cursorY -= (sH + deviceTopGap)

    let aspect = CGFloat(screenshot.width) / CGFloat(screenshot.height)
    let maxScreenW = W * deviceWidthFraction
    let bottomMargin: CGFloat = H * 0.032
    let availableH = max(400, cursorY - bottomMargin)

    var screenW = maxScreenW
    var screenH = screenW / aspect
    if screenH > availableH {
        screenH = availableH
        screenW = screenH * aspect
    }
    let screenX = (W - screenW) / 2
    let screenY = cursorY - screenH
    // Center vertically in remaining band if spare room
    let centeredY = bottomMargin + (availableH - screenH) / 2
    let finalY = isTablet ? centeredY : max(bottomMargin, (screenY + centeredY) / 2)

    drawHardwareMockup(
        in: ctx,
        screenshot: screenshot,
        screenRect: CGRect(x: screenX, y: finalY, width: screenW, height: screenH),
        bezelThickness: bezelThickness,
        screenCornerRadius: screenCornerRadius,
        isTablet: isTablet
    )

    return ctx
}

func drawHeaderArtwork(
    locale: String,
    copy: LocaleCopy,
    heroBackdrop: CGImage,
    appIcon: CGImage,
    ipadShot: CGImage,
    iphoneShot: CGImage
) -> CGContext {
    let W = 1920
    let H = 1080
    let ctx = makeBitmapContext(width: W, height: H)
    drawAspectFill(ctx, image: heroBackdrop, in: CGRect(x: 0, y: 0, width: W, height: H))

    // Left column: subtle cobalt scrim guarantees crisp contrast on every locale
    let scrim = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        colors: [srgb(0x0D246B, alpha: 0.35).cgColor, srgb(0x0D246B, alpha: 0.0).cgColor] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(scrim, start: CGPoint(x: 0, y: 540), end: CGPoint(x: 920, y: 540), options: [])

    let leftX: CGFloat = 96
    let colW: CGFloat = 670

    // Brand Icon + App Name
    let iconSize: CGFloat = 92
    let iconRect = CGRect(x: leftX, y: 840, width: iconSize, height: iconSize)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 20, color: srgb(0x071542, alpha: 0.35).cgColor)
    ctx.addPath(roundedRectPath(iconRect, radius: 22))
    ctx.setFillColor(srgb(0xFFFFFF).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(roundedRectPath(iconRect, radius: 22))
    ctx.clip()
    ctx.draw(appIcon, in: iconRect)
    ctx.restoreGState()

    let brandFont = bodyFont(for: locale, size: 28, weight: .semibold)
    drawAttributedText(
        ctx,
        string: copy.appName,
        font: brandFont,
        color: srgb(0xFFFFFF, alpha: 0.96),
        rect: CGRect(x: leftX + iconSize + 22, y: 842, width: colW - iconSize - 22, height: 84),
        alignment: .left,
        lineHeightMultiple: 1.1
    )

    var cursorY: CGFloat = 768
    let pillH = drawEyebrowPill(
        ctx,
        text: copy.header.eyebrow,
        locale: locale,
        centerX: nil,
        leftX: leftX,
        topY: cursorY,
        fontSize: 21,
        isDark: true
    )
    cursorY -= (pillH + 34)

    let hSize: CGFloat = (locale == "ja" || locale.hasPrefix("zh")) ? 78 : 74
    let hFont = headlineFont(for: locale, size: hSize)
    let hH = measureTextHeight(string: copy.header.headline, font: hFont, width: colW, lineHeightMultiple: 1.08) + 10
    drawAttributedText(
        ctx,
        string: copy.header.headline,
        font: hFont,
        color: srgb(0xFFFFFF),
        rect: CGRect(x: leftX, y: cursorY - hH, width: colW, height: hH),
        alignment: .left,
        lineHeightMultiple: 1.08
    )
    cursorY -= (hH + 24)

    let sFont = bodyFont(for: locale, size: 28, weight: .medium)
    let sH = measureTextHeight(string: copy.header.subheadline, font: sFont, width: colW - 40, lineHeightMultiple: 1.28) + 8
    drawAttributedText(
        ctx,
        string: copy.header.subheadline,
        font: sFont,
        color: srgb(0xE8EEFF, alpha: 0.92),
        rect: CGRect(x: leftX, y: cursorY - sH, width: colW - 40, height: sH),
        alignment: .left,
        lineHeightMultiple: 1.28
    )

    let dFont = bodyFont(for: locale, size: 17, weight: .regular)
    drawAttributedText(
        ctx,
        string: copy.header.disclaimer,
        font: dFont,
        color: srgb(0xDCE5FF, alpha: 0.72),
        rect: CGRect(x: leftX, y: 54, width: colW, height: 60),
        alignment: .left,
        lineHeightMultiple: 1.22
    )

    // Right hardware showcase stage: angled iPad + overlapping iPhone
    let ipadAspect = CGFloat(ipadShot.width) / CGFloat(ipadShot.height)
    let ipadH: CGFloat = 780
    let ipadW = ipadH * ipadAspect
    drawHardwareMockup(
        in: ctx,
        screenshot: ipadShot,
        screenRect: CGRect(x: 1120, y: 120, width: ipadW, height: ipadH),
        bezelThickness: 20,
        screenCornerRadius: 24,
        isTablet: true,
        tiltDegrees: 4
    )

    let phoneAspect = CGFloat(iphoneShot.width) / CGFloat(iphoneShot.height)
    let phoneH: CGFloat = 700
    let phoneW = phoneH * phoneAspect
    drawHardwareMockup(
        in: ctx,
        screenshot: iphoneShot,
        screenRect: CGRect(x: 995, y: 92, width: phoneW, height: phoneH),
        bezelThickness: 15,
        screenCornerRadius: 42,
        isTablet: false,
        tiltDegrees: -6
    )

    return ctx
}

func drawSearchResultsPreview(
    locale: String,
    copy: LocaleCopy,
    appIcon: CGImage,
    firstThreeShots: [CGImage]
) -> CGContext {
    let W = 1980
    let H = 1500
    let ctx = makeBitmapContext(width: W, height: H)
    ctx.setFillColor(srgb(0xF5F5F7).cgColor)
    ctx.fill(CGRect(x: 0, y: 0, width: CGFloat(W), height: CGFloat(H)))

    // Pure white App Store Search Result card
    let cardRect = CGRect(x: 68, y: 68, width: CGFloat(W - 136), height: CGFloat(H - 136))
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 32, color: srgb(0x000000, alpha: 0.08).cgColor)
    ctx.addPath(roundedRectPath(cardRect, radius: 48))
    ctx.setFillColor(srgb(0xFFFFFF).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // App row header
    let pad: CGFloat = 64
    let iconSize: CGFloat = 148
    let iconRect = CGRect(x: cardRect.minX + pad, y: cardRect.maxY - pad - iconSize, width: iconSize, height: iconSize)
    ctx.saveGState()
    ctx.addPath(roundedRectPath(iconRect, radius: 34))
    ctx.clip()
    ctx.draw(appIcon, in: iconRect)
    ctx.restoreGState()
    ctx.addPath(roundedRectPath(iconRect, radius: 34))
    ctx.setStrokeColor(srgb(0x000000, alpha: 0.08).cgColor)
    ctx.setLineWidth(2)
    ctx.strokePath()

    let titleFont = bodyFont(for: locale, size: 42, weight: .bold)
    let subFont = bodyFont(for: locale, size: 30, weight: .regular)
    drawAttributedText(
        ctx,
        string: copy.appName,
        font: titleFont,
        color: srgb(0x111827),
        rect: CGRect(x: iconRect.maxX + 34, y: iconRect.midY - 8, width: 1080, height: 84),
        alignment: .left
    )
    drawAttributedText(
        ctx,
        string: copy.appSubtitle,
        font: subFont,
        color: srgb(0x6B7280),
        rect: CGRect(x: iconRect.maxX + 34, y: iconRect.midY - 68, width: 1080, height: 64),
        alignment: .left
    )

    // GET pill on right
    let getRect = CGRect(x: cardRect.maxX - pad - 168, y: iconRect.midY - 36, width: 168, height: 72)
    ctx.addPath(roundedRectPath(getRect, radius: 36))
    ctx.setFillColor(srgb(0xEEF2FF).cgColor)
    ctx.fillPath()
    let getLabel = "GET"
    let gf = NSFont.systemFont(ofSize: 30, weight: .bold)
    let gLine = CTLineCreateWithAttributedString(NSAttributedString(string: getLabel, attributes: [.font: gf, .foregroundColor: srgb(0x1E4FD6)]))
    var ga: CGFloat = 0, gd: CGFloat = 0, gl: CGFloat = 0
    let gw = CGFloat(CTLineGetTypographicBounds(gLine, &ga, &gd, &gl))
    ctx.saveGState()
    ctx.textMatrix = .identity
    ctx.textPosition = CGPoint(x: getRect.midX - gw / 2, y: getRect.midY - (ga - gd) / 2)
    CTLineDraw(gLine, ctx)
    ctx.restoreGState()

    // Triptych shots 01-03 side-by-side
    let gap: CGFloat = 28
    let availableW = cardRect.width - pad * 2 - gap * 2
    let shotW = availableW / 3.0
    let shotAspect = CGFloat(firstThreeShots[0].height) / CGFloat(firstThreeShots[0].width)
    let maxH = iconRect.minY - cardRect.minY - pad - 48
    let finalH = min(maxH, shotW * shotAspect)
    let finalW = finalH / shotAspect
    let totalW = finalW * 3 + gap * 2
    let startX = cardRect.midX - totalW / 2
    let shotY = cardRect.minY + pad

    for (i, shotImg) in firstThreeShots.enumerated() {
        let r = CGRect(x: startX + CGFloat(i) * (finalW + gap), y: shotY, width: finalW, height: finalH)
        ctx.saveGState()
        ctx.addPath(roundedRectPath(r, radius: 30))
        ctx.clip()
        drawAspectFill(ctx, image: shotImg, in: r)
        ctx.restoreGState()
        ctx.addPath(roundedRectPath(r, radius: 30))
        ctx.setStrokeColor(srgb(0x000000, alpha: 0.08).cgColor)
        ctx.setLineWidth(2)
        ctx.strokePath()
    }

    return ctx
}

// MARK: - Main Execution

let cwd = FileManager.default.currentDirectoryPath
let copyPath = "\(cwd)/marketing/appstore/copy.json"
let catalogData = try! Data(contentsOf: URL(fileURLWithPath: copyPath))
let catalog = try! JSONDecoder().decode(CopyCatalog.self, from: catalogData)

let appIcon = loadCGImage("\(cwd)/App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png")
let heroBackdrop = loadCGImage("\(cwd)/marketing/appstore/backdrops/chromaticly-nano-header-hero.png")
let backdrops: [Int: CGImage] = [
    1: loadCGImage("\(cwd)/marketing/appstore/backdrops/chromaticly-nano-bg-01-today.png"),
    2: loadCGImage("\(cwd)/marketing/appstore/backdrops/chromaticly-nano-bg-02-chords.png"),
    3: loadCGImage("\(cwd)/marketing/appstore/backdrops/chromaticly-nano-bg-03-scores.png"),
    4: loadCGImage("\(cwd)/marketing/appstore/backdrops/chromaticly-nano-bg-04-mocks.png"),
    5: loadCGImage("\(cwd)/marketing/appstore/backdrops/chromaticly-nano-bg-05-grades.png"),
]

// Determine authentic Duo canvas aspect dynamically from raw capture
let sampleDuo = loadCGImage("\(cwd)/marketing/appstore/raw/iphone-duo-uk/shot-1.png")
let duoAspect = CGFloat(sampleDuo.width) / CGFloat(sampleDuo.height)
let duoCanvasW = 2208
let duoCanvasH = max(2360, Int((CGFloat(duoCanvasW) * 0.80 / duoAspect + 600).rounded()))

let sortedLocales = catalog.locales.keys.sorted()
var totalAssets = 0

for locale in sortedLocales {
    let copy = catalog.locales[locale]!
    let outDir = "\(cwd)/marketing/appstore/rendered/\(locale)"
    var iphoneFirstThree: [CGImage] = []

    for shot in copy.shots {
        let bg = backdrops[shot.index]!
        let rawPhone = loadCGImage("\(cwd)/marketing/appstore/raw/iphone69-\(copy.rawVariant)/shot-\(shot.index).png")
        let rawDuo = loadCGImage("\(cwd)/marketing/appstore/raw/iphone-duo-\(copy.rawVariant)/shot-\(shot.index).png")
        let rawPad = loadCGImage("\(cwd)/marketing/appstore/raw/ipad13-\(copy.rawVariant)/shot-\(shot.index).png")

        let idxStr = String(format: "%02d", shot.index)
        let isCJK = locale == "ja" || locale.hasPrefix("zh")

        // iPhone 6.9" (1320 x 2868)
        let phoneCtx = drawMarketingFrame(
            locale: locale,
            shot: shot,
            backdrop: bg,
            screenshot: rawPhone,
            canvasWidth: 1320,
            canvasHeight: 2868,
            sidePadding: 78,
            eyebrowSize: 28,
            headlineSize: isCJK ? 88 : 96,
            subheadlineSize: isCJK ? 38 : 42,
            topMargin: 120,
            deviceTopGap: 56,
            deviceWidthFraction: 0.78,
            bezelThickness: 22,
            screenCornerRadius: 68
        )
        let phonePath = "\(outDir)/chromaticly-\(idxStr)-\(shot.slug)-iphone69-\(locale).png"
        savePNG(phoneCtx, to: phonePath)
        totalAssets += 1

        if shot.index <= 3 {
            iphoneFirstThree.append(phoneCtx.makeImage()!)
        }

        // iPhone Duo (foldable unfolded showcase)
        let duoCtx = drawMarketingFrame(
            locale: locale,
            shot: shot,
            backdrop: bg,
            screenshot: rawDuo,
            canvasWidth: duoCanvasW,
            canvasHeight: duoCanvasH,
            sidePadding: 130,
            eyebrowSize: 34,
            headlineSize: isCJK ? 104 : 112,
            subheadlineSize: isCJK ? 46 : 48,
            topMargin: 112,
            deviceTopGap: 54,
            deviceWidthFraction: 0.80,
            bezelThickness: 26,
            screenCornerRadius: 48,
            isTablet: true
        )
        savePNG(duoCtx, to: "\(outDir)/chromaticly-\(idxStr)-\(shot.slug)-iphone-duo-\(locale).png")
        totalAssets += 1

        // iPad Pro 13" (2064 x 2752)
        let padCtx = drawMarketingFrame(
            locale: locale,
            shot: shot,
            backdrop: bg,
            screenshot: rawPad,
            canvasWidth: 2064,
            canvasHeight: 2752,
            sidePadding: 120,
            eyebrowSize: 32,
            headlineSize: isCJK ? 102 : 108,
            subheadlineSize: isCJK ? 44 : 46,
            topMargin: 108,
            deviceTopGap: 52,
            deviceWidthFraction: 0.78,
            bezelThickness: 28,
            screenCornerRadius: 34,
            isTablet: true
        )
        savePNG(padCtx, to: "\(outDir)/chromaticly-\(idxStr)-\(shot.slug)-ipad13-\(locale).png")
        totalAssets += 1
    }

    // Header Artwork (1920 x 1080)
    let rawPadHeader = loadCGImage("\(cwd)/marketing/appstore/raw/ipad13-\(copy.rawVariant)/shot-3.png")
    let rawPhoneHeader = loadCGImage("\(cwd)/marketing/appstore/raw/iphone69-\(copy.rawVariant)/shot-1.png")
    let headerCtx = drawHeaderArtwork(
        locale: locale,
        copy: copy,
        heroBackdrop: heroBackdrop,
        appIcon: appIcon,
        ipadShot: rawPadHeader,
        iphoneShot: rawPhoneHeader
    )
    savePNG(headerCtx, to: "\(outDir)/chromaticly-header-artwork-\(locale).png")
    totalAssets += 1

    // Search Results Triptych (1980 x 1500)
    let searchCtx = drawSearchResultsPreview(
        locale: locale,
        copy: copy,
        appIcon: appIcon,
        firstThreeShots: iphoneFirstThree
    )
    savePNG(searchCtx, to: "\(outDir)/chromaticly-search-results-\(locale).png")
    totalAssets += 1

    print("Rendered \(locale) -> \(outDir)")
}

print("DONE: Rendered \(totalAssets) localized App Store assets across \(sortedLocales.count) locales.")
