import Cocoa
import SpriteKit

// MARK: - Cached Calligraphy & Emblem Textures

@MainActor private enum SpringArtCache {
    static var fuGoldTex: SKTexture?
    static var fuRedTex: SKTexture?
    static var zhaoCaiTex: SKTexture?

    static func glyphTexture(text: String, textColor: NSColor, size: CGFloat = 64) -> SKTexture {
        let img = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
            let font = NSFont(name: "STSongti-SC-Black", size: size * 0.68)
                ?? NSFont(name: "Songti SC", size: size * 0.68)
                ?? NSFont.systemFont(ofSize: size * 0.66, weight: .heavy)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: textColor,
            ]
            let attrStr = NSAttributedString(string: text, attributes: attrs)
            let b = attrStr.size()
            let rect = NSRect(x: (size - b.width) * 0.5,
                              y: (size - b.height) * 0.5 - size * 0.02,
                              width: b.width,
                              height: b.height)
            attrStr.draw(in: rect)
            return true
        }
        return SKTexture(image: img)
    }

    static func goldFu() -> SKTexture {
        if let t = fuGoldTex { return t }
        let t = glyphTexture(text: "福", textColor: NSColor(calibratedRed: 1.0, green: 0.87, blue: 0.36, alpha: 1))
        fuGoldTex = t
        return t
    }

    static func redFu() -> SKTexture {
        if let t = fuRedTex { return t }
        let t = glyphTexture(text: "福", textColor: NSColor(calibratedRed: 0.80, green: 0.10, blue: 0.14, alpha: 1))
        fuRedTex = t
        return t
    }

    static func zhaoCai() -> SKTexture {
        if let t = zhaoCaiTex { return t }
        let img = NSImage(size: NSSize(width: 48, height: 96), flipped: false) { _ in
            let font = NSFont(name: "STSongti-SC-Black", size: 28)
                ?? NSFont.systemFont(ofSize: 26, weight: .heavy)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor(calibratedRed: 1.0, green: 0.88, blue: 0.36, alpha: 1),
            ]
            let top = NSAttributedString(string: "招", attributes: attrs)
            let bot = NSAttributedString(string: "财", attributes: attrs)
            let ts = top.size(), bs = bot.size()
            top.draw(in: NSRect(x: (48 - ts.width) * 0.5, y: 50, width: ts.width, height: ts.height))
            bot.draw(in: NSRect(x: (48 - bs.width) * 0.5, y: 12, width: bs.width, height: bs.height))
            return true
        }
        let t = SKTexture(image: img)
        zhaoCaiTex = t
        return t
    }
}

// MARK: - Spring Festival Desktop Visuals

extension SnowScene {
    // 4 春节宫灯彩灯串配色（0: 中国红金, 1: 宫灯琥珀, 2: 桃花粉金, 3: 翡翠玉金）
    static let springGarlandPalettes: [[NSColor]] = [
        // 0 中国红金
        [NSColor(calibratedRed: 0.96, green: 0.18, blue: 0.16, alpha: 1),
         NSColor(calibratedRed: 1.00, green: 0.72, blue: 0.20, alpha: 1),
         NSColor(calibratedRed: 0.90, green: 0.12, blue: 0.18, alpha: 1),
         NSColor(calibratedRed: 1.00, green: 0.44, blue: 0.18, alpha: 1)],
        // 1 宫灯琥珀
        [NSColor(calibratedRed: 1.00, green: 0.74, blue: 0.22, alpha: 1),
         NSColor(calibratedRed: 1.00, green: 0.52, blue: 0.16, alpha: 1),
         NSColor(calibratedRed: 1.00, green: 0.86, blue: 0.46, alpha: 1),
         NSColor(calibratedRed: 0.96, green: 0.36, blue: 0.18, alpha: 1)],
        // 2 桃花粉金
        [NSColor(calibratedRed: 1.00, green: 0.48, blue: 0.62, alpha: 1),
         NSColor(calibratedRed: 1.00, green: 0.76, blue: 0.82, alpha: 1),
         NSColor(calibratedRed: 1.00, green: 0.78, blue: 0.34, alpha: 1),
         NSColor(calibratedRed: 0.96, green: 0.30, blue: 0.46, alpha: 1)],
        // 3 翡翠玉金
        [NSColor(calibratedRed: 0.18, green: 0.78, blue: 0.56, alpha: 1),
         NSColor(calibratedRed: 1.00, green: 0.78, blue: 0.26, alpha: 1),
         NSColor(calibratedRed: 0.42, green: 0.88, blue: 0.68, alpha: 1),
         NSColor(calibratedRed: 0.94, green: 0.26, blue: 0.24, alpha: 1)],
    ]

    // MARK: 1. Spring Palace Lantern Garland (红金宫灯彩灯串)

    func makeSpringWindowGarland(width w: CGFloat, sag: CGFloat = 11.0, swagTargetW: CGFloat = 112) -> (SKNode, [GarlandBulb]) {
        let root = SKNode()
        root.zPosition = 5.4
        guard let bTex = bulbTex, w >= 110 else { return (root, []) }

        let inset: CGFloat = 14
        let span = max(40, w - inset * 2)
        let swags = max(2, Int((span / swagTargetW).rounded()))
        let stepW = span / CGFloat(swags)

        let crimsonWire = NSColor(calibratedRed: 0.74, green: 0.10, blue: 0.12, alpha: 0.95)
        let goldAccent = NSColor(calibratedRed: 0.98, green: 0.80, blue: 0.28, alpha: 0.96)
        let darkGold = NSColor(calibratedRed: 0.78, green: 0.56, blue: 0.14, alpha: 0.95)
        let tasselRed = NSColor(calibratedRed: 0.90, green: 0.14, blue: 0.18, alpha: 0.94)

        // Red-gold braided festoon wire (crimson silk cord + shimmering intertwined gold thread)
        let wirePath = CGMutablePath()
        wirePath.move(to: CGPoint(x: inset, y: -1))
        for i in 0..<swags {
            let x0 = inset + CGFloat(i) * stepW
            let x1 = x0 + stepW
            wirePath.addQuadCurve(to: CGPoint(x: x1, y: -1), control: CGPoint(x: (x0 + x1) * 0.5, y: -1 - sag * 2))
        }
        let redCord = SKShapeNode(path: wirePath)
        redCord.strokeColor = crimsonWire
        redCord.lineWidth = 2.0
        redCord.lineCap = .round
        redCord.zPosition = 0
        root.addChild(redCord)

        let goldThread = SKShapeNode(path: wirePath.copy(dashingWithPhase: 0, lengths: [4.5, 3.5]))
        goldThread.strokeColor = goldAccent
        goldThread.lineWidth = 1.05
        goldThread.lineCap = .round
        goldThread.zPosition = 0.15
        root.addChild(goldThread)

        // Ornate tiny golden Chinese knot accents at every swag crest
        for i in 0...swags {
            let cx = inset + CGFloat(i) * stepW
            let knot = SKNode()
            knot.position = CGPoint(x: cx, y: -1.6)
            knot.zPosition = 0.5
            let diamond = SKShapeNode(rectOf: CGSize(width: 4.4, height: 4.4), cornerRadius: 0.9)
            diamond.zRotation = .pi / 4
            diamond.fillColor = crimsonWire
            diamond.strokeColor = goldAccent
            diamond.lineWidth = 0.9
            knot.addChild(diamond)
            let bead = SKShapeNode(circleOfRadius: 1.1)
            bead.fillColor = goldAccent
            bead.strokeColor = .clear
            bead.zPosition = 0.2
            knot.addChild(bead)
            root.addChild(knot)
        }

        let presetIdx = max(0, min(Cfg.garlandPreset, Self.springGarlandPalettes.count - 1))
        let palette = Self.springGarlandPalettes[presetIdx]
        let lanternsPerSwag = stepW >= 132 ? 4 : 3
        var bulbs: [GarlandBulb] = []
        var idx = 0

        for i in 0..<swags {
            let x0 = inset + CGFloat(i) * stepW
            for k in 0..<lanternsPerSwag {
                let u = (CGFloat(k) + 0.5) / CGFloat(lanternsPerSwag)
                let x = x0 + u * stepW
                let y = -1 - 4 * u * (1 - u) * sag
                let col = palette[idx % palette.count]

                let pivot = SKNode()
                pivot.position = CGPoint(x: x, y: y)
                pivot.zPosition = 0.8
                root.addChild(pivot)

                // Short gold hanging cord + ring
                let hanger = SKShapeNode(rectOf: CGSize(width: 1.0, height: 3.2))
                hanger.fillColor = goldAccent
                hanger.strokeColor = .clear
                hanger.position = CGPoint(x: 0, y: -1.6)
                hanger.zPosition = 0.2
                pivot.addChild(hanger)

                // Warm radial ambient lantern glow (modulated by stepGarlands)
                let glow = SKSpriteNode(texture: bTex)
                glow.size = CGSize(width: 28, height: 28)
                glow.color = col
                glow.colorBlendFactor = 1.0
                glow.blendMode = .add
                glow.alpha = 0.78
                glow.position = CGPoint(x: 0, y: -8.2)
                glow.zPosition = 0.35
                pivot.addChild(glow)

                // Plump palace lantern body (core modulated by stepGarlands)
                let lanternW: CGFloat = 10.6
                let lanternH: CGFloat = 8.6
                let lanternBody = SKShapeNode(ellipseOf: CGSize(width: lanternW, height: lanternH))
                lanternBody.fillColor = col.blended(withFraction: 0.14, of: .white) ?? col
                lanternBody.strokeColor = darkGold.withAlphaComponent(0.72)
                lanternBody.lineWidth = 0.6
                lanternBody.position = CGPoint(x: 0, y: -8.2)
                lanternBody.zPosition = 0.75
                pivot.addChild(lanternBody)

                // Inner glowing candle heart
                let innerGlow = SKShapeNode(ellipseOf: CGSize(width: 4.8, height: 5.4))
                innerGlow.fillColor = NSColor(calibratedRed: 1.0, green: 0.94, blue: 0.68, alpha: 0.62)
                innerGlow.strokeColor = .clear
                innerGlow.position = CGPoint(x: 0, y: -8.2)
                innerGlow.zPosition = 0.85
                pivot.addChild(innerGlow)

                // Curved golden palace lantern ribs
                let ribsPath = CGMutablePath()
                for sx in [-1.0, 1.0] as [CGFloat] {
                    ribsPath.move(to: CGPoint(x: sx * 1.4, y: -4.2))
                    ribsPath.addQuadCurve(to: CGPoint(x: sx * 1.4, y: -12.2),
                                          control: CGPoint(x: sx * 3.8, y: -8.2))
                }
                let ribs = SKShapeNode(path: ribsPath)
                ribs.strokeColor = goldAccent.withAlphaComponent(0.85)
                ribs.lineWidth = 0.65
                ribs.zPosition = 0.92
                pivot.addChild(ribs)

                // Gold top & bottom palace lantern caps
                let topCap = SKShapeNode(rectOf: CGSize(width: 5.6, height: 2.0), cornerRadius: 0.8)
                topCap.fillColor = goldAccent
                topCap.strokeColor = darkGold
                topCap.lineWidth = 0.45
                topCap.position = CGPoint(x: 0, y: -3.7)
                topCap.zPosition = 1.0
                pivot.addChild(topCap)

                let botCap = SKShapeNode(rectOf: CGSize(width: 5.2, height: 1.9), cornerRadius: 0.8)
                botCap.fillColor = goldAccent
                botCap.strokeColor = darkGold
                botCap.lineWidth = 0.45
                botCap.position = CGPoint(x: 0, y: -12.7)
                botCap.zPosition = 1.0
                pivot.addChild(botCap)

                // Swaying crimson silk tassel with golden knot bead
                let tasselPivot = SKNode()
                tasselPivot.position = CGPoint(x: 0, y: -13.6)
                tasselPivot.zPosition = 0.9
                pivot.addChild(tasselPivot)

                let tBead = SKShapeNode(circleOfRadius: 1.15)
                tBead.fillColor = goldAccent
                tBead.strokeColor = .clear
                tBead.position = CGPoint(x: 0, y: -0.6)
                tasselPivot.addChild(tBead)

                let tasselPath = CGMutablePath()
                tasselPath.move(to: CGPoint(x: 0, y: -1.4))
                tasselPath.addLine(to: CGPoint(x: -1.4, y: -6.4))
                tasselPath.move(to: CGPoint(x: 0, y: -1.4))
                tasselPath.addLine(to: CGPoint(x: 0, y: -7.0))
                tasselPath.move(to: CGPoint(x: 0, y: -1.4))
                tasselPath.addLine(to: CGPoint(x: 1.4, y: -6.4))
                let tassel = SKShapeNode(path: tasselPath)
                tassel.strokeColor = tasselRed
                tassel.lineWidth = 0.9
                tassel.lineCap = .round
                tasselPivot.addChild(tassel)

                let swayDur = 1.15 + Double(idx % 4) * 0.16
                let sway = SKAction.repeatForever(.sequence([
                    .rotate(toAngle: 0.11, duration: swayDur),
                    .rotate(toAngle: -0.11, duration: swayDur),
                ]))
                tasselPivot.run(.sequence([.wait(forDuration: Double(idx % 5) * 0.18), sway]))

                bulbs.append(GarlandBulb(pivot: pivot, sprite: glow, core: lanternBody, baseColor: col, phase: CGFloat(idx) * 0.92))
                idx += 1
            }
        }
        return (root, bulbs)
    }

