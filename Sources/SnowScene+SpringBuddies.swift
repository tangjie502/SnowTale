import Cocoa
import SpriteKit

extension SnowScene {
    // MARK: - 春节桌面萌宠伙伴群（6 位原创国风角色：小醒狮 / 福熊猫 / 小金龙 / 财神娃 / 锦鲤宝 / 小玉兔）

    /// 创建 6 位原创春节国风桌面卡通伙伴（坐标原点位于脚底 y = 0，默认朝右，缩放 1.24，与圣诞伙伴完全一致）
    func makeSpringBuddyNode(kind: BuddyKind) -> (SKNode, SKNode, SKNode) {
        let root = SKNode()
        let scaler = SKNode()
        scaler.setScale(1.24)
        let body = SKNode()
        scaler.addChild(body)
        root.addChild(scaler)

        func shape(_ s: SKShapeNode, _ c: NSColor, _ p: CGPoint = .zero, z: CGFloat = 0) -> SKShapeNode {
            s.fillColor = c
            s.strokeColor = .clear
            s.position = p
            s.zPosition = z
            return s
        }

        func stroked(_ path: CGPath, _ c: NSColor, width: CGFloat, z: CGFloat = 0) -> SKShapeNode {
            let s = SKShapeNode(path: path)
            s.fillColor = .clear
            s.strokeColor = c
            s.lineWidth = width
            s.lineCap = .round
            s.lineJoin = .round
            s.zPosition = z
            return s
        }

        func addSparkleEye(to parent: SKNode, at pt: CGPoint, r: CGFloat = 1.75, z: CGFloat = 1.6, pupilColor: NSColor? = nil) {
            let pCol = pupilColor ?? NSColor(calibratedWhite: 0.10, alpha: 1)
            parent.addChild(shape(SKShapeNode(circleOfRadius: r), pCol, pt, z: z))
            parent.addChild(shape(SKShapeNode(circleOfRadius: r * 0.38),
                                  NSColor(calibratedWhite: 1.0, alpha: 0.96),
                                  CGPoint(x: pt.x + r * 0.30, y: pt.y + r * 0.32), z: z + 0.15))
            parent.addChild(shape(SKShapeNode(circleOfRadius: r * 0.18),
                                  NSColor(calibratedWhite: 1.0, alpha: 0.85),
                                  CGPoint(x: pt.x - r * 0.28, y: pt.y - r * 0.28), z: z + 0.15))
        }

        func addMiniLantern(to parent: SKNode, at pt: CGPoint, scale s: CGFloat = 1.0, z: CGFloat = 1.2) {
            let holder = SKNode()
            holder.position = pt
            holder.zPosition = z

            let halo = SKShapeNode(circleOfRadius: 6.8 * s)
            halo.fillColor = NSColor(calibratedRed: 1.0, green: 0.78, blue: 0.24, alpha: 0.32)
            halo.strokeColor = .clear
            halo.position = CGPoint(x: 0, y: -4.2 * s)
            halo.zPosition = -0.2
            holder.addChild(halo)

            let cord = CGMutablePath()
            cord.move(to: .zero)
            cord.addLine(to: CGPoint(x: 0, y: -1.6 * s))
            holder.addChild(stroked(cord, NSColor(calibratedRed: 0.99, green: 0.82, blue: 0.28, alpha: 1), width: 0.9 * s, z: 0.1))

            let lanternBody = SKShapeNode(ellipseOf: CGSize(width: 6.4 * s, height: 5.6 * s))
            lanternBody.fillColor = NSColor(calibratedRed: 0.92, green: 0.14, blue: 0.18, alpha: 1)
            lanternBody.strokeColor = NSColor(calibratedRed: 0.99, green: 0.80, blue: 0.26, alpha: 0.92)
            lanternBody.lineWidth = 0.7 * s
            lanternBody.position = CGPoint(x: 0, y: -4.2 * s)
            lanternBody.zPosition = 0.3
            holder.addChild(lanternBody)

            // 灯笼内暖光高光
            holder.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 2.6 * s, height: 3.8 * s)),
                                  NSColor(calibratedRed: 1.0, green: 0.62, blue: 0.22, alpha: 0.55),
                                  CGPoint(x: 0.3 * s, y: -4.2 * s), z: 0.4))
            // 上下金盖
            holder.addChild(shape(SKShapeNode(rectOf: CGSize(width: 3.4 * s, height: 1.1 * s), cornerRadius: 0.4 * s),
                                  NSColor(calibratedRed: 0.99, green: 0.82, blue: 0.26, alpha: 1),
                                  CGPoint(x: 0, y: -1.5 * s), z: 0.5))
            holder.addChild(shape(SKShapeNode(rectOf: CGSize(width: 3.2 * s, height: 1.0 * s), cornerRadius: 0.4 * s),
                                  NSColor(calibratedRed: 0.99, green: 0.82, blue: 0.26, alpha: 1),
                                  CGPoint(x: 0, y: -6.9 * s), z: 0.5))
            // 红穗流苏
            let tassel = CGMutablePath()
            tassel.move(to: CGPoint(x: 0, y: -7.2 * s))
            tassel.addLine(to: CGPoint(x: 0, y: -10.4 * s))
            holder.addChild(stroked(tassel, NSColor(calibratedRed: 0.92, green: 0.16, blue: 0.20, alpha: 1), width: 1.2 * s, z: 0.3))

            holder.run(.repeatForever(.sequence([
                .rotate(toAngle: 0.14, duration: 0.55),
                .rotate(toAngle: -0.14, duration: 0.55)
            ])))
            parent.addChild(holder)
        }

        let pawF = SKNode()
        let crimson    = NSColor(calibratedRed: 0.86, green: 0.12, blue: 0.17, alpha: 1)
        let deepRed    = NSColor(calibratedRed: 0.66, green: 0.08, blue: 0.13, alpha: 1)
        let gold       = NSColor(calibratedRed: 0.99, green: 0.80, blue: 0.24, alpha: 1)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.91, blue: 0.48, alpha: 1)
        let warmAmber  = NSColor(calibratedRed: 0.94, green: 0.62, blue: 0.16, alpha: 1)
        let cream      = NSColor(calibratedRed: 0.99, green: 0.96, blue: 0.90, alpha: 1)
        let ivory      = NSColor(calibratedWhite: 0.99, alpha: 1)
        let jade       = NSColor(calibratedRed: 0.15, green: 0.68, blue: 0.46, alpha: 1)
        let dark       = NSColor(calibratedWhite: 0.11, alpha: 1)
        let cheek      = NSColor(calibratedRed: 1.00, green: 0.56, blue: 0.64, alpha: 0.78)

        switch kind {
        case .puppy:
            // MARK: 0 - 小醒狮（岭南瑞狮幼崽：红金蓬松鬃毛、额心明镜、呆萌大眼、红绸摇尾）
            let tail = SKNode()
            tail.position = CGPoint(x: -10.5, y: 11.5)
            tail.zPosition = -0.5
            let ribbonP = CGMutablePath()
            ribbonP.move(to: .zero)
            ribbonP.addQuadCurve(to: CGPoint(x: -7, y: 7), control: CGPoint(x: -6, y: 1))
            tail.addChild(stroked(ribbonP, crimson, width: 3.0, z: 0))
            tail.addChild(shape(SKShapeNode(circleOfRadius: 3.4), cream, CGPoint(x: -7.2, y: 7.4), z: 0.2))
            tail.addChild(shape(SKShapeNode(circleOfRadius: 1.8), gold, CGPoint(x: -7.2, y: 7.4), z: 0.3))
            body.addChild(tail)
            tail.run(.repeatForever(.sequence([
                .rotate(toAngle: 0.30, duration: 0.22),
                .rotate(toAngle: -0.22, duration: 0.22)
            ])))

            // 红金小狮爪
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.2, height: 5.2)), deepRed, CGPoint(x: -5.8, y: 2.8), z: 0))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.4, height: 5.2)), cream, CGPoint(x: 5.8, y: 2.8), z: 2))
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 6.2, height: 1.6), cornerRadius: 0.8), gold, CGPoint(x: 5.8, y: 4.5), z: 2.2))

            // 喜庆红金醒狮披风身躯
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 22, height: 17.5)), crimson, CGPoint(x: -0.5, y: 10.5), z: 1))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 13.5, height: 10.5)), cream, CGPoint(x: 2.2, y: 9.2), z: 1.3))
            // 金色云肩装饰（三瓣如意领）
            for (cx, cy) in [(-5.5, 16.5), (0.5, 15.6), (6.5, 16.5)] as [(CGFloat, CGFloat)] {
                let petal = shape(SKShapeNode(circleOfRadius: 3.6), gold, CGPoint(x: cx, y: cy), z: 2.2)
                petal.strokeColor = deepRed; petal.lineWidth = 0.6
                body.addChild(petal)
            }
            // 红绸小飘带
            let sash = shape(SKShapeNode(rectOf: CGSize(width: 3.8, height: 8.5), cornerRadius: 1.6), crimson, CGPoint(x: -6.5, y: 12), z: 2.4)
            sash.zRotation = 0.26
            body.addChild(sash)
            let sashTip = shape(SKShapeNode(rectOf: CGSize(width: 3.8, height: 2.0), cornerRadius: 0.8), gold, CGPoint(x: -7.5, y: 8.2), z: 2.5)
            sashTip.zRotation = 0.26
            body.addChild(sashTip)

            // 挥动的前爪（戴红金铃铛护腕）
            pawF.position = CGPoint(x: 7.0, y: 11.5)
            pawF.zPosition = 3
            pawF.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.0, height: 5.6)), cream, CGPoint(x: 2.6, y: -1.5), z: 0))
            pawF.addChild(shape(SKShapeNode(circleOfRadius: 2.2), gold, CGPoint(x: 5.5, y: -2.0), z: 0.4))
            pawF.addChild(shape(SKShapeNode(circleOfRadius: 0.8), brightGold, CGPoint(x: 6.0, y: -1.5), z: 0.5))
            body.addChild(pawF)

            // 醒狮大萌头
            let head = SKNode()
            head.position = CGPoint(x: 2.2, y: 24.5)
            head.zPosition = 4
            body.addChild(head)

            // 外圈红金蓬松鬃毛绒球
            let maneAngles: [CGFloat] = [-2.55, -2.05, -1.50, -0.95, 0.72, 1.25, 1.80, 2.35, 2.88]
            for (idx, a) in maneAngles.enumerated() {
                let col = idx.isMultiple(of: 2) ? cream : gold
                let mr: CGFloat = idx.isMultiple(of: 2) ? 4.4 : 3.9
                head.addChild(shape(SKShapeNode(circleOfRadius: mr), col,
                                    CGPoint(x: cos(a) * 10.2, y: sin(a) * 9.0), z: -0.3))
            }
            // 双圆狮耳
            for sx in [-1.0, 1.0] as [CGFloat] {
                let ear = shape(SKShapeNode(circleOfRadius: 4.2), crimson, CGPoint(x: sx * 8.6, y: 7.4), z: -0.1)
                ear.strokeColor = gold; ear.lineWidth = 1.0
                head.addChild(ear)
                head.addChild(shape(SKShapeNode(circleOfRadius: 2.1), cream, CGPoint(x: sx * 8.6, y: 7.4), z: 0))
            }
            // 红底醒狮脸庞 + 奶白嘴套
            let face = shape(SKShapeNode(ellipseOf: CGSize(width: 21.5, height: 18.5)), crimson, .zero, z: 0.2)
            face.strokeColor = gold; face.lineWidth = 0.9
            head.addChild(face)
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 14.5, height: 8.6)), cream, CGPoint(x: 2.8, y: -3.4), z: 0.6))

            // 额头金边明镜 + 独角绒球
            let mirror = shape(SKShapeNode(circleOfRadius: 2.8),
                               NSColor(calibratedRed: 0.92, green: 0.96, blue: 1.0, alpha: 1),
                               CGPoint(x: 3.0, y: 5.5), z: 1.4)
            mirror.strokeColor = gold; mirror.lineWidth = 1.2
            head.addChild(mirror)
            head.addChild(shape(SKShapeNode(circleOfRadius: 0.9), ivory, CGPoint(x: 3.7, y: 6.2), z: 1.6))
            // 醒狮头顶小独角与金红绒球
            head.addChild(shape(SKShapeNode(circleOfRadius: 3.4), gold, CGPoint(x: 1.2, y: 11.4), z: 1.8))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.0), crimson, CGPoint(x: 1.2, y: 11.4), z: 1.9))
            head.addChild(shape(SKShapeNode(circleOfRadius: 1.1), brightGold, CGPoint(x: 1.5, y: 11.9), z: 2.0))

            // 炯炯有神大眼睛 + 蓬松白眉
            for (ex, browTilt) in [(-0.8 as CGFloat, 0.24 as CGFloat), (7.2 as CGFloat, -0.24 as CGFloat)] {
                head.addChild(shape(SKShapeNode(circleOfRadius: 2.9), ivory, CGPoint(x: ex, y: 1.4), z: 1.1))
                addSparkleEye(to: head, at: CGPoint(x: ex + 0.3, y: 1.4), r: 1.95, z: 1.4)
                let brow = shape(SKShapeNode(ellipseOf: CGSize(width: 5.0, height: 2.2)), cream, CGPoint(x: ex, y: 4.6), z: 1.6)
                brow.zRotation = browTilt
                head.addChild(brow)
            }
            // 腮红 + 憨萌小金鼻 + 开心笑容
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: -3.6, y: -2.0), z: 1.2))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: 9.2, y: -2.0), z: 1.2))
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 4.4, height: 3.0)), warmAmber, CGPoint(x: 3.5, y: -1.4), z: 1.5))
            let smile = CGMutablePath()
            smile.move(to: CGPoint(x: 0.6, y: -4.2))
            smile.addQuadCurve(to: CGPoint(x: 6.4, y: -4.2), control: CGPoint(x: 3.5, y: -7.0))
            head.addChild(stroked(smile, crimson, width: 1.4, z: 1.6))

        case .penguin:
            // MARK: 1 - 福熊猫（圆滚国宝穿红金唐装马甲、金色盘扣、手提发光小灯笼）
            let charcoal = NSColor(calibratedWhite: 0.14, alpha: 1)

            // 小圆尾巴 + 黑色小胖脚
            body.addChild(shape(SKShapeNode(circleOfRadius: 3.4), ivory, CGPoint(x: -10.5, y: 8.5), z: -0.3))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.2, height: 5.0)), charcoal, CGPoint(x: -4.8, y: 2.6), z: 0))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.2, height: 5.0)), charcoal, CGPoint(x: 5.6, y: 2.6), z: 2))

            // 胖墩白身躯 + 红金唐装马甲
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 24, height: 23)), ivory, CGPoint(x: 0, y: 13.5), z: 1))
            let vest = shape(SKShapeNode(ellipseOf: CGSize(width: 23.2, height: 16.5)), crimson, CGPoint(x: 0.4, y: 13.5), z: 1.4)
            vest.strokeColor = gold; vest.lineWidth = 1.0
            body.addChild(vest)
            // 唐装立领与对襟金线
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 14, height: 3.6), cornerRadius: 1.6), crimson, CGPoint(x: 1.2, y: 21.2), z: 2.0))
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 14.4, height: 1.1), cornerRadius: 0.5), gold, CGPoint(x: 1.2, y: 22.8), z: 2.1))
            let placket = CGMutablePath()
            placket.move(to: CGPoint(x: 2.6, y: 21.5))
            placket.addLine(to: CGPoint(x: 2.6, y: 6.2))
            body.addChild(stroked(placket, gold, width: 1.0, z: 2.1))
            // 三组精致金色一字盘扣
            for fy in [17.8, 13.8, 9.8] as [CGFloat] {
                body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 6.4, height: 1.3), cornerRadius: 0.6), gold, CGPoint(x: 2.6, y: fy), z: 2.2))
                body.addChild(shape(SKShapeNode(circleOfRadius: 1.1), brightGold, CGPoint(x: 2.6, y: fy), z: 2.3))
            }

            // 黑色小熊手 + 手提迷你发光红灯笼
            pawF.position = CGPoint(x: 6.8, y: 15.0)
            pawF.zPosition = 3
            let arm = shape(SKShapeNode(ellipseOf: CGSize(width: 8.6, height: 5.4)), charcoal, CGPoint(x: 3.0, y: -1.0), z: 0)
            arm.zRotation = -0.18
            pawF.addChild(arm)
            addMiniLantern(to: pawF, at: CGPoint(x: 7.4, y: -1.2), scale: 0.92, z: 0.6)
            body.addChild(pawF)

            // 熊猫大圆脸 + 黑圆耳 + 招牌萌眼圈
            let head = SKNode()
            head.position = CGPoint(x: 1.0, y: 27.5)
            head.zPosition = 4
            body.addChild(head)

            for sx in [-1.0, 1.0] as [CGFloat] {
                head.addChild(shape(SKShapeNode(circleOfRadius: 4.4), charcoal, CGPoint(x: sx * 8.4, y: 7.6), z: -0.2))
            }
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 22.0, height: 18.5)), ivory, .zero, z: 0))

            // 招牌微倾黑色萌眼圈
            let patchL = shape(SKShapeNode(ellipseOf: CGSize(width: 5.6, height: 6.6)), charcoal, CGPoint(x: -1.2, y: 1.2), z: 0.8)
            patchL.zRotation = 0.22
            head.addChild(patchL)
            let patchR = shape(SKShapeNode(ellipseOf: CGSize(width: 5.6, height: 6.6)), charcoal, CGPoint(x: 6.8, y: 1.2), z: 0.8)
            patchR.zRotation = -0.22
            head.addChild(patchR)
            addSparkleEye(to: head, at: CGPoint(x: -0.8, y: 1.6), r: 1.5, z: 1.4)
            addSparkleEye(to: head, at: CGPoint(x: 6.6, y: 1.6), r: 1.5, z: 1.4)

            // 粉嫩腮红 + 小黑鼻 + 猫咪嘴
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: -4.2, y: -2.4), z: 1.1))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: 9.4, y: -2.4), z: 1.1))
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 3.4, height: 2.2)), charcoal, CGPoint(x: 3.0, y: -1.0), z: 1.5))
            let pSmile = CGMutablePath()
            pSmile.move(to: CGPoint(x: 0.8, y: -3.2))
            pSmile.addQuadCurve(to: CGPoint(x: 3.0, y: -2.4), control: CGPoint(x: 1.9, y: -4.6))
            pSmile.addQuadCurve(to: CGPoint(x: 5.2, y: -3.2), control: CGPoint(x: 4.1, y: -4.6))
            head.addChild(stroked(pSmile, charcoal, width: 1.15, z: 1.6))

            // 头顶喜庆红金瓜皮福帽
            let capP = CGMutablePath()
            capP.move(to: CGPoint(x: -6.2, y: 7.4))
            capP.addQuadCurve(to: CGPoint(x: 6.2, y: 7.4), control: CGPoint(x: 0, y: 15.6))
            capP.closeSubpath()
            let cap = shape(SKShapeNode(path: capP), crimson, .zero, z: 2.0)
            cap.strokeColor = gold; cap.lineWidth = 0.9
            head.addChild(cap)
            head.addChild(shape(SKShapeNode(rectOf: CGSize(width: 13.0, height: 2.4), cornerRadius: 1.1), gold, CGPoint(x: 0, y: 7.5), z: 2.2))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.1), gold, CGPoint(x: 0, y: 12.6), z: 2.3))

        case .reindeer:
            // MARK: 2 - 小金龙（软萌 Q 版祥瑞红金中国龙：小金鹿角、飘逸龙须、金色腹鳞、祥云摇尾）
            let dragonRed = NSColor(calibratedRed: 0.88, green: 0.16, blue: 0.16, alpha: 1)

            // 灵动祥云龙尾
            let tail = SKNode()
            tail.position = CGPoint(x: -9.5, y: 9.5)
            tail.zPosition = -0.5
            let tCurve = CGMutablePath()
            tCurve.move(to: .zero)
            tCurve.addCurve(to: CGPoint(x: -8.5, y: 9.5),
                            control1: CGPoint(x: -7.5, y: -1.0),
                            control2: CGPoint(x: -11.5, y: 5.5))
            tail.addChild(stroked(tCurve, dragonRed, width: 4.2, z: 0))
            // 尾尖祥云簇
            for (cx, cy, cr) in [(-8.5, 9.8, 3.2), (-10.8, 10.6, 2.2), (-6.4, 11.2, 2.2)] as [(CGFloat, CGFloat, CGFloat)] {
                tail.addChild(shape(SKShapeNode(circleOfRadius: cr), gold, CGPoint(x: cx, y: cy), z: 0.3))
            }
            body.addChild(tail)
            tail.run(.repeatForever(.sequence([
                .rotate(toAngle: 0.20, duration: 0.42),
                .rotate(toAngle: -0.18, duration: 0.42)
            ])))

            // 小龙脚 + 迷你金爪
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 7.4, height: 5.0)), deepRed, CGPoint(x: -5.4, y: 2.6), z: 0))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 7.8, height: 5.0)), dragonRed, CGPoint(x: 5.6, y: 2.6), z: 2))
            body.addChild(shape(SKShapeNode(circleOfRadius: 1.3), gold, CGPoint(x: 8.6, y: 1.8), z: 2.2))

            // 圆润龙身 + 背脊金鳍 + 金色腹鳞
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 22.0, height: 17.5)), dragonRed, CGPoint(x: -0.5, y: 11.2), z: 1))
            for sy in [14.0, 17.5] as [CGFloat] {
                body.addChild(shape(SKShapeNode(circleOfRadius: 2.2), gold, CGPoint(x: -10.5, y: sy), z: 0.6))
            }
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 12.2, height: 13.0)), brightGold, CGPoint(x: 3.0, y: 10.4), z: 1.4))
            // 三道精致腹鳞纹
            for ry in [7.2, 10.4, 13.6] as [CGFloat] {
                let rib = CGMutablePath()
                rib.move(to: CGPoint(x: -1.4, y: ry))
                rib.addQuadCurve(to: CGPoint(x: 7.4, y: ry), control: CGPoint(x: 3.0, y: ry - 1.6))
                body.addChild(stroked(rib, warmAmber, width: 1.0, z: 1.6))
            }

            // 前爪托举一颗发光小金龙珠
            pawF.position = CGPoint(x: 7.0, y: 11.5)
            pawF.zPosition = 3
            pawF.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 7.4, height: 4.8)), dragonRed, CGPoint(x: 2.4, y: -1.2), z: 0))
            let pearlGlow = shape(SKShapeNode(circleOfRadius: 5.2),
                                  NSColor(calibratedRed: 1.0, green: 0.86, blue: 0.30, alpha: 0.34),
                                  CGPoint(x: 6.2, y: 1.8), z: 0.2)
            pawF.addChild(pearlGlow)
            pawF.addChild(shape(SKShapeNode(circleOfRadius: 3.0), gold, CGPoint(x: 6.2, y: 1.8), z: 0.5))
            pawF.addChild(shape(SKShapeNode(circleOfRadius: 1.1), ivory, CGPoint(x: 7.0, y: 2.6), z: 0.7))
            body.addChild(pawF)

            // 软萌龙头
            let head = SKNode()
            head.position = CGPoint(x: 2.4, y: 25.0)
            head.zPosition = 4
            body.addChild(head)

            // 金色分叉小龙角 + 尖耳
            for sx in [-1.0, 1.0] as [CGFloat] {
                let horn = shape(SKShapeNode(rectOf: CGSize(width: 2.5, height: 10.5), cornerRadius: 1.2), gold,
                                 CGPoint(x: sx * 4.6, y: 10.8), z: -0.3)
                horn.zRotation = sx * -0.26
                head.addChild(horn)
                let fork = shape(SKShapeNode(rectOf: CGSize(width: 2.0, height: 5.2), cornerRadius: 1.0), brightGold,
                                 CGPoint(x: sx * 7.2, y: 12.6), z: -0.3)
                fork.zRotation = sx * -0.82
                head.addChild(fork)
            }
            // 头后金色祥云鬃毛
            for (mx, my, mr) in [(-9.5, 4.5, 3.6), (-10.6, 0.2, 3.4), (-9.2, -4.0, 3.0), (0.0, 8.6, 3.2)] as [(CGFloat, CGFloat, CGFloat)] {
                head.addChild(shape(SKShapeNode(circleOfRadius: mr), gold, CGPoint(x: mx, y: my), z: -0.2))
            }
            // 红脸 + 圆润金红小龙吻
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 20.5, height: 17.5)), dragonRed, .zero, z: 0))
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 11.5, height: 8.2)),
                                NSColor(calibratedRed: 1.0, green: 0.86, blue: 0.62, alpha: 1),
                                CGPoint(x: 5.4, y: -2.4), z: 0.6))

            // 闪亮萌眼 + 金色云眉
            addSparkleEye(to: head, at: CGPoint(x: 0.0, y: 2.2), r: 1.8, z: 1.5)
            addSparkleEye(to: head, at: CGPoint(x: 6.6, y: 2.2), r: 1.8, z: 1.5)
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 4.4, height: 1.9)), gold, CGPoint(x: -0.2, y: 5.2), z: 1.6))
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 4.4, height: 1.9)), gold, CGPoint(x: 6.8, y: 5.2), z: 1.6))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.0), cheek, CGPoint(x: -2.6, y: -2.0), z: 1.2))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.0), cheek, CGPoint(x: 9.2, y: -2.0), z: 1.2))
            // 小鼻孔
            head.addChild(shape(SKShapeNode(circleOfRadius: 0.8), deepRed, CGPoint(x: 5.4, y: -0.6), z: 1.6))
            head.addChild(shape(SKShapeNode(circleOfRadius: 0.8), deepRed, CGPoint(x: 8.2, y: -0.6), z: 1.6))

            // 两条优雅卷曲的金色龙须
            let wL = CGMutablePath()
            wL.move(to: CGPoint(x: 3.2, y: -2.8))
            wL.addCurve(to: CGPoint(x: -6.5, y: -5.8), control1: CGPoint(x: -1.0, y: -1.8), control2: CGPoint(x: -3.8, y: -7.6))
            head.addChild(stroked(wL, gold, width: 1.45, z: 2.0))
            let wR = CGMutablePath()
            wR.move(to: CGPoint(x: 8.8, y: -2.6))
            wR.addCurve(to: CGPoint(x: 15.8, y: -4.8), control1: CGPoint(x: 12.2, y: -1.2), control2: CGPoint(x: 14.0, y: -6.6))
            head.addChild(stroked(wR, gold, width: 1.45, z: 2.0))

        case .gingerbread:
            // MARK: 3 - 财神娃（Q 版喜庆小财神：双翅红金官帽、红腮笑眼、红金官袍、手捧大金元宝）
            let skin = NSColor(calibratedRed: 1.00, green: 0.87, blue: 0.76, alpha: 1)

            // 云头小官靴
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.0, height: 4.6)), dark, CGPoint(x: -4.6, y: 2.4), z: 0))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.2, height: 4.6)), dark, CGPoint(x: 5.2, y: 2.4), z: 2))
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 6.4, height: 1.2), cornerRadius: 0.6), ivory, CGPoint(x: 5.2, y: 0.8), z: 2.1))

            // 红金织锦财神官袍
            let robeP = CGMutablePath()
            robeP.move(to: CGPoint(x: -10.5, y: 4.5))
            robeP.addLine(to: CGPoint(x: -7.5, y: 20.5))
            robeP.addLine(to: CGPoint(x: 7.5, y: 20.5))
            robeP.addLine(to: CGPoint(x: 10.5, y: 4.5))
            robeP.closeSubpath()
            let robe = shape(SKShapeNode(path: robeP), crimson, .zero, z: 1)
            robe.strokeColor = gold; robe.lineWidth = 1.1
            body.addChild(robe)
            // 金色衣摆与云纹饰边
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 19.5, height: 2.6), cornerRadius: 1.0), gold, CGPoint(x: 0, y: 5.6), z: 1.4))
            // 翡翠玉带与金带扣
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 17.0, height: 3.4), cornerRadius: 1.2), jade, CGPoint(x: 0.5, y: 12.2), z: 1.7))
            let buckle = shape(SKShapeNode(rectOf: CGSize(width: 4.8, height: 4.2), cornerRadius: 1.0), gold, CGPoint(x: 1.8, y: 12.2), z: 1.9)
            buckle.strokeColor = deepRed; buckle.lineWidth = 0.6
            body.addChild(buckle)
            // 金领缘
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 14.5, height: 4.5)), gold, CGPoint(x: 0.8, y: 19.8), z: 2.0))

            // 广袖前手托举闪亮大金元宝
            pawF.position = CGPoint(x: 7.0, y: 14.5)
            pawF.zPosition = 3
            let sleeve = shape(SKShapeNode(ellipseOf: CGSize(width: 8.5, height: 5.5)), crimson, CGPoint(x: 2.2, y: -0.8), z: 0)
            sleeve.strokeColor = gold; sleeve.lineWidth = 0.9
            pawF.addChild(sleeve)
            pawF.addChild(shape(SKShapeNode(circleOfRadius: 2.2), skin, CGPoint(x: 5.4, y: -0.4), z: 0.3))
            // 闪耀金元宝
            let ingot = SKNode()
            ingot.position = CGPoint(x: 6.4, y: 3.2)
            ingot.zPosition = 0.7
            let boat = CGMutablePath()
            boat.move(to: CGPoint(x: -5.8, y: 1.2))
            boat.addQuadCurve(to: CGPoint(x: -3.2, y: -2.4), control: CGPoint(x: -5.0, y: -2.2))
            boat.addLine(to: CGPoint(x: 3.2, y: -2.4))
            boat.addQuadCurve(to: CGPoint(x: 5.8, y: 1.2), control: CGPoint(x: 5.0, y: -2.2))
            boat.addQuadCurve(to: CGPoint(x: -5.8, y: 1.2), control: CGPoint(x: 0, y: -0.8))
            boat.closeSubpath()
            ingot.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 5.4, height: 4.2)), brightGold, CGPoint(x: 0, y: 1.2), z: 0))
            let boatShape = shape(SKShapeNode(path: boat), gold, .zero, z: 0.2)
            boatShape.strokeColor = warmAmber; boatShape.lineWidth = 0.7
            ingot.addChild(boatShape)
            ingot.addChild(shape(SKShapeNode(circleOfRadius: 0.9), ivory, CGPoint(x: -1.4, y: 2.0), z: 0.4))
            pawF.addChild(ingot)
            body.addChild(pawF)

            // 财神娃喜庆圆脸 + 红金双翅官帽
            let head = SKNode()
            head.position = CGPoint(x: 0.8, y: 27.0)
            head.zPosition = 4
            body.addChild(head)

            for sx in [-1.0, 1.0] as [CGFloat] {
                head.addChild(shape(SKShapeNode(circleOfRadius: 2.8), skin, CGPoint(x: sx * 9.4, y: -0.4), z: -0.2))
            }
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 19.8, height: 17.2)), skin, .zero, z: 0))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.5), cheek, CGPoint(x: -3.4, y: -2.2), z: 1.0))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.5), cheek, CGPoint(x: 7.6, y: -2.2), z: 1.0))
            addSparkleEye(to: head, at: CGPoint(x: -0.6, y: 1.4), r: 1.65, z: 1.5)
            addSparkleEye(to: head, at: CGPoint(x: 5.6, y: 1.4), r: 1.65, z: 1.5)

            // 眉开眼笑开心大嘴
            let cSmile = CGMutablePath()
            cSmile.move(to: CGPoint(x: -0.4, y: -2.6))
            cSmile.addQuadCurve(to: CGPoint(x: 5.8, y: -2.6), control: CGPoint(x: 2.7, y: -6.2))
            head.addChild(stroked(cSmile, crimson, width: 1.45, z: 1.6))

            // 招牌双翅红金财神帽
            for sx in [-1.0, 1.0] as [CGFloat] {
                let wing = shape(SKShapeNode(ellipseOf: CGSize(width: 9.5, height: 3.8)), crimson,
                                 CGPoint(x: sx * 12.2, y: 9.4), z: 1.7)
                wing.strokeColor = gold; wing.lineWidth = 1.0
                wing.zRotation = sx * 0.14
                head.addChild(wing)
                // 帽翅小金珠流苏
                head.addChild(shape(SKShapeNode(circleOfRadius: 1.2), gold, CGPoint(x: sx * 16.0, y: 7.6), z: 1.8))
            }
            let crownP = CGMutablePath()
            crownP.move(to: CGPoint(x: -8.6, y: 6.4))
            crownP.addLine(to: CGPoint(x: -7.4, y: 13.8))
            crownP.addQuadCurve(to: CGPoint(x: 7.4, y: 13.8), control: CGPoint(x: 0, y: 17.8))
            crownP.addLine(to: CGPoint(x: 8.6, y: 6.4))
            crownP.closeSubpath()
            let crown = shape(SKShapeNode(path: crownP), crimson, .zero, z: 2.0)
            crown.strokeColor = gold; crown.lineWidth = 1.0
            head.addChild(crown)
            head.addChild(shape(SKShapeNode(rectOf: CGSize(width: 17.6, height: 2.8), cornerRadius: 1.2), gold, CGPoint(x: 0, y: 6.8), z: 2.3))
            // 帽心金镶玉宝石
            let gem = shape(SKShapeNode(circleOfRadius: 2.5), jade, CGPoint(x: 1.6, y: 10.6), z: 2.4)
            gem.strokeColor = brightGold; gem.lineWidth = 1.1
            head.addChild(gem)

        case .polarBear:
            // MARK: 4 - 锦鲤宝（胖嘟嘟直立弹跳的红白金幸运锦鲤：半透明流光金鳍、丹顶吉印、招财小须）
            let finGold = NSColor(calibratedRed: 1.00, green: 0.84, blue: 0.34, alpha: 0.72)
            let finStroke = NSColor(calibratedRed: 0.98, green: 0.70, blue: 0.18, alpha: 0.92)
            let koiOrange = NSColor(calibratedRed: 0.96, green: 0.32, blue: 0.16, alpha: 1)

            // 飘逸双叶半透明金尾鳍（充当 Q 萌站立底座）
            let tailBase = SKNode()
            tailBase.position = CGPoint(x: 0, y: 4.5)
            tailBase.zPosition = 0.2
            for sx in [-1.0, 1.0] as [CGFloat] {
                let lobe = CGMutablePath()
                lobe.move(to: CGPoint(x: 0, y: 1.5))
                lobe.addQuadCurve(to: CGPoint(x: sx * 10.8, y: -4.2), control: CGPoint(x: sx * 9.5, y: 1.5))
                lobe.addQuadCurve(to: CGPoint(x: sx * 1.2, y: -2.2), control: CGPoint(x: sx * 5.2, y: -4.8))
                lobe.closeSubpath()
                let lobeNode = shape(SKShapeNode(path: lobe), finGold, .zero, z: sx > 0 ? 0.4 : 0)
                lobeNode.strokeColor = finStroke; lobeNode.lineWidth = 0.9
                tailBase.addChild(lobeNode)
            }
            body.addChild(tailBase)
            tailBase.run(.repeatForever(.sequence([
                .scaleX(to: 1.08, duration: 0.36),
                .scaleX(to: 0.92, duration: 0.36)
            ])))

            // 背部半透明飘逸金背鳍
            let dorsalP = CGMutablePath()
            dorsalP.move(to: CGPoint(x: -8.5, y: 21.5))
            dorsalP.addQuadCurve(to: CGPoint(x: -15.2, y: 13.5), control: CGPoint(x: -16.0, y: 20.5))
            dorsalP.addQuadCurve(to: CGPoint(x: -8.5, y: 9.5), control: CGPoint(x: -13.0, y: 9.8))
            dorsalP.closeSubpath()
            let dorsal = shape(SKShapeNode(path: dorsalP), finGold, .zero, z: 0.4)
            dorsal.strokeColor = finStroke; dorsal.lineWidth = 0.9
            body.addChild(dorsal)

            // 圆润白玉锦鲤身体 + 红白金三色吉纹
            let torso = shape(SKShapeNode(ellipseOf: CGSize(width: 23.0, height: 22.5)), ivory, CGPoint(x: 0, y: 14.8), z: 1.0)
            torso.strokeColor = NSColor(calibratedRed: 0.96, green: 0.86, blue: 0.72, alpha: 0.65); torso.lineWidth = 0.8
            body.addChild(torso)
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 11.0, height: 9.2)), crimson, CGPoint(x: -5.2, y: 16.5), z: 1.2))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.0, height: 6.5)), koiOrange, CGPoint(x: 4.5, y: 10.5), z: 1.2))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 6.2, height: 4.8)), gold, CGPoint(x: -3.2, y: 8.8), z: 1.3))
            // 颈间红绳与平安金铃铛
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 17.5, height: 2.6), cornerRadius: 1.2), crimson, CGPoint(x: 0.8, y: 22.4), z: 2.2))
            body.addChild(shape(SKShapeNode(circleOfRadius: 2.4), gold, CGPoint(x: 4.5, y: 20.6), z: 2.4))
            body.addChild(shape(SKShapeNode(circleOfRadius: 0.8), brightGold, CGPoint(x: 5.0, y: 21.2), z: 2.5))

            // 扇动半透明流光胸鳍 (pawF)
            pawF.position = CGPoint(x: 7.2, y: 15.2)
            pawF.zPosition = 3
            let pFinP = CGMutablePath()
            pFinP.move(to: .zero)
            pFinP.addQuadCurve(to: CGPoint(x: 8.8, y: -1.8), control: CGPoint(x: 6.2, y: 3.4))
            pFinP.addQuadCurve(to: CGPoint(x: 1.6, y: -4.8), control: CGPoint(x: 6.8, y: -5.2))
            pFinP.closeSubpath()
            let pFin = shape(SKShapeNode(path: pFinP), finGold, .zero, z: 0)
            pFin.strokeColor = finStroke; pFin.lineWidth = 0.9
            pawF.addChild(pFin)
            body.addChild(pawF)

            // 萌系锦鲤圆头 + 丹顶红吉印 + 小鱼须
            let head = SKNode()
            head.position = CGPoint(x: 1.4, y: 28.0)
            head.zPosition = 4
            body.addChild(head)

            // 头侧小飘逸金耳鳍
            let earFin = shape(SKShapeNode(ellipseOf: CGSize(width: 6.8, height: 4.0)), finGold, CGPoint(x: -10.0, y: 1.8), z: -0.2)
            earFin.strokeColor = finStroke; earFin.lineWidth = 0.8
            earFin.zRotation = -0.35
            head.addChild(earFin)

            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 21.0, height: 17.5)), ivory, .zero, z: 0))
            // 丹顶锦鲤额头红吉印 + 金色星芒
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.2, height: 5.8)), crimson, CGPoint(x: 2.0, y: 5.6), z: 0.9))
            let markP = CGMutablePath()
            markP.move(to: CGPoint(x: 2.0, y: 7.4))
            markP.addLine(to: CGPoint(x: 3.6, y: 5.6))
            markP.addLine(to: CGPoint(x: 2.0, y: 3.8))
            markP.addLine(to: CGPoint(x: 0.4, y: 5.6))
            markP.closeSubpath()
            head.addChild(shape(SKShapeNode(path: markP), brightGold, .zero, z: 1.2))

            // 闪亮鱼眼 + 腮红 + 呆萌嘟嘟嘴 + 金色鲤须
            addSparkleEye(to: head, at: CGPoint(x: -1.0, y: 1.2), r: 1.85, z: 1.5)
            addSparkleEye(to: head, at: CGPoint(x: 7.2, y: 1.2), r: 1.85, z: 1.5)
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: -3.8, y: -2.2), z: 1.1))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: 9.4, y: -2.2), z: 1.1))
            let koiMouth = shape(SKShapeNode(ellipseOf: CGSize(width: 3.4, height: 2.4)),
                                 NSColor(calibratedRed: 0.98, green: 0.46, blue: 0.50, alpha: 1),
                                 CGPoint(x: 3.8, y: -2.6), z: 1.5)
            head.addChild(koiMouth)

            let barbelL = CGMutablePath()
            barbelL.move(to: CGPoint(x: 1.2, y: -3.0))
            barbelL.addQuadCurve(to: CGPoint(x: -3.4, y: -5.4), control: CGPoint(x: -1.5, y: -3.0))
            head.addChild(stroked(barbelL, gold, width: 1.2, z: 1.8))
            let barbelR = CGMutablePath()
            barbelR.move(to: CGPoint(x: 6.4, y: -3.0))
            barbelR.addQuadCurve(to: CGPoint(x: 11.4, y: -5.0), control: CGPoint(x: 9.2, y: -2.8))
            head.addChild(stroked(barbelR, gold, width: 1.2, z: 1.8))

        case .elf:
            // MARK: 5 - 小玉兔（雪白广寒小玉兔：红金白毛领斗篷、长长萌耳配红蝴蝶结、手提发光小宫灯）
            let pinkEar = NSColor(calibratedRed: 1.00, green: 0.72, blue: 0.78, alpha: 1)
            let rubyEye = NSColor(calibratedRed: 0.46, green: 0.08, blue: 0.16, alpha: 1)

            // 蓬松白绒球小兔尾 + 红金绣花小鞋
            body.addChild(shape(SKShapeNode(circleOfRadius: 3.8), ivory, CGPoint(x: -10.0, y: 8.6), z: -0.3))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 7.8, height: 4.5)), crimson, CGPoint(x: -4.5, y: 2.3), z: 0))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 8.0, height: 4.5)), crimson, CGPoint(x: 5.2, y: 2.3), z: 2))
            body.addChild(shape(SKShapeNode(circleOfRadius: 1.3), gold, CGPoint(x: 7.4, y: 2.8), z: 2.2))

            // 红金拜年毛领斗篷
            let capeP = CGMutablePath()
            capeP.move(to: CGPoint(x: -10.8, y: 4.8))
            capeP.addQuadCurve(to: CGPoint(x: -6.8, y: 20.5), control: CGPoint(x: -9.8, y: 14.5))
            capeP.addLine(to: CGPoint(x: 6.8, y: 20.5))
            capeP.addQuadCurve(to: CGPoint(x: 10.8, y: 4.8), control: CGPoint(x: 9.8, y: 14.5))
            capeP.closeSubpath()
            let cape = shape(SKShapeNode(path: capeP), crimson, .zero, z: 1.0)
            cape.strokeColor = gold; cape.lineWidth = 1.0
            body.addChild(cape)
            // 斗篷底部白绒边 + 颈部软糯白毛领 + 金色小盘扣结
            body.addChild(shape(SKShapeNode(rectOf: CGSize(width: 21.0, height: 2.8), cornerRadius: 1.4), ivory, CGPoint(x: 0, y: 5.2), z: 1.4))
            body.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 17.5, height: 5.8)), ivory, CGPoint(x: 0.4, y: 19.6), z: 2.0))
            body.addChild(shape(SKShapeNode(circleOfRadius: 2.0), gold, CGPoint(x: 2.0, y: 17.8), z: 2.3))

            // 挥手小兔爪 + 手提小木杆与发光迷你宫灯
            pawF.position = CGPoint(x: 7.0, y: 15.0)
            pawF.zPosition = 3
            pawF.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 7.4, height: 4.6)), ivory, CGPoint(x: 2.4, y: -0.6), z: 0))
            let stick = CGMutablePath()
            stick.move(to: CGPoint(x: 4.4, y: -0.6))
            stick.addLine(to: CGPoint(x: 10.2, y: 4.2))
            pawF.addChild(stroked(stick, warmAmber, width: 1.4, z: 0.3))
            addMiniLantern(to: pawF, at: CGPoint(x: 10.0, y: 4.0), scale: 0.95, z: 0.6)
            body.addChild(pawF)

            // 软糯玉兔头 + 长兔耳 + 红金蝴蝶结
            let head = SKNode()
            head.position = CGPoint(x: 0.6, y: 26.8)
            head.zPosition = 4
            body.addChild(head)

            // 双长兔耳（微微抖动卖萌）
            let ears = SKNode()
            ears.position = CGPoint(x: 0, y: 6.5)
            ears.zPosition = -0.2
            for (ex, tilt) in [(-4.2 as CGFloat, 0.20 as CGFloat), (3.6 as CGFloat, -0.14 as CGFloat)] {
                let earNode = SKNode()
                earNode.position = CGPoint(x: ex, y: 0)
                earNode.zRotation = tilt
                earNode.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 5.8, height: 15.5)), ivory, CGPoint(x: 0, y: 7.0), z: 0))
                earNode.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 3.0, height: 11.2)), pinkEar, CGPoint(x: 0.2, y: 6.6), z: 0.2))
                ears.addChild(earNode)
            }
            ears.run(.repeatForever(.sequence([
                .wait(forDuration: 2.4),
                .rotate(toAngle: 0.08, duration: 0.14),
                .rotate(toAngle: -0.05, duration: 0.14),
                .rotate(toAngle: 0, duration: 0.14)
            ])))
            head.addChild(ears)

            // 耳畔喜庆红金蝴蝶结
            let bow = SKNode()
            bow.position = CGPoint(x: -4.4, y: 7.8)
            bow.zRotation = 0.25
            bow.zPosition = 2.0
            bow.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 5.2, height: 3.6)), crimson, CGPoint(x: -2.4, y: 0), z: 0))
            bow.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 5.2, height: 3.6)), crimson, CGPoint(x: 2.4, y: 0), z: 0))
            bow.addChild(shape(SKShapeNode(circleOfRadius: 1.6), gold, .zero, z: 0.3))
            head.addChild(bow)

            // 玉兔脸庞 + 红宝石亮眸 + 粉嫩三瓣嘴
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 19.6, height: 16.8)), ivory, .zero, z: 0))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: -3.6, y: -2.2), z: 1.0))
            head.addChild(shape(SKShapeNode(circleOfRadius: 2.3), cheek, CGPoint(x: 8.2, y: -2.2), z: 1.0))
            addSparkleEye(to: head, at: CGPoint(x: -0.8, y: 1.4), r: 1.75, z: 1.5, pupilColor: rubyEye)
            addSparkleEye(to: head, at: CGPoint(x: 5.8, y: 1.4), r: 1.75, z: 1.5, pupilColor: rubyEye)
            // 粉嫩小兔鼻与三瓣嘴
            head.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: 2.6, height: 1.8)), pinkEar, CGPoint(x: 2.8, y: -0.8), z: 1.5))
            let rMouth = CGMutablePath()
            rMouth.move(to: CGPoint(x: 2.8, y: -1.6))
            rMouth.addLine(to: CGPoint(x: 2.8, y: -3.0))
            rMouth.move(to: CGPoint(x: 0.8, y: -3.4))
            rMouth.addQuadCurve(to: CGPoint(x: 2.8, y: -2.8), control: CGPoint(x: 1.8, y: -4.6))
            rMouth.addQuadCurve(to: CGPoint(x: 4.8, y: -3.4), control: CGPoint(x: 3.8, y: -4.6))
            head.addChild(stroked(rMouth, NSColor(calibratedRed: 0.72, green: 0.28, blue: 0.36, alpha: 1), width: 1.1, z: 1.6))
        }

        return (root, body, pawF)
    }

    // MARK: - 春节红绳金竹云梯（中国结 + 喜庆流苏）

    /// 喜庆红绳竹节金梯：顶部点缀发光中国结与红穗流苏，尺寸与锚点完全对齐 `makeChristmasLadder`
    func makeSpringLadder(from startPt: CGPoint, to endPt: CGPoint) -> SKNode {
        let root = SKNode()
        root.zPosition = 8.4
        let dx = endPt.x - startPt.x
        let dy = endPt.y - startPt.y
        let len = max(24, hypot(dx, dy))
        let nx = -dy / len
        let ny = dx / len
        let halfW: CGFloat = 7.2

        let p1L = CGPoint(x: startPt.x + nx * halfW, y: startPt.y + ny * halfW)
        let p2L = CGPoint(x: endPt.x + nx * halfW,   y: endPt.y + ny * halfW)
        let p1R = CGPoint(x: startPt.x - nx * halfW, y: startPt.y - ny * halfW)
        let p2R = CGPoint(x: endPt.x - nx * halfW,   y: endPt.y - ny * halfW)

        let crimson    = NSColor(calibratedRed: 0.86, green: 0.12, blue: 0.17, alpha: 0.96)
        let bambooGold = NSColor(calibratedRed: 0.95, green: 0.76, blue: 0.28, alpha: 0.96)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.88, blue: 0.42, alpha: 1.0)

        // 两侧朱红锦绳主扶手
        let railP = CGMutablePath()
        railP.move(to: p1L); railP.addLine(to: p2L)
        railP.move(to: p1R); railP.addLine(to: p2R)
        let rails = SKShapeNode(path: railP)
        rails.strokeColor = crimson
        rails.lineWidth = 3.0
        rails.lineCap = .round
        root.addChild(rails)

        // 金线缠绕丝绸高光
        let twistP = CGMutablePath()
        for side in [-1.0, 1.0] as [CGFloat] {
            let sx = startPt.x + nx * halfW * side
            let sy = startPt.y + ny * halfW * side
            for step in 0...6 {
                let f = CGFloat(step) / 6.0
                let offset = (step.isMultiple(of: 2) ? 1.5 : -1.5) * side
                let pt = CGPoint(x: sx + dx * f + nx * offset, y: sy + dy * f + ny * offset)
                if step == 0 { twistP.move(to: pt) } else { twistP.addLine(to: pt) }
            }
        }
        let twist = SKShapeNode(path: twistP)
        twist.strokeColor = NSColor(calibratedRed: 1.0, green: 0.84, blue: 0.30, alpha: 0.72)
        twist.lineWidth = 1.2
        twist.lineCap = .round
        twist.zPosition = 0.3
        root.addChild(twist)

        // 金色竹节梯阶横档
        let rungs = max(4, Int(len / 13.0))
        let rungP = CGMutablePath()
        for i in 1..<rungs {
            let f = CGFloat(i) / CGFloat(rungs)
            let cx = startPt.x + dx * f
            let cy = startPt.y + dy * f
            rungP.move(to: CGPoint(x: cx + nx * (halfW - 0.3), y: cy + ny * (halfW - 0.3)))
            rungP.addLine(to: CGPoint(x: cx - nx * (halfW - 0.3), y: cy - ny * (halfW - 0.3)))
            // 中央竹节金环
            let joint = SKShapeNode(circleOfRadius: 1.5)
            joint.position = CGPoint(x: cx, y: cy)
            joint.fillColor = brightGold
            joint.strokeColor = .clear
            joint.zPosition = 0.5
            root.addChild(joint)
        }
        let rungShape = SKShapeNode(path: rungP)
        rungShape.strokeColor = bambooGold
        rungShape.lineWidth = 2.4
        rungShape.lineCap = .round
        rungShape.zPosition = 0.2
        root.addChild(rungShape)

        // 梯身点缀暖光小灯珠
        for k in 1...4 {
            let f = CGFloat(k) / 5.0
            let side: CGFloat = k.isMultiple(of: 2) ? 1 : -1
            let bead = SKShapeNode(circleOfRadius: 1.8)
            bead.position = CGPoint(x: startPt.x + dx * f + nx * halfW * side,
                                    y: startPt.y + dy * f + ny * halfW * side)
            bead.fillColor = k.isMultiple(of: 2) ? brightGold : crimson
            bead.strokeColor = .clear
            bead.glowWidth = 2.2
            bead.zPosition = 0.7
            root.addChild(bead)
        }

        // 发光中国结 + 红穗流苏
        func addChineseKnot(at pt: CGPoint, scale s: CGFloat, withTassel: Bool) {
            let knot = SKNode()
            knot.position = pt
            knot.zPosition = 1.2

            let halo = SKShapeNode(circleOfRadius: 8.5 * s)
            halo.fillColor = NSColor(calibratedRed: 1.0, green: 0.76, blue: 0.24, alpha: 0.28)
            halo.strokeColor = .clear
            halo.zPosition = -0.1
            knot.addChild(halo)

            // 菱形中国结盘长主体
            let d = 5.4 * s
            let dia = CGMutablePath()
            dia.move(to: CGPoint(x: 0, y: d))
            dia.addLine(to: CGPoint(x: d, y: 0))
            dia.addLine(to: CGPoint(x: 0, y: -d))
            dia.addLine(to: CGPoint(x: -d, y: 0))
            dia.closeSubpath()
            let core = SKShapeNode(path: dia)
            core.fillColor = crimson
            core.strokeColor = brightGold
            core.lineWidth = 1.15 * s
            core.zPosition = 0.2
            knot.addChild(core)

            // 四耳如意小环
            for (ex, ey) in [(0, d * 1.15), (d * 1.15, 0), (0, -d * 1.15), (-d * 1.15, 0)] as [(CGFloat, CGFloat)] {
                let ear = SKShapeNode(circleOfRadius: 1.8 * s)
                ear.position = CGPoint(x: ex, y: ey)
                ear.fillColor = .clear
                ear.strokeColor = crimson
                ear.lineWidth = 1.4 * s
                ear.zPosition = 0.1
                knot.addChild(ear)
            }
            // 内金线十字纹
            let cross = CGMutablePath()
            cross.move(to: CGPoint(x: -d * 0.45, y: 0)); cross.addLine(to: CGPoint(x: d * 0.45, y: 0))
            cross.move(to: CGPoint(x: 0, y: -d * 0.45)); cross.addLine(to: CGPoint(x: 0, y: d * 0.45))
            let crossNode = SKShapeNode(path: cross)
            crossNode.strokeColor = brightGold
            crossNode.lineWidth = 0.9 * s
            crossNode.zPosition = 0.3
            knot.addChild(crossNode)

            if withTassel {
                let cap = SKShapeNode(circleOfRadius: 1.4 * s)
                cap.position = CGPoint(x: 0, y: -d - 2.0 * s)
                cap.fillColor = brightGold
                cap.strokeColor = .clear
                cap.zPosition = 0.3
                knot.addChild(cap)

                let tasP = CGMutablePath()
                for tx in [-1.4 * s, 0, 1.4 * s] {
                    tasP.move(to: CGPoint(x: 0, y: -d - 2.4 * s))
                    tasP.addLine(to: CGPoint(x: tx, y: -d - 9.2 * s))
                }
                let tas = SKShapeNode(path: tasP)
                tas.strokeColor = crimson
                tas.lineWidth = 1.1 * s
                tas.lineCap = .round
                tas.zPosition = 0.15
                knot.addChild(tas)
            }

            root.addChild(knot)
        }

        let topPt = startPt.y >= endPt.y ? startPt : endPt
        let botPt = startPt.y >= endPt.y ? endPt : startPt
        let midPt = CGPoint(x: (startPt.x + endPt.x) * 0.5, y: (startPt.y + endPt.y) * 0.5)
        addChineseKnot(at: CGPoint(x: topPt.x, y: topPt.y + 3), scale: 1.15, withTassel: true)
        addChineseKnot(at: midPt, scale: 0.78, withTassel: false)
        addChineseKnot(at: CGPoint(x: botPt.x + nx * halfW * 0.9, y: botPt.y + ny * halfW * 0.9), scale: 0.68, withTassel: true)

        root.alpha = 0
        root.run(.fadeIn(withDuration: 0.18))
        return root
    }

    // MARK: - 春节红金油纸伞降落伞

    /// 传统红金中国风油纸伞（从高空缓缓飘落时自动展开，锚点与尺寸对齐 `makeParachuteNode`）
    func makeSpringParachuteNode() -> SKNode {
        let root = SKNode()
        root.zPosition = -0.3

        let crimson    = NSColor(calibratedRed: 0.88, green: 0.13, blue: 0.18, alpha: 0.96)
        let vermilion  = NSColor(calibratedRed: 0.96, green: 0.28, blue: 0.20, alpha: 0.94)
        let gold       = NSColor(calibratedRed: 0.99, green: 0.81, blue: 0.26, alpha: 1)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.92, blue: 0.52, alpha: 1)
        let bamboo     = NSColor(calibratedRed: 0.78, green: 0.54, blue: 0.22, alpha: 0.95)

        // 中心金竹伞柄 + 四根金色丝绸拉绳连接到伙伴肩部 (0, 18)
        let shaftP = CGMutablePath()
        shaftP.move(to: CGPoint(x: 0, y: 17))
        shaftP.addLine(to: CGPoint(x: 0, y: 55.5))
        let shaft = SKShapeNode(path: shaftP)
        shaft.strokeColor = bamboo
        shaft.lineWidth = 1.9
        shaft.lineCap = .round
        shaft.zPosition = 0.1
        root.addChild(shaft)

        let cordP = CGMutablePath()
        for cx in [-19.5, -8.0, 8.0, 19.5] as [CGFloat] {
            cordP.move(to: CGPoint(x: 0, y: 18))
            cordP.addLine(to: CGPoint(x: cx, y: 38))
        }
        let cords = SKShapeNode(path: cordP)
        cords.strokeColor = NSColor(calibratedRed: 1.0, green: 0.85, blue: 0.42, alpha: 0.72)
        cords.lineWidth = 0.95
        cords.zPosition = 0.2
        root.addChild(cords)

        // 柔暖伞下金光氛围
        let glow = SKShapeNode(ellipseOf: CGSize(width: 46, height: 18))
        glow.position = CGPoint(x: 0, y: 44)
        glow.fillColor = NSColor(calibratedRed: 1.0, green: 0.76, blue: 0.28, alpha: 0.22)
        glow.strokeColor = .clear
        glow.zPosition = 0.0
        root.addChild(glow)

        // 红金油纸伞弧面花瓣伞盖
        let dome = CGMutablePath()
        dome.move(to: CGPoint(x: -24, y: 38))
        dome.addQuadCurve(to: CGPoint(x: 0, y: 55.5), control: CGPoint(x: -14, y: 53.5))
        dome.addQuadCurve(to: CGPoint(x: 24, y: 38), control: CGPoint(x: 14, y: 53.5))
        dome.addQuadCurve(to: CGPoint(x: 16, y: 38), control: CGPoint(x: 20, y: 40.4))
        dome.addQuadCurve(to: CGPoint(x: 8, y: 38), control: CGPoint(x: 12, y: 40.6))
        dome.addQuadCurve(to: CGPoint(x: 0, y: 38), control: CGPoint(x: 4, y: 40.8))
        dome.addQuadCurve(to: CGPoint(x: -8, y: 38), control: CGPoint(x: -4, y: 40.8))
        dome.addQuadCurve(to: CGPoint(x: -16, y: 38), control: CGPoint(x: -12, y: 40.6))
        dome.addQuadCurve(to: CGPoint(x: -24, y: 38), control: CGPoint(x: -20, y: 40.4))
        dome.closeSubpath()
        let canopy = SKShapeNode(path: dome)
        canopy.fillColor = crimson
        canopy.strokeColor = gold
        canopy.lineWidth = 1.3
        canopy.zPosition = 0.5
        root.addChild(canopy)

        // 伞面朱砂暖金中央拼幅
        let centerPanel = CGMutablePath()
        centerPanel.move(to: CGPoint(x: -8, y: 38.4))
        centerPanel.addQuadCurve(to: CGPoint(x: 0, y: 55.0), control: CGPoint(x: -5, y: 50))
        centerPanel.addQuadCurve(to: CGPoint(x: 8, y: 38.4), control: CGPoint(x: 5, y: 50))
        centerPanel.closeSubpath()
        let panel = SKShapeNode(path: centerPanel)
        panel.fillColor = vermilion
        panel.strokeColor = .clear
        panel.zPosition = 0.65
        root.addChild(panel)

        // 放射状金色竹伞骨
        let ribsP = CGMutablePath()
        for rx in [-16.0, -8.0, 0.0, 8.0, 16.0] as [CGFloat] {
            ribsP.move(to: CGPoint(x: 0, y: 55.2))
            ribsP.addQuadCurve(to: CGPoint(x: rx, y: 38.2), control: CGPoint(x: rx * 0.55, y: 48.5))
        }
        let ribs = SKShapeNode(path: ribsP)
        ribs.strokeColor = NSColor(calibratedRed: 1.0, green: 0.86, blue: 0.36, alpha: 0.85)
        ribs.lineWidth = 1.0
        ribs.zPosition = 0.8
        root.addChild(ribs)

        // 伞面点缀几朵小金梅花点
        for (px, py) in [(-11.5, 43.2), (0, 45.8), (11.5, 43.2)] as [(CGFloat, CGFloat)] {
            let blossom = SKShapeNode(circleOfRadius: 1.8)
            blossom.position = CGPoint(x: px, y: py)
            blossom.fillColor = brightGold
            blossom.strokeColor = .clear
            blossom.zPosition = 0.9
            root.addChild(blossom)
        }

        // 伞顶金宝珠顶饰
        let finial = SKShapeNode(circleOfRadius: 2.7)
        finial.position = CGPoint(x: 0, y: 56.2)
        finial.fillColor = gold
        finial.strokeColor = brightGold
        finial.lineWidth = 0.7
        finial.zPosition = 1.0
        root.addChild(finial)

        // 伞沿左右双红穗小流苏
        for sx in [-1.0, 1.0] as [CGFloat] {
            let bead = SKShapeNode(circleOfRadius: 1.3)
            bead.position = CGPoint(x: sx * 23.0, y: 37.5)
            bead.fillColor = gold
            bead.strokeColor = .clear
            bead.zPosition = 0.9
            root.addChild(bead)

            let tasP = CGMutablePath()
            tasP.move(to: CGPoint(x: sx * 23.0, y: 36.8))
            tasP.addLine(to: CGPoint(x: sx * 23.0, y: 30.8))
            let tas = SKShapeNode(path: tasP)
            tas.strokeColor = crimson
            tas.lineWidth = 1.4
            tas.lineCap = .round
            tas.zPosition = 0.85
            root.addChild(tas)
        }

        root.setScale(0.15)
        root.run(.sequence([.scale(to: 1.08, duration: 0.14), .scale(to: 1.0, duration: 0.10)]))
        return root
    }

    // MARK: - 春节惊喜小彩蛋收藏品（0: 红包 / 1: 金元宝 / 2: 冰糖葫芦 / 3: 迷你红灯笼）

    func makeSpringMiniPrizeNode(kind: Int) -> SKNode {
        let node = SKNode()
        let glow = SKShapeNode(circleOfRadius: 12.5)
        glow.fillColor = NSColor(calibratedRed: 1.0, green: 0.84, blue: 0.34, alpha: 0.36)
        glow.strokeColor = .clear
        glow.zPosition = -1
        node.addChild(glow)

        func addS(_ s: SKShapeNode, _ col: NSColor, _ pos: CGPoint = .zero, z: CGFloat = 0) {
            s.fillColor = col
            s.strokeColor = .clear
            s.position = pos
            s.zPosition = z
            node.addChild(s)
        }

        let crimson    = NSColor(calibratedRed: 0.90, green: 0.13, blue: 0.18, alpha: 1)
        let deepRed    = NSColor(calibratedRed: 0.72, green: 0.08, blue: 0.13, alpha: 1)
        let gold       = NSColor(calibratedRed: 0.99, green: 0.80, blue: 0.24, alpha: 1)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.92, blue: 0.52, alpha: 1)
        let warmAmber  = NSColor(calibratedRed: 0.92, green: 0.60, blue: 0.16, alpha: 1)

        switch ((kind % 4) + 4) % 4 {
        case 0: // 0: 喜庆利是红包
            let env = SKShapeNode(rectOf: CGSize(width: 11.4, height: 14.4), cornerRadius: 1.8)
            env.fillColor = crimson
            env.strokeColor = gold
            env.lineWidth = 1.0
            env.zPosition = 0.2
            node.addChild(env)

            let flapP = CGMutablePath()
            flapP.move(to: CGPoint(x: -5.6, y: 6.4))
            flapP.addQuadCurve(to: CGPoint(x: 5.6, y: 6.4), control: CGPoint(x: 0, y: 0.2))
            flapP.closeSubpath()
            let flap = SKShapeNode(path: flapP)
            flap.fillColor = deepRed
            flap.strokeColor = gold
            flap.lineWidth = 0.9
            flap.zPosition = 0.5
            node.addChild(flap)

            addS(SKShapeNode(circleOfRadius: 2.5), gold, CGPoint(x: 0, y: 2.0), z: 0.8)
            addS(SKShapeNode(rectOf: CGSize(width: 1.4, height: 1.4)), crimson, CGPoint(x: 0, y: 2.0), z: 0.9)

        case 1: // 1: 闪耀大金元宝
            addS(SKShapeNode(ellipseOf: CGSize(width: 7.4, height: 5.8)), brightGold, CGPoint(x: 0, y: 2.2), z: 0.4)
            let boat = CGMutablePath()
            boat.move(to: CGPoint(x: -8.2, y: 1.8))
            boat.addQuadCurve(to: CGPoint(x: -4.8, y: -4.2), control: CGPoint(x: -7.2, y: -3.6))
            boat.addLine(to: CGPoint(x: 4.8, y: -4.2))
            boat.addQuadCurve(to: CGPoint(x: 8.2, y: 1.8), control: CGPoint(x: 7.2, y: -3.6))
            boat.addQuadCurve(to: CGPoint(x: -8.2, y: 1.8), control: CGPoint(x: 0, y: -1.4))
            boat.closeSubpath()
            let ingot = SKShapeNode(path: boat)
            ingot.fillColor = gold
            ingot.strokeColor = warmAmber
            ingot.lineWidth = 0.9
            ingot.zPosition = 0.8
            node.addChild(ingot)
            addS(SKShapeNode(circleOfRadius: 1.1), .white, CGPoint(x: -1.6, y: 3.0), z: 1.1)

        case 2: // 2: 晶莹冰糖葫芦
            let stickP = CGMutablePath()
            stickP.move(to: CGPoint(x: -5.4, y: -8.4))
            stickP.addLine(to: CGPoint(x: 5.4, y: 8.4))
            let stick = SKShapeNode(path: stickP)
            stick.strokeColor = NSColor(calibratedRed: 0.86, green: 0.68, blue: 0.36, alpha: 1)
            stick.lineWidth = 1.6
            stick.lineCap = .round
            stick.zPosition = 0.1
            node.addChild(stick)

            let hawCol = NSColor(calibratedRed: 0.88, green: 0.10, blue: 0.16, alpha: 1)
            let glaze  = NSColor(calibratedRed: 1.0, green: 0.94, blue: 0.86, alpha: 0.88)
            for tPos in [-0.30, 0.08, 0.46, 0.84] as [CGFloat] {
                let bx = -5.4 + 10.8 * (tPos * 0.5 + 0.5)
                let by = -8.4 + 16.8 * (tPos * 0.5 + 0.5)
                let berry = SKShapeNode(circleOfRadius: 2.75)
                berry.position = CGPoint(x: bx, y: by)
                berry.fillColor = hawCol
                berry.strokeColor = NSColor(calibratedRed: 1.0, green: 0.88, blue: 0.62, alpha: 0.55)
                berry.lineWidth = 0.7
                berry.zPosition = 0.6
                node.addChild(berry)
                addS(SKShapeNode(circleOfRadius: 0.85), glaze, CGPoint(x: bx - 0.8, y: by + 0.9), z: 0.9)
            }

        default: // 3: 迷你红宫灯
            let ring = SKShapeNode(circleOfRadius: 1.8)
            ring.position = CGPoint(x: 0, y: 7.4)
            ring.fillColor = .clear
            ring.strokeColor = gold
            ring.lineWidth = 1.1
            ring.zPosition = 0.3
            node.addChild(ring)

            let body = SKShapeNode(ellipseOf: CGSize(width: 11.6, height: 10.2))
            body.position = CGPoint(x: 0, y: 0.6)
            body.fillColor = crimson
            body.strokeColor = gold
            body.lineWidth = 1.0
            body.zPosition = 0.5
            node.addChild(body)

            addS(SKShapeNode(ellipseOf: CGSize(width: 4.8, height: 7.6)),
                 NSColor(calibratedRed: 1.0, green: 0.66, blue: 0.24, alpha: 0.52),
                 CGPoint(x: 0, y: 0.6), z: 0.7)
            addS(SKShapeNode(rectOf: CGSize(width: 6.2, height: 1.9), cornerRadius: 0.7), gold, CGPoint(x: 0, y: 5.6), z: 0.9)
            addS(SKShapeNode(rectOf: CGSize(width: 5.8, height: 1.8), cornerRadius: 0.7), gold, CGPoint(x: 0, y: -4.4), z: 0.9)

            let tasP = CGMutablePath()
            for tx in [-1.4, 0.0, 1.4] as [CGFloat] {
                tasP.move(to: CGPoint(x: 0, y: -5.2))
                tasP.addLine(to: CGPoint(x: tx, y: -9.8))
            }
            let tas = SKShapeNode(path: tasP)
            tas.strokeColor = crimson
            tas.lineWidth = 1.1
            tas.lineCap = .round
            tas.zPosition = 0.6
            node.addChild(tas)
        }
        return node
    }

    // MARK: - 新春福娃雪人装饰（role 0: 底座唐装衣摆与盘扣 / role 1: 锦绣红围巾、菱形金福牌与灯笼鞭炮小手 / role 2: 虎头福帽与喜庆眉眼）

    func makeSpringSnowmanDecor(for role: Int, radius r: CGFloat) -> SKNode {
        let node = SKNode()
        node.zPosition = 0.5

        let crimson    = NSColor(calibratedRed: 0.86, green: 0.12, blue: 0.17, alpha: 1)
        let deepRed    = NSColor(calibratedRed: 0.66, green: 0.08, blue: 0.13, alpha: 1)
        let gold       = NSColor(calibratedRed: 0.99, green: 0.80, blue: 0.24, alpha: 1)
        let brightGold = NSColor(calibratedRed: 1.00, green: 0.92, blue: 0.52, alpha: 1)
        let cream      = NSColor(calibratedRed: 0.99, green: 0.96, blue: 0.90, alpha: 1)
        let dark       = NSColor(calibratedWhite: 0.10, alpha: 1)
        let cheek      = NSColor(calibratedRed: 1.00, green: 0.52, blue: 0.60, alpha: 0.78)

        func shape(_ s: SKShapeNode, _ col: NSColor, _ pos: CGPoint = .zero, z: CGFloat = 0) -> SKShapeNode {
            s.fillColor = col
            s.strokeColor = .clear
            s.position = pos
            s.zPosition = z
            return s
        }

        switch role {
        case 0:
            // 底部雪球：唐装朱红下摆 + 金边滚饰 + 两颗耀眼金盘扣
            let hemP = CGMutablePath()
            hemP.move(to: CGPoint(x: -r * 0.82, y: -r * 0.26))
            hemP.addQuadCurve(to: CGPoint(x: r * 0.82, y: -r * 0.26), control: CGPoint(x: 0, y: -r * 0.08))
            hemP.addQuadCurve(to: CGPoint(x: r * 0.74, y: -r * 0.66), control: CGPoint(x: r * 0.84, y: -r * 0.48))
            hemP.addQuadCurve(to: CGPoint(x: -r * 0.74, y: -r * 0.66), control: CGPoint(x: 0, y: -r * 0.92))
            hemP.addQuadCurve(to: CGPoint(x: -r * 0.82, y: -r * 0.26), control: CGPoint(x: -r * 0.84, y: -r * 0.48))
            hemP.closeSubpath()
            let hem = shape(SKShapeNode(path: hemP), crimson, .zero, z: 0.1)
            hem.strokeColor = gold
            hem.lineWidth = max(1.0, r * 0.08)
            node.addChild(hem)

            // 下摆金色吉祥云纹点缀
            for sx in [-0.44, 0.0, 0.44] as [CGFloat] {
                node.addChild(shape(SKShapeNode(circleOfRadius: max(1.0, r * 0.08)),
                                    brightGold, CGPoint(x: sx * r, y: -r * 0.56), z: 0.3))
            }

            // 两对精致金色盘扣（横向金杠 + 中心金珠）
            for fy in [r * 0.30, -r * 0.02] {
                let bar = shape(SKShapeNode(rectOf: CGSize(width: r * 0.54, height: max(1.4, r * 0.11)),
                                            cornerRadius: max(0.6, r * 0.05)),
                                gold, CGPoint(x: 0, y: fy), z: 0.4)
                bar.strokeColor = deepRed
                bar.lineWidth = max(0.5, r * 0.03)
                node.addChild(bar)
                node.addChild(shape(SKShapeNode(circleOfRadius: max(1.0, r * 0.085)),
                                    brightGold, CGPoint(x: 0, y: fy), z: 0.5))
                for sx in [-1.0, 1.0] as [CGFloat] {
                    node.addChild(shape(SKShapeNode(circleOfRadius: max(0.8, r * 0.065)),
                                        crimson, CGPoint(x: sx * r * 0.24, y: fy), z: 0.5))
                }
            }

        case 1:
            // 中段雪球：锦绣红丝巾配金穗 + 菱形金边「福」字胸牌 + 喜庆双臂（左持小鞭炮、右提红灯笼）
            let scarf = shape(SKShapeNode(rect: CGRect(x: -r * 0.86, y: r * 0.68, width: r * 1.72, height: r * 0.32),
                                          cornerRadius: r * 0.14),
                              crimson, .zero, z: 0.6)
            scarf.strokeColor = gold
            scarf.lineWidth = max(0.8, r * 0.06)
            node.addChild(scarf)

            // 垂落右侧的红绸围巾尾 + 金色流苏穗
            let tailNode = SKNode()
            tailNode.position = CGPoint(x: r * 0.48, y: r * 0.72)
            tailNode.zRotation = -0.14
            tailNode.zPosition = 0.7
            let tailRect = shape(SKShapeNode(rect: CGRect(x: -r * 0.16, y: -r * 0.78, width: r * 0.32, height: r * 0.82),
                                             cornerRadius: r * 0.08),
                                 crimson, .zero, z: 0)
            tailRect.strokeColor = gold
            tailRect.lineWidth = max(0.6, r * 0.04)
            tailNode.addChild(tailRect)
            for fx in [-0.10, 0.0, 0.10] as [CGFloat] {
                let fringe = CGMutablePath()
                fringe.move(to: CGPoint(x: fx * r, y: -r * 0.76))
                fringe.addLine(to: CGPoint(x: fx * r, y: -r * 0.98))
                let fn = SKShapeNode(path: fringe)
                fn.strokeColor = brightGold
                fn.lineWidth = max(0.8, r * 0.06)
                fn.lineCap = .round
                fn.zPosition = 0.2
                tailNode.addChild(fn)
            }
            node.addChild(tailNode)

            // 菱形金边红底「福」胸牌
            let d = r * 0.56
            let diaP = CGMutablePath()
            diaP.move(to: CGPoint(x: 0, y: d))
            diaP.addLine(to: CGPoint(x: d, y: 0))
            diaP.addLine(to: CGPoint(x: 0, y: -d))
            diaP.addLine(to: CGPoint(x: -d, y: 0))
            diaP.closeSubpath()
            let plaque = SKShapeNode(path: diaP)
            plaque.position = CGPoint(x: 0, y: -r * 0.08)
            plaque.fillColor = crimson
            plaque.strokeColor = gold
            plaque.lineWidth = max(1.1, r * 0.09)
            plaque.zPosition = 0.8
            node.addChild(plaque)

            let fu = SKLabelNode(text: "福")
            fu.fontName = "PingFangSC-Semibold"
            fu.fontSize = max(7.0, r * 0.64)
            fu.fontColor = brightGold
            fu.verticalAlignmentMode = .center
            fu.horizontalAlignmentMode = .center
            fu.position = CGPoint(x: 0, y: -r * 0.09)
            fu.zPosition = 1.0
            node.addChild(fu)

            // 左右喜庆红袖双臂 + 白毛袖口
            for sx in [-1.0, 1.0] as [CGFloat] {
                let armP = CGMutablePath()
                armP.move(to: CGPoint(x: sx * r * 0.82, y: r * 0.16))
                armP.addLine(to: CGPoint(x: sx * r * 1.48, y: r * 0.44))
                let sleeve = SKShapeNode(path: armP)
                sleeve.strokeColor = crimson
                sleeve.lineWidth = max(2.6, r * 0.26)
                sleeve.lineCap = .round
                sleeve.zPosition = 0.3
                node.addChild(sleeve)

                node.addChild(shape(SKShapeNode(circleOfRadius: max(1.5, r * 0.14)),
                                    cream, CGPoint(x: sx * r * 1.42, y: r * 0.41), z: 0.45))
                node.addChild(shape(SKShapeNode(circleOfRadius: max(1.3, r * 0.12)),
                                    gold, CGPoint(x: sx * r * 1.56, y: r * 0.48), z: 0.5))
            }

            // 左手提一串喜庆小鞭炮
            let fcX = -r * 1.62
            let fcTopY = r * 0.46
            let fcCord = CGMutablePath()
            fcCord.move(to: CGPoint(x: fcX, y: fcTopY))
            fcCord.addLine(to: CGPoint(x: fcX, y: fcTopY - r * 0.92))
            let fcLine = SKShapeNode(path: fcCord)
            fcLine.strokeColor = gold
            fcLine.lineWidth = max(0.8, r * 0.06)
            fcLine.zPosition = 0.55
            node.addChild(fcLine)
            for k in 0..<3 {
                let py = fcTopY - r * (0.28 + CGFloat(k) * 0.24)
                let dir: CGFloat = k.isMultiple(of: 2) ? -1 : 1
                let crk = shape(SKShapeNode(rectOf: CGSize(width: r * 0.34, height: max(1.6, r * 0.14)),
                                            cornerRadius: max(0.5, r * 0.04)),
                                crimson, CGPoint(x: fcX + dir * r * 0.10, y: py), z: 0.65)
                crk.strokeColor = gold
                crk.lineWidth = max(0.4, r * 0.03)
                crk.zRotation = dir * 0.32
                node.addChild(crk)
            }
            // 鞭炮底火星闪光
            let spark = shape(SKShapeNode(circleOfRadius: max(1.2, r * 0.11)),
                              brightGold, CGPoint(x: fcX, y: fcTopY - r * 0.96), z: 0.8)
            spark.glowWidth = max(1.2, r * 0.14)
            node.addChild(spark)

            // 右手提发光红金迷你小灯笼
            let lanX = r * 1.66
            let lanY = r * 0.04
            let lanCord = CGMutablePath()
            lanCord.move(to: CGPoint(x: r * 1.56, y: r * 0.48))
            lanCord.addLine(to: CGPoint(x: lanX, y: lanY + r * 0.24))
            let lanLine = SKShapeNode(path: lanCord)
            lanLine.strokeColor = gold
            lanLine.lineWidth = max(0.8, r * 0.06)
            lanLine.zPosition = 0.55
            node.addChild(lanLine)

            let lanHalo = shape(SKShapeNode(circleOfRadius: r * 0.46),
                                NSColor(calibratedRed: 1.0, green: 0.78, blue: 0.24, alpha: 0.32),
                                CGPoint(x: lanX, y: lanY), z: 0.4)
            node.addChild(lanHalo)
            let lanBody = shape(SKShapeNode(ellipseOf: CGSize(width: r * 0.48, height: r * 0.42)),
                                crimson, CGPoint(x: lanX, y: lanY), z: 0.65)
            lanBody.strokeColor = gold
            lanBody.lineWidth = max(0.6, r * 0.05)
            node.addChild(lanBody)
            node.addChild(shape(SKShapeNode(rectOf: CGSize(width: r * 0.26, height: max(1.0, r * 0.08))),
                                gold, CGPoint(x: lanX, y: lanY + r * 0.22), z: 0.75))
            node.addChild(shape(SKShapeNode(rectOf: CGSize(width: r * 0.24, height: max(1.0, r * 0.08))),
                                gold, CGPoint(x: lanX, y: lanY - r * 0.22), z: 0.75))
            let lanTas = CGMutablePath()
            lanTas.move(to: CGPoint(x: lanX, y: lanY - r * 0.24))
            lanTas.addLine(to: CGPoint(x: lanX, y: lanY - r * 0.52))
            let lanTasNode = SKShapeNode(path: lanTas)
            lanTasNode.strokeColor = crimson
            lanTasNode.lineWidth = max(0.9, r * 0.07)
            lanTasNode.lineCap = .round
            lanTasNode.zPosition = 0.6
            node.addChild(lanTasNode)

        default:
            // role == 2 头部雪球：萌趣红金虎头瓜皮福帽 + 金色绒球 + 粉腮 + 闪亮眼睛 + 喜庆笑脸
            // 闪亮眉眼
            for sx in [-1.0, 1.0] as [CGFloat] {
                let ex = sx * r * 0.31
                let ey = r * 0.16
                let eyeR = max(1.2, r * 0.125)
                node.addChild(shape(SKShapeNode(circleOfRadius: eyeR), dark, CGPoint(x: ex, y: ey), z: 0.4))
                node.addChild(shape(SKShapeNode(circleOfRadius: max(0.5, eyeR * 0.38)),
                                    .white, CGPoint(x: ex + eyeR * 0.28, y: ey + eyeR * 0.30), z: 0.55))
            }
            // 红扑扑福娃腮红
            for sx in [-1.0, 1.0] as [CGFloat] {
                node.addChild(shape(SKShapeNode(ellipseOf: CGSize(width: r * 0.34, height: r * 0.22)),
                                    cheek, CGPoint(x: sx * r * 0.52, y: -r * 0.10), z: 0.35))
            }
            // 迷你可爱小鼻点 + 灿烂弯月笑容
            node.addChild(shape(SKShapeNode(circleOfRadius: max(0.8, r * 0.07)),
                                NSColor(calibratedRed: 0.98, green: 0.46, blue: 0.42, alpha: 1),
                                CGPoint(x: 0, y: -r * 0.02), z: 0.45))
            let smileP = CGMutablePath()
            smileP.move(to: CGPoint(x: -r * 0.28, y: -r * 0.24))
            smileP.addQuadCurve(to: CGPoint(x: r * 0.28, y: -r * 0.24), control: CGPoint(x: 0, y: -r * 0.50))
            let smileNode = SKShapeNode(path: smileP)
            smileNode.strokeColor = crimson
            smileNode.lineWidth = max(1.1, r * 0.10)
            smileNode.lineCap = .round
            smileNode.zPosition = 0.5
            node.addChild(smileNode)

            // 虎头耳饰（位于帽顶两侧）
            for sx in [-1.0, 1.0] as [CGFloat] {
                let ear = shape(SKShapeNode(circleOfRadius: max(2.2, r * 0.27)),
                                crimson, CGPoint(x: sx * r * 0.68, y: r * 1.12), z: 0.5)
                ear.strokeColor = gold
                ear.lineWidth = max(0.8, r * 0.07)
                node.addChild(ear)
                node.addChild(shape(SKShapeNode(circleOfRadius: max(1.1, r * 0.14)),
                                    brightGold, CGPoint(x: sx * r * 0.68, y: r * 1.12), z: 0.6))
            }

            // 瓜皮福帽红绸帽冠
            let crownP = CGMutablePath()
            crownP.move(to: CGPoint(x: -r * 0.80, y: r * 0.64))
            crownP.addQuadCurve(to: CGPoint(x: r * 0.80, y: r * 0.64), control: CGPoint(x: 0, y: r * 1.88))
            crownP.closeSubpath()
            let crown = shape(SKShapeNode(path: crownP), crimson, .zero, z: 0.7)
            crown.strokeColor = gold
            crown.lineWidth = max(0.9, r * 0.07)
            node.addChild(crown)

            // 帽冠金丝瓜棱线
            for sx in [-0.36, 0.36] as [CGFloat] {
                let seam = CGMutablePath()
                seam.move(to: CGPoint(x: 0, y: r * 1.38))
                seam.addQuadCurve(to: CGPoint(x: sx * r, y: r * 0.68), control: CGPoint(x: sx * r * 0.75, y: r * 1.12))
                let seamNode = SKShapeNode(path: seam)
                seamNode.strokeColor = NSColor(calibratedRed: 1.0, green: 0.86, blue: 0.36, alpha: 0.78)
                seamNode.lineWidth = max(0.7, r * 0.05)
                seamNode.zPosition = 0.8
                node.addChild(seamNode)
            }

            // 软糯白毛边帽檐（配金线装饰）
            let brim = shape(SKShapeNode(rectOf: CGSize(width: r * 1.72, height: max(2.2, r * 0.28)),
                                         cornerRadius: max(1.1, r * 0.14)),
                             cream, CGPoint(x: 0, y: r * 0.66), z: 0.9)
            brim.strokeColor = gold
            brim.lineWidth = max(0.7, r * 0.05)
            node.addChild(brim)

            // 帽心金饰菱形吉徽
            let em = r * 0.22
            let emP = CGMutablePath()
            emP.move(to: CGPoint(x: 0, y: r * 0.96 + em))
            emP.addLine(to: CGPoint(x: em, y: r * 0.96))
            emP.addLine(to: CGPoint(x: 0, y: r * 0.96 - em))
            emP.addLine(to: CGPoint(x: -em, y: r * 0.96))
            emP.closeSubpath()
            node.addChild(shape(SKShapeNode(path: emP), brightGold, .zero, z: 0.95))

            // 帽顶蓬松金绒球
            let pom = shape(SKShapeNode(circleOfRadius: max(2.0, r * 0.24)),
                            gold, CGPoint(x: 0, y: r * 1.44), z: 1.0)
            pom.strokeColor = brightGold
            pom.lineWidth = max(0.6, r * 0.05)
            node.addChild(pom)

            // 帽檐两侧俏皮小红金穗
            for sx in [-1.0, 1.0] as [CGFloat] {
                let drop = CGMutablePath()
                drop.move(to: CGPoint(x: sx * r * 0.78, y: r * 0.56))
                drop.addLine(to: CGPoint(x: sx * r * 0.86, y: r * 0.20))
                let dropNode = SKShapeNode(path: drop)
                dropNode.strokeColor = crimson
                dropNode.lineWidth = max(0.9, r * 0.07)
                dropNode.lineCap = .round
                dropNode.zPosition = 0.85
                node.addChild(dropNode)
                node.addChild(shape(SKShapeNode(circleOfRadius: max(0.9, r * 0.08)),
                                    gold, CGPoint(x: sx * r * 0.86, y: r * 0.18), z: 0.9))
            }
        }

        return node
    }
}