    // MARK: 2. Auspicious Kumquat / Peach Blossom Fortune Tree (金桔桃花发财树)

    func makeSpringTree(scale: CGFloat, phase: Double) -> SKNode {
        let root = SKNode()
        root.setScale(scale)

        func addShape(_ s: SKShapeNode, fill: NSColor, stroke: NSColor = .clear, lw: CGFloat = 0, z: CGFloat = 0) {
            s.fillColor = fill
            s.strokeColor = stroke
            s.lineWidth = lw
            s.zPosition = z
            root.addChild(s)
        }

        let vermilion = NSColor(calibratedRed: 0.84, green: 0.13, blue: 0.15, alpha: 1)
        let deepLacquer = NSColor(calibratedRed: 0.58, green: 0.07, blue: 0.10, alpha: 1)
        let gold = NSColor(calibratedRed: 0.98, green: 0.80, blue: 0.24, alpha: 1)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.92, blue: 0.58, alpha: 1)
        let darkGold = NSColor(calibratedRed: 0.76, green: 0.52, blue: 0.12, alpha: 1)
        let trunkWood = NSColor(calibratedRed: 0.42, green: 0.23, blue: 0.12, alpha: 1)
        let barkLight = NSColor(calibratedRed: 0.56, green: 0.34, blue: 0.19, alpha: 1)

        // Vermilion glazed ceramic flower pot (anchor bottom at y = 0)
        let potPath = CGMutablePath()
        potPath.move(to: CGPoint(x: -11.5, y: 0.5))
        potPath.addLine(to: CGPoint(x: 11.5, y: 0.5))
        potPath.addQuadCurve(to: CGPoint(x: 16.2, y: 15.8), control: CGPoint(x: 16.0, y: 7.5))
        potPath.addLine(to: CGPoint(x: -16.2, y: 15.8))
        potPath.addQuadCurve(to: CGPoint(x: -11.5, y: 0.5), control: CGPoint(x: -16.0, y: 7.5))
        potPath.closeSubpath()
        addShape(SKShapeNode(path: potPath), fill: vermilion, stroke: deepLacquer, lw: 0.9, z: 0.6)

        // Subtle ceramic glaze highlight on left curve
        let glazePath = CGMutablePath()
        glazePath.move(to: CGPoint(x: -11.5, y: 3.5))
        glazePath.addQuadCurve(to: CGPoint(x: -12.6, y: 13.5), control: CGPoint(x: -14.2, y: 8.5))
        let glaze = SKShapeNode(path: glazePath)
        glaze.strokeColor = NSColor(calibratedRed: 1.0, green: 0.68, blue: 0.58, alpha: 0.42)
        glaze.lineWidth = 2.0
        glaze.lineCap = .round
        glaze.zPosition = 0.75
        root.addChild(glaze)

        // Gold base band + ornate gold lip collar
        let baseBand = SKShapeNode(rectOf: CGSize(width: 22.5, height: 2.2), cornerRadius: 1.0)
        baseBand.position = CGPoint(x: 0, y: 1.6)
        addShape(baseBand, fill: gold, stroke: darkGold, lw: 0.4, z: 0.85)

        let potRim = SKShapeNode(rectOf: CGSize(width: 34.5, height: 4.0), cornerRadius: 1.8)
        potRim.position = CGPoint(x: 0, y: 16.5)
        addShape(potRim, fill: gold, stroke: darkGold, lw: 0.6, z: 0.95)

        // Diamond gold「福」plaque centered on ceramic pot
        let plaque = SKShapeNode(rectOf: CGSize(width: 9.2, height: 9.2), cornerRadius: 1.0)
        plaque.zRotation = .pi / 4
        plaque.position = CGPoint(x: 0, y: 8.6)
        addShape(plaque, fill: deepLacquer, stroke: gold, lw: 1.1, z: 1.1)

        let fuSprite = SKSpriteNode(texture: SpringArtCache.goldFu())
        fuSprite.size = CGSize(width: 9.0, height: 9.0)
        fuSprite.position = CGPoint(x: 0, y: 8.6)
        fuSprite.zPosition = 1.25
        root.addChild(fuSprite)

        // Lucky accents flanking the pot base (mini gold ingot on left, mini red envelope on right)
        let ingotPath = CGMutablePath()
        ingotPath.move(to: CGPoint(x: -24.5, y: 4.8))
        ingotPath.addQuadCurve(to: CGPoint(x: -14.5, y: 4.8), control: CGPoint(x: -19.5, y: 2.8))
        ingotPath.addQuadCurve(to: CGPoint(x: -16.2, y: 0.8), control: CGPoint(x: -14.8, y: 1.6))
        ingotPath.addLine(to: CGPoint(x: -22.8, y: 0.8))
        ingotPath.addQuadCurve(to: CGPoint(x: -24.5, y: 4.8), control: CGPoint(x: -24.2, y: 1.6))
        ingotPath.closeSubpath()
        addShape(SKShapeNode(path: ingotPath), fill: gold, stroke: darkGold, lw: 0.5, z: 2.1)
        let ingotTop = SKShapeNode(ellipseOf: CGSize(width: 5.5, height: 3.6))
        ingotTop.position = CGPoint(x: -19.5, y: 4.8)
        addShape(ingotTop, fill: brightGold, stroke: darkGold, lw: 0.4, z: 2.05)

        let sidePacket = SKShapeNode(rectOf: CGSize(width: 8.4, height: 10.2), cornerRadius: 1.4)
        sidePacket.position = CGPoint(x: 19.5, y: 5.3)
        sidePacket.zRotation = -0.14
        addShape(sidePacket, fill: vermilion, stroke: gold, lw: 0.65, z: 2.1)
        let sideSeal = SKShapeNode(circleOfRadius: 1.7)
        sideSeal.position = CGPoint(x: 19.5, y: 6.2)
        addShape(sideSeal, fill: gold, z: 2.2)

        // Sculpted wooden trunk & forked branches
        let trunkPath = CGMutablePath()
        trunkPath.move(to: CGPoint(x: -4.2, y: 18))
        trunkPath.addQuadCurve(to: CGPoint(x: -2.4, y: 34), control: CGPoint(x: -3.8, y: 26))
        trunkPath.addLine(to: CGPoint(x: 2.4, y: 34))
        trunkPath.addQuadCurve(to: CGPoint(x: 4.2, y: 18), control: CGPoint(x: 3.6, y: 26))
        trunkPath.closeSubpath()
        addShape(SKShapeNode(path: trunkPath), fill: trunkWood, z: 0.4)

        let branchPath = CGMutablePath()
        branchPath.move(to: CGPoint(x: -1.2, y: 26))
        branchPath.addQuadCurve(to: CGPoint(x: -14, y: 35), control: CGPoint(x: -8, y: 29))
        branchPath.move(to: CGPoint(x: 1.2, y: 27))
        branchPath.addQuadCurve(to: CGPoint(x: 15, y: 37), control: CGPoint(x: 8, y: 31))
        let branches = SKShapeNode(path: branchPath)
        branches.strokeColor = barkLight
        branches.lineWidth = 2.6
        branches.lineCap = .round
        branches.zPosition = 0.45
        root.addChild(branches)

        // Lush tiered rounded auspicious canopy (emerald-jade leaf clouds filling y = 22...74)
        let canopyClusters: [(pos: CGPoint, size: CGSize, col: NSColor, z: CGFloat)] = [
            // Bottom lush tier
            (CGPoint(x: -15, y: 31), CGSize(width: 27, height: 22), NSColor(calibratedRed: 0.08, green: 0.40, blue: 0.24, alpha: 1), 0.8),
            (CGPoint(x: 15,  y: 32), CGSize(width: 27, height: 22), NSColor(calibratedRed: 0.09, green: 0.43, blue: 0.25, alpha: 1), 0.82),
            (CGPoint(x: 0,   y: 33), CGSize(width: 34, height: 24), NSColor(calibratedRed: 0.11, green: 0.48, blue: 0.27, alpha: 1), 0.90),
            // Middle lush tier
            (CGPoint(x: -11, y: 47), CGSize(width: 23, height: 20), NSColor(calibratedRed: 0.11, green: 0.49, blue: 0.28, alpha: 1), 1.05),
            (CGPoint(x: 11,  y: 48), CGSize(width: 23, height: 20), NSColor(calibratedRed: 0.12, green: 0.51, blue: 0.29, alpha: 1), 1.07),
            (CGPoint(x: 0,   y: 50), CGSize(width: 28, height: 22), NSColor(calibratedRed: 0.15, green: 0.56, blue: 0.31, alpha: 1), 1.15),
            // Top crown tier
            (CGPoint(x: 0,   y: 63), CGSize(width: 23, height: 19), NSColor(calibratedRed: 0.18, green: 0.61, blue: 0.34, alpha: 1), 1.30),
        ]
        for cl in canopyClusters {
            let puff = SKShapeNode(ellipseOf: cl.size)
            puff.position = cl.pos
            addShape(puff, fill: cl.col,
                     stroke: NSColor(calibratedRed: 0.05, green: 0.26, blue: 0.14, alpha: 0.55), lw: 0.9, z: cl.z)
            // Soft warm upper-left sunlit leaf highlight
            let hi = SKShapeNode(ellipseOf: CGSize(width: cl.size.width * 0.52, height: cl.size.height * 0.30))
            hi.position = CGPoint(x: cl.pos.x - cl.size.width * 0.12, y: cl.pos.y + cl.size.height * 0.24)
            addShape(hi, fill: NSColor(calibratedRed: 0.42, green: 0.76, blue: 0.42, alpha: 0.30), z: cl.z + 0.04)
        }

        // Glowing golden kumquats (金桔) across the canopy
        let kumquatOrange = NSColor(calibratedRed: 1.00, green: 0.62, blue: 0.08, alpha: 1)
        let kumquatGold = NSColor(calibratedRed: 1.00, green: 0.78, blue: 0.18, alpha: 1)
        let kumquats: [(CGPoint, Bool)] = [
            (CGPoint(x: -18, y: 29), true),
            (CGPoint(x: -7,  y: 26), false),
            (CGPoint(x: 8,   y: 28), true),
            (CGPoint(x: 19,  y: 30), false),
            (CGPoint(x: -14, y: 44), true),
            (CGPoint(x: -2,  y: 41), false),
            (CGPoint(x: 13,  y: 46), true),
            (CGPoint(x: -7,  y: 57), false),
            (CGPoint(x: 6,   y: 59), true),
            (CGPoint(x: 0,   y: 67), true),
        ]
        for (i, (kp, hasHalo)) in kumquats.enumerated() {
            let fruit = SKShapeNode(ellipseOf: CGSize(width: 6.0, height: 6.8))
            fruit.position = kp
            addShape(fruit, fill: i.isMultiple(of: 2) ? kumquatGold : kumquatOrange,
                     stroke: NSColor(calibratedRed: 0.82, green: 0.38, blue: 0.04, alpha: 0.65), lw: 0.55, z: 2.1)
            let spec = SKShapeNode(circleOfRadius: 1.1)
            spec.position = CGPoint(x: kp.x - 1.1, y: kp.y + 1.3)
            addShape(spec, fill: NSColor(calibratedRed: 1.0, green: 0.98, blue: 0.82, alpha: 0.92), z: 2.2)

            if hasHalo, let bt = bulbTex {
                let g = SKSpriteNode(texture: bt)
                g.size = CGSize(width: 14, height: 14)
                g.color = kumquatGold
                g.colorBlendFactor = 1.0
                g.alpha = 0.62
                g.blendMode = .add
                g.position = kp
                g.zPosition = 2.02
                root.addChild(g)
                let tw = SKAction.repeatForever(.sequence([
                    .fadeAlpha(to: 0.24, duration: 0.68 + Double(i % 3) * 0.18),
                    .fadeAlpha(to: 0.88, duration: 0.68 + Double(i % 3) * 0.18),
                ]))
                g.run(.sequence([.wait(forDuration: phase + Double(i) * 0.19), tw]))
            }
        }

        // Delicate 5-petal pink plum / peach blossoms dotted on outer foliage
        let blossomPts: [CGPoint] = [
            CGPoint(x: -22, y: 36),
            CGPoint(x: 21,  y: 38),
            CGPoint(x: -16, y: 52),
            CGPoint(x: 16,  y: 54),
            CGPoint(x: -10, y: 65),
            CGPoint(x: 10,  y: 66),
            CGPoint(x: 1,   y: 33),
        ]
        let petalPink = NSColor(calibratedRed: 1.00, green: 0.64, blue: 0.74, alpha: 0.96)
        let petalDeep = NSColor(calibratedRed: 0.94, green: 0.34, blue: 0.48, alpha: 0.92)
        for (i, bp) in blossomPts.enumerated() {
            let fl = SKNode()
            fl.position = bp
            fl.zPosition = 2.35
            for pIdx in 0..<5 {
                let a = CGFloat(pIdx) * (.pi * 2 / 5)
                let pet = SKShapeNode(circleOfRadius: 2.1)
                pet.fillColor = i.isMultiple(of: 2) ? petalPink : petalDeep
                pet.strokeColor = NSColor(white: 1, alpha: 0.45)
                pet.lineWidth = 0.35
                pet.position = CGPoint(x: cos(a) * 2.2, y: sin(a) * 2.2)
                fl.addChild(pet)
            }
            let center = SKShapeNode(circleOfRadius: 1.2)
            center.fillColor = brightGold
            center.strokeColor = .clear
            center.zPosition = 0.2
            fl.addChild(center)
            root.addChild(fl)
        }

        // Tiny hanging crimson red packets & golden wish tags swaying gently
        let hangTags: [(CGPoint, Bool)] = [
            (CGPoint(x: -23, y: 26), true),
            (CGPoint(x: 23,  y: 27), false),
            (CGPoint(x: -17, y: 40), false),
            (CGPoint(x: 17,  y: 42), true),
        ]
        for (i, (hp, isEnvelope)) in hangTags.enumerated() {
            let tagPivot = SKNode()
            tagPivot.position = hp
            tagPivot.zPosition = 2.45
            let cord = SKShapeNode(rectOf: CGSize(width: 0.8, height: 3.0))
            cord.fillColor = gold
            cord.strokeColor = .clear
            cord.position = CGPoint(x: 0, y: -1.5)
            tagPivot.addChild(cord)

            if isEnvelope {
                let env = SKShapeNode(rectOf: CGSize(width: 5.2, height: 6.8), cornerRadius: 0.9)
                env.fillColor = vermilion
                env.strokeColor = gold
                env.lineWidth = 0.55
                env.position = CGPoint(x: 0, y: -6.0)
                tagPivot.addChild(env)
                let dot = SKShapeNode(circleOfRadius: 0.9)
                dot.fillColor = gold; dot.strokeColor = .clear
                dot.position = CGPoint(x: 0, y: -5.4)
                tagPivot.addChild(dot)
            } else {
                let wish = SKShapeNode(rectOf: CGSize(width: 3.6, height: 7.4), cornerRadius: 0.8)
                wish.fillColor = gold
                wish.strokeColor = vermilion
                wish.lineWidth = 0.55
                wish.position = CGPoint(x: 0, y: -6.2)
                tagPivot.addChild(wish)
                let tassel = SKShapeNode(rectOf: CGSize(width: 1.2, height: 3.2))
                tassel.fillColor = vermilion; tassel.strokeColor = .clear
                tassel.position = CGPoint(x: 0, y: -11.0)
                tagPivot.addChild(tassel)
            }
            let sway = SKAction.repeatForever(.sequence([
                .rotate(toAngle: 0.14, duration: 1.05 + Double(i) * 0.14),
                .rotate(toAngle: -0.14, duration: 1.05 + Double(i) * 0.14),
            ]))
            tagPivot.run(.sequence([.wait(forDuration: phase + Double(i) * 0.2), sway]))
            root.addChild(tagPivot)
        }

        // Crowning golden-crimson auspicious Chinese knot topper (pulsing gently with phase)
        let crown = SKNode()
        crown.position = CGPoint(x: 0, y: 75.5)
        crown.zPosition = 2.6
        if let bt = bulbTex {
            let aura = SKSpriteNode(texture: bt)
            aura.size = CGSize(width: 22, height: 22)
            aura.color = gold
            aura.colorBlendFactor = 1.0
            aura.blendMode = .add
            aura.alpha = 0.72
            aura.zPosition = -0.2
            crown.addChild(aura)
        }
        let knotBody = SKShapeNode(rectOf: CGSize(width: 7.6, height: 7.6), cornerRadius: 1.4)
        knotBody.zRotation = .pi / 4
        knotBody.fillColor = vermilion
        knotBody.strokeColor = brightGold
        knotBody.lineWidth = 1.1
        crown.addChild(knotBody)
        let jewel = SKShapeNode(circleOfRadius: 2.1)
        jewel.fillColor = brightGold
        jewel.strokeColor = .clear
        jewel.zPosition = 0.2
        crown.addChild(jewel)
        root.addChild(crown)
        let pulse = SKAction.repeatForever(.sequence([
            .scale(to: 1.14, duration: 0.9),
            .scale(to: 0.94, duration: 0.9),
        ]))
        crown.run(.sequence([.wait(forDuration: phase), pulse]))

        return root
    }

    // MARK: 3. Chinese New Year Parade Floats / Lion-Dance Plows (新春花车铲雪车)

    /// 4 Chinese New Year parade floats facing +x (caller flips xScale = -scale to drive right-to-left).
    /// 0: 朱砂金狮  1: 祥云玉狮  2: 锦鲤福车  3: 瑞雪花灯
    func makeSpringPlow(style: Int = 0) -> (SKNode, SKShapeNode) {
        let s = ((style % 4) + 4) % 4
        let n = SKNode()

        func shape(_ node: SKShapeNode, _ fill: NSColor, _ pos: CGPoint,
                   stroke: NSColor = .clear, lw: CGFloat = 0, z: CGFloat = 0) -> SKShapeNode {
            node.fillColor = fill
            node.strokeColor = stroke
            node.lineWidth = lw
            node.position = pos
            node.zPosition = z
            return node
        }

        let (bodyMain, bodyTrim, accentCol, glowCol, bladeCol, bladeEdgeCol): (NSColor, NSColor, NSColor, NSColor, NSColor, NSColor) = {
            switch s {
            case 1: // 祥云玉狮
                return (NSColor(calibratedRed: 0.14, green: 0.62, blue: 0.48, alpha: 1),
                        NSColor(calibratedRed: 0.98, green: 0.82, blue: 0.30, alpha: 1),
                        NSColor(calibratedRed: 0.96, green: 0.95, blue: 0.90, alpha: 1),
                        NSColor(calibratedRed: 0.52, green: 0.96, blue: 0.78, alpha: 1),
                        NSColor(calibratedRed: 0.96, green: 0.82, blue: 0.34, alpha: 1),
                        NSColor(calibratedRed: 0.12, green: 0.48, blue: 0.38, alpha: 1))
            case 2: // 锦鲤福车
                return (NSColor(calibratedRed: 0.96, green: 0.34, blue: 0.16, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.84, blue: 0.30, alpha: 1),
                        NSColor(calibratedRed: 0.99, green: 0.96, blue: 0.90, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.68, blue: 0.24, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.82, blue: 0.32, alpha: 1),
                        NSColor(calibratedRed: 0.78, green: 0.22, blue: 0.10, alpha: 1))
            case 3: // 瑞雪花灯
                return (NSColor(calibratedRed: 0.78, green: 0.12, blue: 0.18, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.84, blue: 0.34, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.90, blue: 0.56, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.78, blue: 0.26, alpha: 1),
                        NSColor(calibratedRed: 0.98, green: 0.84, blue: 0.38, alpha: 1),
                        NSColor(calibratedRed: 0.68, green: 0.10, blue: 0.14, alpha: 1))
            default: // 0 朱砂金狮
                return (NSColor(calibratedRed: 0.86, green: 0.14, blue: 0.16, alpha: 1),
                        NSColor(calibratedRed: 0.98, green: 0.80, blue: 0.24, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.92, blue: 0.66, alpha: 1),
                        NSColor(calibratedRed: 1.00, green: 0.76, blue: 0.20, alpha: 1),
                        NSColor(calibratedRed: 0.98, green: 0.80, blue: 0.26, alpha: 1),
                        NSColor(calibratedRed: 0.70, green: 0.44, blue: 0.08, alpha: 1))
            }
        }()

        let crimson = NSColor(calibratedRed: 0.86, green: 0.13, blue: 0.16, alpha: 1)
        let darkWood = NSColor(calibratedRed: 0.32, green: 0.11, blue: 0.08, alpha: 1)
        let goldBright = NSColor(calibratedRed: 1.00, green: 0.92, blue: 0.56, alpha: 1)

        // Rear cargo deck & festive decorations
        if s == 3 {
            // 瑞雪花灯: Glowing hexagonal palace-lantern pavilion on sleigh runners
            let deck = shape(SKShapeNode(rectOf: CGSize(width: 54, height: 7), cornerRadius: 2.5),
                             bodyMain, CGPoint(x: -4, y: 11), stroke: bodyTrim, lw: 0.9, z: 2)
            n.addChild(deck)

            // Illuminated lantern pavilion body
            let pav = shape(SKShapeNode(rectOf: CGSize(width: 30, height: 17), cornerRadius: 3.5),
                            NSColor(calibratedRed: 1.0, green: 0.86, blue: 0.44, alpha: 0.96),
                            CGPoint(x: -7, y: 22), stroke: bodyMain, lw: 1.6, z: 2.5)
            n.addChild(pav)
            // Warm glowing lattice pillars
            for lx in [-16.0, -7.0, 2.0] as [CGFloat] {
                n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 1.8, height: 16)), bodyMain, CGPoint(x: lx, y: 22), z: 3.0))
            }
            // Upturned golden pagoda roof eaves
            let roofP = CGMutablePath()
            roofP.move(to: CGPoint(x: -28, y: 31.5))
            roofP.addQuadCurve(to: CGPoint(x: -7, y: 39.5), control: CGPoint(x: -18, y: 32.5))
            roofP.addQuadCurve(to: CGPoint(x: 14, y: 31.5), control: CGPoint(x: 4, y: 32.5))
            roofP.addLine(to: CGPoint(x: 10, y: 29.5))
            roofP.addLine(to: CGPoint(x: -24, y: 29.5))
            roofP.closeSubpath()
            n.addChild(shape(SKShapeNode(path: roofP), bodyMain, .zero, stroke: bodyTrim, lw: 1.1, z: 3.6))

            // Hanging mini tassels at eaves + glowing jewel finial
            for ex in [-24.0, 10.0] as [CGFloat] {
                n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 1.4, height: 5.5), cornerRadius: 0.6), crimson, CGPoint(x: ex, y: 27.5), z: 3.8))
            }
            let lanternGlow = shape(SKShapeNode(circleOfRadius: 8.5), glowCol.withAlphaComponent(0.36), CGPoint(x: -7, y: 22), z: 2.1)
            lanternGlow.glowWidth = 6.0
            n.addChild(lanternGlow)
            lanternGlow.run(.repeatForever(.sequence([.fadeAlpha(to: 0.92, duration: 0.45), .fadeAlpha(to: 0.30, duration: 0.45)])))

            // Front curved prow head
            let prow = shape(SKShapeNode(rectOf: CGSize(width: 16, height: 15), cornerRadius: 4.5),
                             bodyMain, CGPoint(x: 17, y: 18), stroke: bodyTrim, lw: 0.9, z: 2.6)
            n.addChild(prow)
            n.addChild(shape(SKShapeNode(circleOfRadius: 3.2), glowCol, CGPoint(x: 20, y: 20), stroke: bodyTrim, lw: 0.6, z: 3.2))

            // Golden upturned auspicious cloud sleigh runners (y = 0...8)
            let runner = CGMutablePath()
            runner.move(to: CGPoint(x: -35, y: 1.8))
            runner.addLine(to: CGPoint(x: 24, y: 1.8))
            runner.addQuadCurve(to: CGPoint(x: 31, y: 8.5), control: CGPoint(x: 30, y: 1.8))
            let rNode = SKShapeNode(path: runner)
            rNode.strokeColor = bodyTrim
            rNode.lineWidth = 3.2
            rNode.lineCap = .round
            rNode.zPosition = 4
            n.addChild(rNode)
            for sx in [-20.0, 14.0] as [CGFloat] {
                n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 3.0, height: 6.5), cornerRadius: 1.0), bodyTrim, CGPoint(x: sx, y: 5.2), z: 3))
            }
        } else {
            // Styles 0, 1, 2: Festive wheeled parade floats
            // Cargo load in rear bed (gold ingots / lucky drum / koi dorsal fin)
            if s == 2 {
                // Sweeping translucent golden koi tail fin rising at the rear
                let tailFin = CGMutablePath()
                tailFin.move(to: CGPoint(x: -31, y: 18))
                tailFin.addQuadCurve(to: CGPoint(x: -41, y: 31), control: CGPoint(x: -39, y: 23))
                tailFin.addQuadCurve(to: CGPoint(x: -29, y: 25), control: CGPoint(x: -33, y: 28))
                tailFin.addQuadCurve(to: CGPoint(x: -39, y: 12), control: CGPoint(x: -38, y: 16))
                tailFin.closeSubpath()
                n.addChild(shape(SKShapeNode(path: tailFin), bodyTrim.withAlphaComponent(0.92), .zero, stroke: goldBright, lw: 0.6, z: 1.2))
                // Lucky red envelopes stacked in koi float
                n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 9, height: 10), cornerRadius: 1.5), crimson, CGPoint(x: -22, y: 27), stroke: bodyTrim, lw: 0.7, z: 1.2))
                n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 9, height: 11), cornerRadius: 1.5), bodyTrim, CGPoint(x: -11, y: 27.5), stroke: crimson, lw: 0.7, z: 1.3))
            } else {
                // Gleaming gold ingots & festive parade drum in rear bed
                for (ix, iy) in [(-24.0, 26.0), (-12.0, 27.0)] as [(CGFloat, CGFloat)] {
                    let ing = CGMutablePath()
                    ing.move(to: CGPoint(x: ix - 6.5, y: iy + 1.5))
                    ing.addQuadCurve(to: CGPoint(x: ix + 6.5, y: iy + 1.5), control: CGPoint(x: ix, y: iy - 0.5))
                    ing.addQuadCurve(to: CGPoint(x: ix + 4.5, y: iy - 3.0), control: CGPoint(x: ix + 6.0, y: iy - 2.0))
                    ing.addLine(to: CGPoint(x: ix - 4.5, y: iy - 3.0))
                    ing.addQuadCurve(to: CGPoint(x: ix - 6.5, y: iy + 1.5), control: CGPoint(x: ix - 6.0, y: iy - 2.0))
                    ing.closeSubpath()
                    n.addChild(shape(SKShapeNode(path: ing), bodyTrim, .zero, stroke: bladeEdgeCol, lw: 0.5, z: 1.3))
                    n.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 6.5, height: 4.2)), goldBright, CGPoint(x: ix, y: iy + 1.8), z: 1.2))
                }
            }

            // Rear parade float bed
            n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 33, height: 15.5), cornerRadius: 3.5),
                             bodyMain, CGPoint(x: -18, y: 16), stroke: bodyTrim, lw: 0.9, z: 2))
            // Gold upper & lower trim rails
            n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 32, height: 2.2), cornerRadius: 1), bodyTrim, CGPoint(x: -18, y: 22.8), z: 2.8))

            // Style-specific side motifs
            if s == 2 {
                // Koi golden fish scales + Fu medallion
                for sx in [-27.0, -19.0, -11.0] as [CGFloat] {
                    let sc = SKShapeNode(circleOfRadius: 3.6)
                    sc.fillColor = accentCol.withAlphaComponent(0.32)
                    sc.strokeColor = bodyTrim
                    sc.lineWidth = 0.85
                    sc.position = CGPoint(x: sx, y: 15.5)
                    sc.zPosition = 2.9
                    n.addChild(sc)
                }
            } else {
                // Auspicious cloud scroll + diamond Fu emblem on side
                let fuDia = shape(SKShapeNode(rectOf: CGSize(width: 8.2, height: 8.2), cornerRadius: 1.0),
                                  crimson, CGPoint(x: -18, y: 15.5), stroke: bodyTrim, lw: 0.9, z: 3.0)
                fuDia.zRotation = .pi / 4
                n.addChild(fuDia)
                let fuSp = SKSpriteNode(texture: SpringArtCache.goldFu())
                fuSp.size = CGSize(width: 7.5, height: 7.5)
                fuSp.position = CGPoint(x: -18, y: 15.5)
                fuSp.zPosition = 3.2
                n.addChild(fuSp)
                for cx in [-28.0, -8.0] as [CGFloat] {
                    n.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 6.5, height: 3.5)), accentCol, CGPoint(x: cx, y: 15.5), z: 2.9))
                }
            }

            // Cab (Lion-Dance Head for styles 0 & 1, Lucky Koi Head for style 2)
            n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 24, height: 21), cornerRadius: 5.5),
                             bodyMain, CGPoint(x: 11, y: 19), stroke: bodyTrim, lw: 0.9, z: 2.2))

            if s == 2 {
                // Koi smiling head front + flowing golden whiskers
                n.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 11, height: 8.5)), accentCol, CGPoint(x: 16, y: 18), z: 3.0))
                n.addChild(shape(SKShapeNode(circleOfRadius: 2.5), .white, CGPoint(x: 16, y: 22.5), z: 3.3))
                n.addChild(shape(SKShapeNode(circleOfRadius: 1.4), NSColor(white: 0.1, alpha: 1), CGPoint(x: 16.8, y: 22.5), z: 3.5))
                let whisk = CGMutablePath()
                whisk.move(to: CGPoint(x: 22, y: 16.5))
                whisk.addQuadCurve(to: CGPoint(x: 28, y: 11), control: CGPoint(x: 27, y: 16))
                let wn = SKShapeNode(path: whisk)
                wn.strokeColor = bodyTrim; wn.lineWidth = 1.4; wn.lineCap = .round; wn.zPosition = 3.6
                n.addChild(wn)
            } else {
                // Lion-Dance festive head cab: fluffy mane ruff, wide bright eye, forehead mirror, pom-pom
                for my in [13.0, 18.5, 24.0] as [CGFloat] {
                    n.addChild(shape(SKShapeNode(circleOfRadius: 4.0), accentCol, CGPoint(x: 0.5, y: my), stroke: bodyTrim, lw: 0.6, z: 2.9))
                }
                // Expressive lion eye + golden brow
                n.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 6.4, height: 5.4)), .white, CGPoint(x: 14.5, y: 22.2), stroke: darkWood, lw: 0.5, z: 3.2))
                n.addChild(shape(SKShapeNode(circleOfRadius: 1.8), NSColor(white: 0.10, alpha: 1), CGPoint(x: 15.8, y: 22.2), z: 3.4))
                n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 7.0, height: 2.0), cornerRadius: 1.0), bodyTrim, CGPoint(x: 14.5, y: 26.2), z: 3.5))
                // Snout & forehead jewel
                n.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 6.0, height: 4.2)), bodyTrim, CGPoint(x: 22, y: 16.5), z: 3.3))
                n.addChild(shape(SKShapeNode(circleOfRadius: 2.2), goldBright, CGPoint(x: 20, y: 26.5), stroke: crimson, lw: 0.6, z: 3.6))
            }

            // Glowing roof lantern finial (replaces industrial beacon)
            let roofGlow = shape(SKShapeNode(circleOfRadius: 6.8), glowCol.withAlphaComponent(0.38), CGPoint(x: 11, y: 34), z: 4.0)
            roofGlow.glowWidth = 4.8
            n.addChild(roofGlow)
            n.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 6.6, height: 5.4)), crimson, CGPoint(x: 11, y: 33.2), stroke: bodyTrim, lw: 0.7, z: 4.6))
            n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 3.6, height: 1.4), cornerRadius: 0.5), bodyTrim, CGPoint(x: 11, y: 36.2), z: 4.8))
            roofGlow.run(.repeatForever(.sequence([.fadeAlpha(to: 0.95, duration: 0.28),
                                                   .fadeAlpha(to: 0.20, duration: 0.28)])))

            // Chassis beam & rotating red-gold spoked wheels (radius 5.5 at y = 5.5 -> bottom touches y = 0!)
            n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 60, height: 5.0), cornerRadius: 2.0), darkWood, CGPoint(x: -4, y: 7), stroke: bodyTrim, lw: 0.5, z: 3))
            for wx in [-20.0, 14.0] as [CGFloat] {
                let w = SKNode()
                w.position = CGPoint(x: wx, y: 5.5)
                w.zPosition = 4
                w.addChild(shape(SKShapeNode(circleOfRadius: 5.5), darkWood, .zero, stroke: bodyTrim, lw: 1.1))
                w.addChild(shape(SKShapeNode(circleOfRadius: 2.4), bodyTrim, .zero, z: 1))
                w.addChild(shape(SKShapeNode(rectOf: CGSize(width: 8.6, height: 1.1)), bodyTrim, .zero, z: 0.6))
                w.addChild(shape(SKShapeNode(rectOf: CGSize(width: 1.1, height: 8.6)), bodyTrim, .zero, z: 0.6))
                w.run(.repeatForever(.rotate(byAngle: -.pi * 2, duration: 0.45 / Double(max(0.5, Cfg.plowSpeedScale)))))
                n.addChild(w)
            }
        }

        // Front ornate gold snow-clearing bumper & curved blade (exact x = 29...39 alignment for pushWave at x = 37)
        n.addChild(shape(SKShapeNode(rectOf: CGSize(width: 14, height: 3.5), cornerRadius: 1.5), bladeEdgeCol, CGPoint(x: 28, y: 6), z: 2))
        let bladePath = CGMutablePath()
        bladePath.move(to: CGPoint(x: 32, y: 18.5))
        bladePath.addQuadCurve(to: CGPoint(x: 39, y: 0.5), control: CGPoint(x: 34, y: 7))
        bladePath.addLine(to: CGPoint(x: 35, y: 0.5))
        bladePath.addQuadCurve(to: CGPoint(x: 29, y: 17.5), control: CGPoint(x: 31, y: 7))
        bladePath.closeSubpath()
        let blade = shape(SKShapeNode(path: bladePath), bladeCol, .zero, stroke: bladeEdgeCol, lw: 0.9, z: 4)
        n.addChild(blade)

        // Warm lantern-lit snow ridge wave pushed in front of blade
        let wave = SKShapeNode()
        wave.fillColor = NSColor(calibratedRed: 1.0, green: 0.985, blue: 0.95, alpha: 0.97)
        wave.strokeColor = NSColor(calibratedRed: 0.98, green: 0.80, blue: 0.46, alpha: 0.72)
        wave.lineWidth = 0.7
        wave.zPosition = 5
        n.addChild(wave)

        // Lively parade float vibration bounce
        n.run(.repeatForever(.sequence([.moveBy(x: 0, y: 0.85, duration: 0.09),
                                        .moveBy(x: 0, y: -0.85, duration: 0.09)])))
        return (n, wave)
    }

    // MARK: 4. Auspicious Golden Dragon & Fortune God Flyby (瑞雪金龙与财神爷)

    func makeSpringFlyby(withFortuneGod: Bool) -> SKNode {
        let n = SKNode()
        let rig = SKNode()
        n.addChild(rig)

        func shape(_ s: SKShapeNode, _ fill: NSColor, _ pos: CGPoint,
                   stroke: NSColor = .clear, lw: CGFloat = 0, z: CGFloat = 0) -> SKShapeNode {
            s.fillColor = fill
            s.strokeColor = stroke
            s.lineWidth = lw
            s.position = pos
            s.zPosition = z
            return s
        }

        let crimson = NSColor(calibratedRed: 0.88, green: 0.12, blue: 0.15, alpha: 1)
        let deepRed = NSColor(calibratedRed: 0.64, green: 0.07, blue: 0.10, alpha: 1)
        let gold = NSColor(calibratedRed: 0.98, green: 0.78, blue: 0.22, alpha: 1)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.92, blue: 0.56, alpha: 1)
        let darkGold = NSColor(calibratedRed: 0.74, green: 0.48, blue: 0.10, alpha: 1)
        let cloudCream = NSColor(calibratedRed: 1.00, green: 0.96, blue: 0.86, alpha: 0.94)
        let cloudGold = NSColor(calibratedRed: 1.00, green: 0.84, blue: 0.42, alpha: 0.90)
        let jade = NSColor(calibratedRed: 0.16, green: 0.78, blue: 0.56, alpha: 1)

        // Helper for stylized golden auspicious cloud (祥云)
        func makeCloud(width: CGFloat, height: CGFloat, alpha: CGFloat = 0.92) -> SKNode {
            let c = SKNode()
            let puffs: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                (-width * 0.28, -height * 0.06, width * 0.42, height * 0.68),
                (0,             height * 0.10,  width * 0.54, height * 0.84),
                (width * 0.28,  -height * 0.04, width * 0.42, height * 0.66),
            ]
            for (px, py, pw, ph) in puffs {
                c.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: pw, height: ph)),
                                 cloudCream.withAlphaComponent(alpha), CGPoint(x: px, y: py),
                                 stroke: cloudGold.withAlphaComponent(alpha), lw: 1.1, z: 0))
            }
            // Inner golden scroll curl
            let curl = CGMutablePath()
            curl.move(to: CGPoint(x: -width * 0.26, y: -height * 0.08))
            curl.addQuadCurve(to: CGPoint(x: width * 0.18, y: -height * 0.06), control: CGPoint(x: 0, y: height * 0.18))
            let cn = SKShapeNode(path: curl)
            cn.strokeColor = gold.withAlphaComponent(0.82)
            cn.lineWidth = 1.4
            cn.lineCap = .round
            cn.zPosition = 0.4
            c.addChild(cn)
            return c
        }

        // Sinuous Golden-Crimson Chinese Dragon weaving along an S-curve
        let segCount = withFortuneGod ? 9 : 11
        let startX: CGFloat = withFortuneGod ? -16 : -108
        let endX: CGFloat = withFortuneGod ? 116 : 106
        let spanX = endX - startX

        // Swirling auspicious clouds beneath dragon coils
        let cloudPositions: [(CGPoint, CGFloat, CGFloat)] = withFortuneGod
            ? [(CGPoint(x: 20, y: -14), 56, 22), (CGPoint(x: 84, y: -8), 52, 20)]
            : [(CGPoint(x: -66, y: -14), 56, 22), (CGPoint(x: 8, y: -16), 62, 24), (CGPoint(x: 78, y: -10), 50, 20)]
        for (idx, (cp, cw, ch)) in cloudPositions.enumerated() {
            let cl = makeCloud(width: cw, height: ch, alpha: 0.88)
            cl.position = cp
            cl.zPosition = idx.isMultiple(of: 2) ? 0.4 : 2.6
            rig.addChild(cl)
        }

        // Flaming dragon tail plume at startX
        let tailPivot = SKNode()
        tailPivot.position = CGPoint(x: startX - 6, y: sin(0) * 14)
        tailPivot.zPosition = 1.0
        let tailP = CGMutablePath()
        tailP.move(to: CGPoint(x: 4, y: 0))
        tailP.addQuadCurve(to: CGPoint(x: -24, y: 12), control: CGPoint(x: -10, y: 14))
        tailP.addQuadCurve(to: CGPoint(x: -15, y: 1), control: CGPoint(x: -19, y: 5))
        tailP.addQuadCurve(to: CGPoint(x: -26, y: -9), control: CGPoint(x: -20, y: -8))
        tailP.addQuadCurve(to: CGPoint(x: 4, y: -4), control: CGPoint(x: -9, y: -10))
        tailP.closeSubpath()
        tailPivot.addChild(shape(SKShapeNode(path: tailP), gold, .zero, stroke: crimson, lw: 1.0, z: 0))
        tailPivot.run(.repeatForever(.sequence([
            .rotate(toAngle: 0.16, duration: 0.34),
            .rotate(toAngle: -0.16, duration: 0.34),
        ])))
        rig.addChild(tailPivot)

        // Articulated undulating dragon body segments
        for i in 0..<segCount {
            let frac = CGFloat(i) / CGFloat(max(1, segCount - 1))
            let sx = startX + frac * spanX
            let baseY = sin(frac * .pi * 2.1) * 13.0 + 4.0
            let radius = 10.5 + sin(frac * .pi) * 6.0

            let seg = SKNode()
            seg.position = CGPoint(x: sx, y: baseY)
            seg.zPosition = 1.2 + frac * 0.8

            // Dorsal golden flame crest
            let spine = CGMutablePath()
            spine.move(to: CGPoint(x: -radius * 0.45, y: radius * 0.72))
            spine.addLine(to: CGPoint(x: -radius * 0.1, y: radius * 1.42))
            spine.addLine(to: CGPoint(x: radius * 0.45, y: radius * 0.72))
            spine.closeSubpath()
            seg.addChild(shape(SKShapeNode(path: spine), gold, .zero, stroke: darkGold, lw: 0.5, z: -0.1))

            // Crimson scaled body + golden belly plate
            seg.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: radius * 2.35, height: radius * 1.82)),
                               i.isMultiple(of: 2) ? crimson : NSColor(calibratedRed: 0.94, green: 0.18, blue: 0.16, alpha: 1),
                               .zero, stroke: darkGold, lw: 0.7, z: 0.1))
            seg.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: radius * 1.75, height: radius * 0.78)),
                               brightGold, CGPoint(x: 0, y: -radius * 0.42), z: 0.25))
            // Shimmering scale arc
            let arc = SKShapeNode(circleOfRadius: radius * 0.45)
            arc.fillColor = .clear
            arc.strokeColor = gold.withAlphaComponent(0.75)
            arc.lineWidth = 1.0
            arc.position = CGPoint(x: -radius * 0.1, y: radius * 0.12)
            arc.zPosition = 0.35
            seg.addChild(arc)

            // Stylized dragon claws on front & rear torso segments
            if i == 2 || i == segCount - 2 {
                let claw = SKNode()
                claw.position = CGPoint(x: 2, y: -radius * 0.75)
                claw.zPosition = 0.45
                claw.addChild(shape(SKShapeNode(rectOf: CGSize(width: 4.5, height: 11), cornerRadius: 2), crimson, CGPoint(x: 0, y: -4)))
                for dx in [-3.0, 0.0, 3.0] as [CGFloat] {
                    claw.addChild(shape(SKShapeNode(circleOfRadius: 1.4), brightGold, CGPoint(x: dx, y: -9.5), z: 0.2))
                }
                seg.addChild(claw)
            }

            // Undulating wave motion per segment
            let phaseDelay = Double(segCount - i) * 0.08
            let wave = SKAction.repeatForever(.sequence([
                .moveBy(x: 0, y: 7.5, duration: 0.36),
                .moveBy(x: 0, y: -7.5, duration: 0.36),
            ]))
            seg.run(.sequence([.wait(forDuration: phaseDelay), wave]))
            rig.addChild(seg)
        }

        // Majestic Chinese Dragon Head at front (+x)
        let head = SKNode()
        head.position = CGPoint(x: endX + 14, y: 12)
        head.zPosition = 2.4

        // Crimson-gold mane tufts behind head
        for (my, ang) in [(11.0, 0.45), (3.0, 0.15), (-5.0, -0.25)] as [(CGFloat, CGFloat)] {
            let tuft = shape(SKShapeNode(ellipseOf: CGSize(width: 18, height: 7.5)), gold, CGPoint(x: -11, y: my), stroke: crimson, lw: 0.7, z: -0.2)
            tuft.zRotation = ang
            head.addChild(tuft)
        }

        // Golden curved antlers
        for bx in [-4.0, 2.0] as [CGFloat] {
            let ant = CGMutablePath()
            ant.move(to: CGPoint(x: bx, y: 11))
            ant.addQuadCurve(to: CGPoint(x: bx - 10, y: 27), control: CGPoint(x: bx - 2, y: 20))
            ant.move(to: CGPoint(x: bx - 4, y: 19))
            ant.addLine(to: CGPoint(x: bx + 2, y: 24))
            let an = SKShapeNode(path: ant)
            an.strokeColor = brightGold
            an.lineWidth = 2.4
            an.lineCap = .round
            an.zPosition = -0.1
            head.addChild(an)
        }

        // Sculpted dragon skull & snout
        head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 28, height: 22)), crimson, CGPoint(x: 0, y: 2), stroke: darkGold, lw: 0.9, z: 0.2))
        head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 22, height: 13)),
                            NSColor(calibratedRed: 0.95, green: 0.22, blue: 0.18, alpha: 1),
                            CGPoint(x: 15, y: 0), stroke: gold, lw: 0.8, z: 0.35))
        // Lower jaw + bright fangs
        head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 17, height: 7.5)), gold, CGPoint(x: 12, y: -6.5), z: 0.25))
        head.addChild(shape(SKShapeNode(circleOfRadius: 1.6), .white, CGPoint(x: 19, y: -4.2), z: 0.45))

        // Luminous amber-jade dragon eye + imperial golden brow
        head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 7.2, height: 5.5)), brightGold, CGPoint(x: 6, y: 6.5), stroke: deepRed, lw: 0.6, z: 0.6))
        head.addChild(shape(SKShapeNode(circleOfRadius: 2.0), jade, CGPoint(x: 7.2, y: 6.5), z: 0.7))
        head.addChild(shape(SKShapeNode(circleOfRadius: 0.9), NSColor(white: 0.08, alpha: 1), CGPoint(x: 7.6, y: 6.5), z: 0.8))
        let brow = SKShapeNode(rectOf: CGSize(width: 9.5, height: 2.5), cornerRadius: 1.2)
        brow.zRotation = 0.22
        head.addChild(shape(brow, gold, CGPoint(x: 5, y: 10.8), z: 0.85))

        // Nostril puff
        head.addChild(shape(SKShapeNode(circleOfRadius: 2.4), gold, CGPoint(x: 23, y: 3.5), z: 0.6))

        // Two long graceful animated golden dragon whiskers
        for (idx, wy) in [(-1.0, 0.0), (2.5, 0.25)] as [(CGFloat, Double)] {
            let wPivot = SKNode()
            wPivot.position = CGPoint(x: 21, y: wy)
            wPivot.zPosition = 0.9
            let wp = CGMutablePath()
            wp.move(to: .zero)
            wp.addCurve(to: CGPoint(x: -18, y: idx < 0 ? -16 : 13),
                        control1: CGPoint(x: 10, y: idx < 0 ? -10 : 12),
                        control2: CGPoint(x: -4, y: idx < 0 ? -18 : 16))
            let wn = SKShapeNode(path: wp)
            wn.strokeColor = brightGold
            wn.lineWidth = 1.6
            wn.lineCap = .round
            wPivot.addChild(wn)
            wPivot.run(.repeatForever(.sequence([
                .rotate(toAngle: 0.14, duration: 0.42 + wy),
                .rotate(toAngle: -0.14, duration: 0.42 + wy),
            ])))
            head.addChild(wPivot)
        }
        head.run(.repeatForever(.sequence([.moveBy(x: 0, y: 5.5, duration: 0.36),
                                            .moveBy(x: 0, y: -5.5, duration: 0.36)])))
        rig.addChild(head)

        // Glowing Flaming Dragon Pearl (火珠) floating ahead of snout
        let pearl = SKNode()
        pearl.position = CGPoint(x: endX + 54, y: 16)
        pearl.zPosition = 2.8
        let pAura = shape(SKShapeNode(circleOfRadius: 11.5),
                          NSColor(calibratedRed: 1.0, green: 0.56, blue: 0.18, alpha: 0.34), .zero, z: -0.1)
        pAura.glowWidth = 8.0
        pearl.addChild(pAura)
        pearl.addChild(shape(SKShapeNode(circleOfRadius: 6.2),
                             NSColor(calibratedRed: 1.0, green: 0.32, blue: 0.16, alpha: 1), .zero, stroke: brightGold, lw: 1.2, z: 0.2))
        pearl.addChild(shape(SKShapeNode(circleOfRadius: 2.8), brightGold, CGPoint(x: -1.2, y: 1.2), z: 0.4))
        pearl.run(.repeatForever(.sequence([
            .group([.moveBy(x: 0, y: 5, duration: 0.45), .scale(to: 1.12, duration: 0.45)]),
            .group([.moveBy(x: 0, y: -5, duration: 0.45), .scale(to: 0.94, duration: 0.45)]),
        ])))
        rig.addChild(pearl)

        // When withFortuneGod: Auspicious Golden Cloud Chariot + Fortune God (财神爷)
        if withFortuneGod {
            // Golden silk auspicious ribbon linking Fortune God's cloud to the dragon
            let link = CGMutablePath()
            link.move(to: CGPoint(x: -36, y: 6))
            link.addQuadCurve(to: CGPoint(x: 16, y: 4), control: CGPoint(x: -10, y: -8))
            let linkNode = SKShapeNode(path: link)
            linkNode.strokeColor = gold
            linkNode.lineWidth = 2.0
            linkNode.lineCap = .round
            linkNode.zPosition = 1.1
            rig.addChild(linkNode)

            // Broad multi-puff Golden Auspicious Cloud Chariot (around x = -72 so gifts drop right from him)
            let chariotCloud = makeCloud(width: 112, height: 34, alpha: 0.96)
            chariotCloud.position = CGPoint(x: -72, y: -8)
            chariotCloud.zPosition = 2.6
            rig.addChild(chariotCloud)

            // Two tiny hanging crimson palace lanterns under the auspicious cloud
            for lx in [-106.0, -36.0] as [CGFloat] {
                let miniL = SKNode()
                miniL.position = CGPoint(x: lx, y: -16)
                miniL.zPosition = 2.7
                miniL.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 9, height: 7.5)), crimson, CGPoint(x: 0, y: -5), stroke: gold, lw: 0.7))
                miniL.addChild(shape(SKShapeNode(rectOf: CGSize(width: 1.2, height: 5)), crimson, CGPoint(x: 0, y: -11)))
                rig.addChild(miniL)
            }

            // Brimming Treasure Bowl (聚宝盆) behind Fortune God on the cloud
            let bowl = SKNode()
            bowl.position = CGPoint(x: -102, y: 9)
            bowl.zPosition = 3.0
            bowl.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 24, height: 15)), gold, CGPoint(x: 0, y: -1), stroke: darkGold, lw: 0.9))
            bowl.addChild(shape(SKShapeNode(rectOf: CGSize(width: 26, height: 3.8), cornerRadius: 1.8), brightGold, CGPoint(x: 0, y: 5), stroke: darkGold, lw: 0.6, z: 0.4))
            // Overflowing mini gold ingots & red envelope
            for (gx, gy) in [(-6.0, 9.0), (5.0, 9.5), (0.0, 12.0)] as [(CGFloat, CGFloat)] {
                bowl.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.5, height: 5.5)), brightGold, CGPoint(x: gx, y: gy), stroke: darkGold, lw: 0.5, z: 0.3))
            }
            bowl.addChild(shape(SKShapeNode(rectOf: CGSize(width: 7.5, height: 9.5), cornerRadius: 1.2), crimson, CGPoint(x: -10, y: 10), stroke: gold, lw: 0.6, z: 0.2))
            rig.addChild(bowl)

            // Fortune God (财神爷) riding proudly atop the cloud
            let god = SKNode()
            god.position = CGPoint(x: -64, y: 18)
            god.zPosition = 3.6

            // Crimson embroidered official robe + wide imperial gold collar & jade belt
            god.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 34, height: 32)), crimson, CGPoint(x: 0, y: -3), stroke: darkGold, lw: 0.9, z: 0))
            god.addChild(shape(SKShapeNode(rectOf: CGSize(width: 7.0, height: 24), cornerRadius: 2.5), gold, CGPoint(x: 3, y: -3), z: 0.4))
            god.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 24, height: 8.5)), gold, CGPoint(x: 0, y: 10), stroke: deepRed, lw: 0.6, z: 0.6))
            god.addChild(shape(SKShapeNode(rectOf: CGSize(width: 30, height: 5.5), cornerRadius: 2.0), darkGold, CGPoint(x: 0, y: -7), stroke: brightGold, lw: 0.6, z: 0.9))
            god.addChild(shape(SKShapeNode(rectOf: CGSize(width: 7.5, height: 6.2), cornerRadius: 1.5), jade, CGPoint(x: 3.5, y: -7), stroke: brightGold, lw: 0.8, z: 1.1))

            // Rosy joyful face + crescent smiling eyes + sleek black beard & mustache
            let skin = NSColor(calibratedRed: 0.99, green: 0.83, blue: 0.72, alpha: 1)
            let ink = NSColor(white: 0.11, alpha: 1)
            god.addChild(shape(SKShapeNode(circleOfRadius: 11.2), skin, CGPoint(x: 1, y: 17), z: 1.2))
            god.addChild(shape(SKShapeNode(circleOfRadius: 2.6), crimson.withAlphaComponent(0.38), CGPoint(x: -3.5, y: 15), z: 1.5))
            god.addChild(shape(SKShapeNode(circleOfRadius: 2.6), crimson.withAlphaComponent(0.38), CGPoint(x: 8.5, y: 15), z: 1.5))

            // Flowing long black beard
            let beardP = CGMutablePath()
            beardP.move(to: CGPoint(x: -5, y: 12))
            beardP.addQuadCurve(to: CGPoint(x: 2.5, y: -4), control: CGPoint(x: -6, y: 1))
            beardP.addQuadCurve(to: CGPoint(x: 10, y: 12), control: CGPoint(x: 11, y: 1))
            beardP.closeSubpath()
            god.addChild(shape(SKShapeNode(path: beardP), ink, .zero, z: 1.9))
            god.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 14, height: 4.2)), ink, CGPoint(x: 3.5, y: 12.2), z: 2.1))

            // Happy curved eyes
            for ex in [0.0, 6.8] as [CGFloat] {
                let eyeP = CGMutablePath()
                eyeP.move(to: CGPoint(x: ex - 2.2, y: 18.5))
                eyeP.addQuadCurve(to: CGPoint(x: ex + 2.2, y: 18.5), control: CGPoint(x: ex, y: 21.2))
                let en = SKShapeNode(path: eyeP)
                en.strokeColor = ink; en.lineWidth = 1.6; en.lineCap = .round; en.zPosition = 2.2
                god.addChild(en)
            }

            // Classic Winged Crimson-Gold Official Cap (财神帽 / 展脚幞头)
            let capBase = shape(SKShapeNode(rectOf: CGSize(width: 22, height: 10), cornerRadius: 3.5), crimson, CGPoint(x: 1, y: 27), stroke: gold, lw: 0.9, z: 2.6)
            god.addChild(capBase)
            god.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 17, height: 11)), crimson, CGPoint(x: 1, y: 31), stroke: gold, lw: 0.8, z: 2.5))
            // Symmetric curving golden-rimmed cap wings
            for sx in [-1.0, 1.0] as [CGFloat] {
                let wing = SKShapeNode(ellipseOf: CGSize(width: 16, height: 6.5))
                wing.zRotation = sx * 0.16
                god.addChild(shape(wing, crimson, CGPoint(x: 1 + sx * 16.5, y: 27.5), stroke: gold, lw: 1.1, z: 2.4))
                god.addChild(shape(SKShapeNode(circleOfRadius: 1.6), brightGold, CGPoint(x: 1 + sx * 19.5, y: 28), z: 2.7))
            }
            // Gold forehead jewel medallion
            god.addChild(shape(SKShapeNode(circleOfRadius: 3.2), gold, CGPoint(x: 3, y: 26.5), stroke: brightGold, lw: 0.7, z: 2.9))
            god.addChild(shape(SKShapeNode(circleOfRadius: 1.6), jade, CGPoint(x: 3, y: 26.5), z: 3.0))

            // Front arm proudly presenting a gleaming oversized Gold Ingot (大金元宝)
            let ingotArm = SKNode()
            ingotArm.position = CGPoint(x: 11, y: 4)
            ingotArm.zPosition = 3.4
            ingotArm.addChild(shape(SKShapeNode(rectOf: CGSize(width: 15, height: 7.5), cornerRadius: 3.2), crimson, CGPoint(x: 6, y: 0), stroke: gold, lw: 0.7))
            let bigIngot = CGMutablePath()
            bigIngot.move(to: CGPoint(x: 9, y: 7))
            bigIngot.addQuadCurve(to: CGPoint(x: 27, y: 7), control: CGPoint(x: 18, y: 3))
            bigIngot.addQuadCurve(to: CGPoint(x: 23, y: -1), control: CGPoint(x: 26, y: 1))
            bigIngot.addLine(to: CGPoint(x: 13, y: -1))
            bigIngot.addQuadCurve(to: CGPoint(x: 9, y: 7), control: CGPoint(x: 10, y: 1))
            bigIngot.closeSubpath()
            ingotArm.addChild(shape(SKShapeNode(path: bigIngot), gold, .zero, stroke: darkGold, lw: 0.7, z: 0.4))
            ingotArm.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 10.5, height: 6.8)), brightGold, CGPoint(x: 18, y: 7.5), stroke: darkGold, lw: 0.5, z: 0.3))
            let ingotSparkle = shape(SKShapeNode(circleOfRadius: 3.5), brightGold.withAlphaComponent(0.75), CGPoint(x: 18, y: 10), z: 0.6)
            ingotSparkle.glowWidth = 4.0
            ingotArm.addChild(ingotSparkle)
            ingotArm.run(.repeatForever(.sequence([.moveBy(x: 0, y: 2.2, duration: 0.45), .moveBy(x: 0, y: -2.2, duration: 0.45)])))
            god.addChild(ingotArm)

            // Back arm holding a festive crimson-gold fortune banner (招财锦旗)
            let bannerArm = SKNode()
            bannerArm.position = CGPoint(x: -11, y: 7)
            bannerArm.zPosition = 3.2
            bannerArm.addChild(shape(SKShapeNode(rectOf: CGSize(width: 13, height: 6.5), cornerRadius: 3), crimson, CGPoint(x: -5, y: 4), stroke: gold, lw: 0.6))
            bannerArm.addChild(shape(SKShapeNode(rectOf: CGSize(width: 2.2, height: 34), cornerRadius: 1), gold, CGPoint(x: -11, y: 16), z: 0.3))
            let scroll = shape(SKShapeNode(rectOf: CGSize(width: 13, height: 24), cornerRadius: 2), crimson, CGPoint(x: -17, y: 18), stroke: gold, lw: 1.0, z: 0.5)
            bannerArm.addChild(scroll)
            let zc = SKSpriteNode(texture: SpringArtCache.zhaoCai())
            zc.size = CGSize(width: 10.5, height: 21)
            zc.position = CGPoint(x: -17, y: 18)
            zc.zPosition = 0.7
            bannerArm.addChild(zc)
            bannerArm.run(.repeatForever(.sequence([.rotate(toAngle: 0.14, duration: 0.52), .rotate(toAngle: -0.10, duration: 0.52)])))
            god.addChild(bannerArm)

            rig.addChild(god)

            // Warm golden auspicious aura behind dragon + Fortune God
            let aura = SKShapeNode(ellipseOf: CGSize(width: 250, height: 96))
            aura.fillColor = NSColor(calibratedRed: 1.0, green: 0.74, blue: 0.24, alpha: 0.15)
            aura.strokeColor = .clear
            aura.glowWidth = 18
            aura.position = CGPoint(x: -6, y: 8)
            aura.zPosition = -2
            rig.addChild(aura)

            // Trailing crimson-gold stardust & auspicious sparks
            let trail = SKAction.repeatForever(.sequence([
                .wait(forDuration: 0.085),
                .run { [weak self, weak n] in
                    guard let self = self, let n = n else { return }
                    let dot = SKShapeNode(circleOfRadius: rnd(1.5, 3.1))
                    dot.fillColor = Bool.random()
                        ? NSColor(calibratedRed: 1.0, green: 0.84, blue: 0.28, alpha: 0.94)
                        : NSColor(calibratedRed: 1.0, green: 0.34, blue: 0.26, alpha: 0.90)
                    dot.strokeColor = .clear
                    dot.glowWidth = 2.8
                    dot.position = CGPoint(x: n.position.x - n.xScale * rnd(66, 98),
                                           y: n.position.y + rnd(-20, 18))
                    dot.zPosition = 595
                    self.world.addChild(dot)
                    dot.run(.sequence([
                        .group([.moveBy(x: -n.xScale * rnd(24, 54), y: rnd(-20, 14), duration: 0.55),
                                .fadeOut(withDuration: 0.55),
                                .scale(to: 0.2, duration: 0.55)]),
                        .removeFromParent(),
                    ]))
                }
            ]))
            n.run(trail)
        }

        rig.setScale(withFortuneGod ? 0.78 : 0.72)
        rig.run(.repeatForever(.sequence([
            .group([.moveBy(x: 0, y: 5.5, duration: 0.48), .rotate(toAngle: 0.035, duration: 0.48)]),
            .group([.moveBy(x: 0, y: -5.5, duration: 0.48), .rotate(toAngle: -0.035, duration: 0.48)]),
        ])))
        return n
    }

    // MARK: 5. Spring Gift Boxes: Red Envelopes (利是红包) & Gold Ingots (金元宝)

    func makeSpringGiftBox(style: Int) -> (SKNode, CGFloat) {
        let s = ((style % 4) + 4) % 4
        let g = SKNode()

        let crimson = NSColor(calibratedRed: 0.88, green: 0.13, blue: 0.16, alpha: 1)
        let palaceRed = NSColor(calibratedRed: 0.76, green: 0.08, blue: 0.14, alpha: 1)
        let gold = NSColor(calibratedRed: 0.98, green: 0.79, blue: 0.22, alpha: 1)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.93, blue: 0.62, alpha: 1)
        let bronzeGold = NSColor(calibratedRed: 0.76, green: 0.50, blue: 0.10, alpha: 1)

        if s == 0 || s == 2 {
            // Festive Red Envelope (利是红包) with gold flap &「福」seal
            let w: CGFloat = s == 0 ? 16.5 : 17.5
            let h: CGFloat = 20.5

            if let bt = bulbTex {
                let aura = SKSpriteNode(texture: bt)
                aura.size = CGSize(width: 28, height: 30)
                aura.color = gold
                aura.colorBlendFactor = 1.0
                aura.alpha = 0.34
                aura.blendMode = .add
                aura.zPosition = -0.3
                g.addChild(aura)
            }

            let body = SKShapeNode(rectOf: CGSize(width: w, height: h), cornerRadius: 2.4)
            body.fillColor = s == 0 ? crimson : palaceRed
            body.strokeColor = gold
            body.lineWidth = 1.0
            body.zPosition = 0
            g.addChild(body)

            // Inner delicate gold frame
            let inner = SKShapeNode(rectOf: CGSize(width: w - 3.2, height: h - 3.2), cornerRadius: 1.4)
            inner.fillColor = .clear
            inner.strokeColor = gold.withAlphaComponent(0.55)
            inner.lineWidth = 0.5
            inner.zPosition = 0.2
            g.addChild(inner)

            // Curved scalloped top envelope flap
            let flap = CGMutablePath()
            flap.move(to: CGPoint(x: -w * 0.48, y: h * 0.44))
            flap.addQuadCurve(to: CGPoint(x: w * 0.48, y: h * 0.44), control: CGPoint(x: 0, y: 0.5))
            let flapNode = SKShapeNode(path: flap)
            flapNode.fillColor = (s == 0 ? palaceRed : crimson).withAlphaComponent(0.65)
            flapNode.strokeColor = gold
            flapNode.lineWidth = 0.9
            flapNode.zPosition = 0.5
            g.addChild(flapNode)

            // Embossed circular gold「福」seal
            let seal = SKShapeNode(circleOfRadius: 4.5)
            seal.fillColor = gold
            seal.strokeColor = brightGold
            seal.lineWidth = 0.6
            seal.position = CGPoint(x: 0, y: 1.2)
            seal.zPosition = 0.8
            g.addChild(seal)

            let fu = SKSpriteNode(texture: SpringArtCache.redFu())
            fu.size = CGSize(width: 6.4, height: 6.4)
            fu.position = CGPoint(x: 0, y: 1.2)
            fu.zPosition = 1.0
            g.addChild(fu)

            if s == 2 {
                // Miniature crimson-gold lucky tassel at bottom
                let tassel = SKShapeNode(rectOf: CGSize(width: 1.8, height: 4.5), cornerRadius: 0.7)
                tassel.fillColor = gold
                tassel.strokeColor = .clear
                tassel.position = CGPoint(x: 0, y: -h * 0.5 - 2.0)
                tassel.zPosition = 0.6
                g.addChild(tassel)
            }
            return (g, h * 0.5)
        } else {
            // Gleaming Gold Ingot (金元宝) with radiant golden aura
            if let bt = bulbTex {
                let aura = SKSpriteNode(texture: bt)
                aura.size = CGSize(width: 34, height: 28)
                aura.color = brightGold
                aura.colorBlendFactor = 1.0
                aura.alpha = 0.48
                aura.blendMode = .add
                aura.zPosition = -0.3
                g.addChild(aura)
            }

            // Plump luminous center sycee dome
            let dome = SKShapeNode(ellipseOf: CGSize(width: 12.2, height: 9.2))
            dome.fillColor = brightGold
            dome.strokeColor = bronzeGold
            dome.lineWidth = 0.7
            dome.position = CGPoint(x: 0, y: 2.2)
            dome.zPosition = 0.3
            g.addChild(dome)

            // Classic upturned boat-shaped gold ingot base
            let boat = CGMutablePath()
            boat.move(to: CGPoint(x: -11.5, y: 2.6))
            boat.addQuadCurve(to: CGPoint(x: 11.5, y: 2.6), control: CGPoint(x: 0, y: -2.2))
            boat.addQuadCurve(to: CGPoint(x: 7.8, y: -6.8), control: CGPoint(x: 10.8, y: -4.2))
            boat.addLine(to: CGPoint(x: -7.8, y: -6.8))
            boat.addQuadCurve(to: CGPoint(x: -11.5, y: 2.6), control: CGPoint(x: -10.8, y: -4.2))
            boat.closeSubpath()
            let boatNode = SKShapeNode(path: boat)
            boatNode.fillColor = gold
            boatNode.strokeColor = bronzeGold
            boatNode.lineWidth = 0.85
            boatNode.zPosition = 0.6
            g.addChild(boatNode)

            // Warm highlight rim & specular star glint
            let rim = CGMutablePath()
            rim.move(to: CGPoint(x: -9.5, y: 1.8))
            rim.addQuadCurve(to: CGPoint(x: 9.5, y: 1.8), control: CGPoint(x: 0, y: -2.4))
            let rimNode = SKShapeNode(path: rim)
            rimNode.strokeColor = brightGold
            rimNode.lineWidth = 1.1
            rimNode.lineCap = .round
            rimNode.zPosition = 0.8
            g.addChild(rimNode)

            let glint = SKShapeNode(circleOfRadius: 1.6)
            glint.fillColor = .white
            glint.strokeColor = .clear
            glint.glowWidth = 2.0
            glint.position = CGPoint(x: -2.2, y: 4.5)
            glint.zPosition = 1.1
            g.addChild(glint)

            if s == 3 {
                // Festive crimson silk band across the gold ingot
                let band = SKShapeNode(rectOf: CGSize(width: 4.0, height: 9.0), cornerRadius: 1.0)
                band.fillColor = crimson
                band.strokeColor = brightGold
                band.lineWidth = 0.5
                band.position = CGPoint(x: 0, y: -2.2)
                band.zPosition = 0.95
                g.addChild(band)
            }
            return (g, 7.6)
        }
    }

    // MARK: 6. Multi-Stage Spring Fireworks (新春烟花盛放)

    private enum SpringFireworkStyle: CaseIterable {
        case peony
        case chrysanthemum
        case willow
    }

    func spawnSpringFirework(at target: CGPoint? = nil, withTrail: Bool = true, playSound: Bool = true) {
        guard size.width > 80, size.height > 80 else { return }

        let targetPt: CGPoint
        if let t = target {
            targetPt = CGPoint(
                x: max(42, min(size.width - 42, t.x)),
                y: max(76, min(size.height - 42, t.y))
            )
        } else {
            targetPt = CGPoint(
                x: rnd(size.width * 0.14, size.width * 0.86),
                y: rnd(size.height * 0.56, size.height * 0.86)
            )
        }

        let palettes: [[NSColor]] = [
            // Imperial Crimson & Gold
            [NSColor(calibratedRed: 1.00, green: 0.24, blue: 0.22, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.78, blue: 0.24, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.94, blue: 0.68, alpha: 1)],
            // Golden Amber Willow
            [NSColor(calibratedRed: 1.00, green: 0.84, blue: 0.34, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.60, blue: 0.18, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.96, blue: 0.80, alpha: 1)],
            // Coral Peach Blossom & Gold
            [NSColor(calibratedRed: 1.00, green: 0.44, blue: 0.58, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.72, blue: 0.78, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.86, blue: 0.42, alpha: 1)],
            // Imperial Jade & Gold
            [NSColor(calibratedRed: 0.26, green: 0.92, blue: 0.66, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.82, blue: 0.28, alpha: 1),
             NSColor(calibratedRed: 0.84, green: 1.00, blue: 0.90, alpha: 1)],
            // Festival Jewel Mix
            [NSColor(calibratedRed: 1.00, green: 0.26, blue: 0.24, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.82, blue: 0.24, alpha: 1),
             NSColor(calibratedRed: 1.00, green: 0.48, blue: 0.66, alpha: 1),
             NSColor(calibratedRed: 0.28, green: 0.90, blue: 0.66, alpha: 1)],
        ]
        let palette = palettes.randomElement() ?? palettes[0]
        let burstStyle = SpringFireworkStyle.allCases.randomElement() ?? .peony
        let isBig = (burstStyle == .willow || burstStyle == .chrysanthemum) && !Cfg.saveBattery

        let launchStartY = max(14, min(targetPt.y - 120, rnd(18, size.height * 0.15)))
        let shouldLaunchTrail = withTrail && (targetPt.y - launchStartY > 75)

        if shouldLaunchTrail {
            let startX = max(32, min(size.width - 32, targetPt.x + rnd(-65, 65)))
            let startPt = CGPoint(x: startX, y: launchStartY)
            let riseDur = TimeInterval(rnd(0.42, 0.58))

            let rocket = SKNode()
            rocket.position = startPt
            rocket.zPosition = 26

            let head = SKShapeNode(circleOfRadius: 2.8)
            head.fillColor = NSColor(calibratedRed: 1.0, green: 0.96, blue: 0.82, alpha: 1)
            head.strokeColor = .clear
            head.glowWidth = 5.0
            rocket.addChild(head)

            if let bt = bulbTex {
                let halo = SKSpriteNode(texture: bt)
                halo.size = CGSize(width: 18, height: 18)
                halo.color = palette[0]
                halo.colorBlendFactor = 1.0
                halo.blendMode = .add
                halo.alpha = 0.85
                rocket.addChild(halo)
            }
            world.addChild(rocket)

            let arc = CGMutablePath()
            arc.move(to: startPt)
            let ctrl = CGPoint(x: (startPt.x + targetPt.x) * 0.5 + rnd(-26, 26),
                               y: startPt.y + (targetPt.y - startPt.y) * 0.62)
            arc.addQuadCurve(to: targetPt, control: ctrl)
            let fly = SKAction.follow(arc, asOffset: false, orientToPath: false, duration: riseDur)
            fly.timingMode = .easeOut

            let emberCount = Cfg.saveBattery ? 5 : 9
            let emberStep = riseDur / Double(emberCount)
            let trailAction = SKAction.repeat(.sequence([
                .wait(forDuration: emberStep),
                .run { [weak self, weak rocket] in
                    guard let self = self, let r = rocket else { return }
                    let em = SKShapeNode(circleOfRadius: rnd(1.2, 2.2))
                    em.fillColor = NSColor(calibratedRed: 1.0, green: 0.86, blue: 0.44, alpha: 0.92)
                    em.strokeColor = .clear
                    em.glowWidth = 2.2
                    em.position = CGPoint(x: r.position.x + rnd(-2, 2), y: r.position.y + rnd(-3, 1))
                    em.zPosition = 25
                    self.world.addChild(em)
                    em.run(.sequence([
                        .group([.moveBy(x: rnd(-10, 10), y: rnd(-24, -8), duration: 0.36),
                                .fadeOut(withDuration: 0.36),
                                .scale(to: 0.15, duration: 0.36)]),
                        .removeFromParent(),
                    ]))
                }
            ]), count: emberCount)

            rocket.run(.sequence([
                .group([fly, trailAction]),
                .run { [weak self] in
                    self?.explodeSpringFirework(at: targetPt, palette: palette, style: burstStyle, isBig: isBig, playSound: playSound)
                },
                .removeFromParent(),
            ]))
        } else {
            explodeSpringFirework(at: targetPt, palette: palette, style: burstStyle, isBig: isBig, playSound: playSound)
        }
    }

    private func explodeSpringFirework(at center: CGPoint, palette: [NSColor],
                                       style: SpringFireworkStyle, isBig: Bool, playSound: Bool) {
        if playSound {
            Jingle.shared.playSpringFirework(big: isBig)
        }

        let burstRoot = SKNode()
        burstRoot.position = center
        burstRoot.zPosition = 27
        world.addChild(burstRoot)

        let primaryCol = palette[0]
        let goldCol = NSColor(calibratedRed: 1.0, green: 0.88, blue: 0.40, alpha: 1)
        let maxRadius: CGFloat = Cfg.saveBattery ? rnd(56, 78) : (isBig ? rnd(86, 122) : rnd(72, 102))

        // Soft radial flash
        if let bt = bulbTex {
            let flash = SKSpriteNode(texture: bt)
            flash.size = CGSize(width: 44, height: 44)
            flash.color = primaryCol.blended(withFraction: 0.45, of: .white) ?? primaryCol
            flash.colorBlendFactor = 1.0
            flash.blendMode = .add
            flash.alpha = 0.95
            flash.zPosition = 1.0
            burstRoot.addChild(flash)
            flash.run(.sequence([
                .group([.scale(to: 3.1, duration: 0.22), .fadeAlpha(to: 0.45, duration: 0.22)]),
                .group([.scale(to: 4.2, duration: 0.30), .fadeOut(withDuration: 0.30)]),
                .removeFromParent(),
            ]))
        }

        // Expanding delicate shockwave ring
        let ring = SKShapeNode(circleOfRadius: 10)
        ring.strokeColor = primaryCol.blended(withFraction: 0.35, of: .white) ?? primaryCol
        ring.fillColor = .clear
        ring.lineWidth = 2.0
        ring.glowWidth = 3.5
        ring.alpha = 0.82
        ring.zPosition = 0.6
        burstRoot.addChild(ring)
        ring.run(.sequence([
            .group([.scale(to: maxRadius / 13.0, duration: 0.46), .fadeOut(withDuration: 0.46)]),
            .removeFromParent(),
        ]))

        let outerCount: Int
        switch style {
        case .peony:         outerCount = Cfg.saveBattery ? 22 : 38
        case .chrysanthemum: outerCount = Cfg.saveBattery ? 20 : 34
        case .willow:        outerCount = Cfg.saveBattery ? 18 : 30
        }

        var maxLife: TimeInterval = 1.25

        // Primary radial burst sparks with curved gravity droop
        for i in 0..<outerCount {
            let baseAngle = (CGFloat(i) / CGFloat(outerCount)) * (.pi * 2) + rnd(-0.08, 0.08)
            let dist = maxRadius * rnd(0.68, 1.06)
            let dx = cos(baseAngle) * dist
            let dy = sin(baseAngle) * dist
            let droop: CGFloat = (style == .willow) ? rnd(56, 92) : rnd(24, 48)
            let dur: TimeInterval = (style == .willow) ? TimeInterval(rnd(1.15, 1.55)) : TimeInterval(rnd(0.82, 1.18))
            maxLife = max(maxLife, dur)

            let col: NSColor = (style == .willow)
                ? (i.isMultiple(of: 3) ? NSColor(calibratedRed: 1.0, green: 0.94, blue: 0.66, alpha: 1) : goldCol)
                : palette[i % palette.count]

            let spark: SKShapeNode
            if style == .chrysanthemum || style == .willow {
                let len: CGFloat = (style == .willow) ? rnd(9, 14) : rnd(7, 11)
                spark = SKShapeNode(ellipseOf: CGSize(width: len, height: 2.3))
                spark.zRotation = baseAngle
            } else {
                spark = SKShapeNode(circleOfRadius: rnd(2.0, 3.2))
            }
            spark.fillColor = col
            spark.strokeColor = .clear
            spark.glowWidth = (style == .willow) ? 3.2 : 2.6
            spark.position = .zero
            spark.zPosition = 0.8
            burstRoot.addChild(spark)

            let path = CGMutablePath()
            path.move(to: .zero)
            let ctrl = CGPoint(x: dx * 0.62, y: dy * 0.68 + 8)
            let endPt = CGPoint(x: dx, y: dy - droop)
            path.addQuadCurve(to: endPt, control: ctrl)

            let move = SKAction.follow(path, asOffset: false, orientToPath: (style != .peony), duration: dur)
            move.timingMode = .easeOut
            let fade = SKAction.sequence([
                .wait(forDuration: dur * 0.42),
                .fadeOut(withDuration: dur * 0.58),
            ])
            let shrink = SKAction.scale(to: 0.25, duration: dur)
            spark.run(.sequence([.group([move, fade, shrink]), .removeFromParent()]))

            // Secondary twinkling glitter crackle sparks on select petals
            if !Cfg.saveBattery && (i % 3 == 0) {
                let glitterDelay = dur * Double(rnd(0.45, 0.72))
                let glitterPos = CGPoint(x: dx * 0.84 + rnd(-6, 6), y: dy * 0.82 - droop * 0.55 + rnd(-6, 6))
                let gl = SKShapeNode(circleOfRadius: rnd(1.3, 2.2))
                gl.fillColor = NSColor(calibratedRed: 1.0, green: 0.97, blue: 0.82, alpha: 1)
                gl.strokeColor = .clear
                gl.glowWidth = 2.8
                gl.alpha = 0
                gl.position = glitterPos
                gl.zPosition = 0.95
                burstRoot.addChild(gl)
                gl.run(.sequence([
                    .wait(forDuration: glitterDelay),
                    .fadeAlpha(to: 1.0, duration: 0.06),
                    .group([
                        .moveBy(x: rnd(-10, 10), y: rnd(-22, -8), duration: 0.42),
                        .sequence([
                            .fadeAlpha(to: 0.25, duration: 0.08),
                            .fadeAlpha(to: 0.95, duration: 0.08),
                            .fadeOut(withDuration: 0.26),
                        ]),
                    ]),
                    .removeFromParent(),
                ]))
                maxLife = max(maxLife, glitterDelay + 0.50)
            }
        }

        // Inner contrasting golden pistil ring for peony & chrysanthemum bursts
        if style == .peony || style == .chrysanthemum {
            let innerCount = Cfg.saveBattery ? 10 : 16
            let innerR = maxRadius * 0.44
            for i in 0..<innerCount {
                let a = (CGFloat(i) / CGFloat(innerCount)) * (.pi * 2) + 0.15
                let dx = cos(a) * innerR * rnd(0.82, 1.08)
                let dy = sin(a) * innerR * rnd(0.82, 1.08)
                let dur = TimeInterval(rnd(0.55, 0.78))

                let dot = SKShapeNode(circleOfRadius: rnd(1.6, 2.4))
                dot.fillColor = (palette.count > 1) ? palette[1] : goldCol
                dot.strokeColor = .clear
                dot.glowWidth = 2.4
                dot.position = .zero
                dot.zPosition = 0.9
                burstRoot.addChild(dot)

                let p = CGMutablePath()
                p.move(to: .zero)
                p.addQuadCurve(to: CGPoint(x: dx, y: dy - 16), control: CGPoint(x: dx * 0.6, y: dy * 0.72 + 4))
                let move = SKAction.follow(p, asOffset: false, orientToPath: false, duration: dur)
                move.timingMode = .easeOut
                dot.run(.sequence([
                    .group([move,
                            .sequence([.wait(forDuration: dur * 0.45), .fadeOut(withDuration: dur * 0.55)]),
                            .scale(to: 0.2, duration: dur)]),
                    .removeFromParent(),
                ]))
            }
        }

        // Fail-safe container cleanup guarantees zero leaked nodes
        burstRoot.run(.sequence([.wait(forDuration: maxLife + 0.25), .removeFromParent()]))
    }

    // MARK: 7. Choreographed 5-Rocket Festive Firework Show (新春五连发烟花秀)

    func launchSpringFireworkShow() {
        guard size.width > 120, size.height > 120 else { return }

        let schedule: [(delay: TimeInterval, xFrac: CGFloat, yFrac: CGFloat)] = [
            (0.00, 0.28, 0.72),
            (0.28, 0.72, 0.76),
            (0.58, 0.18, 0.65),
            (0.92, 0.82, 0.68),
            (1.32, 0.50, 0.82),
        ]

        for (idx, shot) in schedule.enumerated() {
            let pt = CGPoint(
                x: size.width * shot.xFrac + rnd(-24, 24),
                y: size.height * shot.yFrac + rnd(-16, 16)
            )
            world.run(.sequence([
                .wait(forDuration: shot.delay),
                .run { [weak self] in
                    guard let self = self else { return }
                    self.spawnSpringFirework(at: pt, withTrail: true, playSound: true)
                    // Grand center finale gets a companion high golden shimmer burst
                    if idx == schedule.count - 1 && !Cfg.saveBattery {
                        self.world.run(.sequence([
                            .wait(forDuration: 0.22),
                            .run { [weak self] in
                                guard let self = self else { return }
                                self.spawnSpringFirework(
                                    at: CGPoint(x: pt.x + rnd(-42, 42), y: min(self.size.height - 48, pt.y + 24)),
                                    withTrail: false,
                                    playSound: false
                                )
                            }
                        ]))
                    }
                }
            ]))
        }
    }
}
