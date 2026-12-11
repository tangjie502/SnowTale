import Foundation
import AVFoundation

// MARK: - 新春五声调式八音盒程序化合成器（纯 AVAudioEngine + PCM 缓冲，零外部依赖）

@MainActor final class SpringMusicSynth {
    struct TrackDef {
        let title: String
        let subtitle: String
    }

    static let trackDefs: [TrackDef] = [
        TrackDef(title: "瑞雪贺岁 · 喜庆锣鼓", subtitle: "五声调式 · 新春喜庆八音盒"),
        TrackDef(title: "红梅映雪 · 古筝清音", subtitle: "宫商角徵羽 · 古筝风铃清音"),
        TrackDef(title: "灯火阑珊 · 宫灯夜曲", subtitle: "宫灯夜曲 · 暖金钟琴摇篮"),
        TrackDef(title: "恭贺新禧 · 迎春小调", subtitle: "迎春小调 · 欢快民乐合奏"),
    ]

    var volume: Float = 0.68 {
        didSet { playerNode?.volume = volume }
    }
    var onTrackFinished: (() -> Void)?

    private(set) var currentTrackIndex: Int?
    private(set) var isPlaying = false

    private var engine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var hasScheduledBuffer = false
    private var playbackToken: UInt64 = 0
    private var bufferCache: [Int: AVAudioPCMBuffer] = [:]

    nonisolated private static let sampleRate: Double = 44_100.0
    private static let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)

    func play(trackIndex: Int) {
        let idx = max(0, min(trackIndex, Self.trackDefs.count - 1))

        // 若正处于同一曲目的暂停状态，直接无缝续播
        if currentTrackIndex == idx, hasScheduledBuffer, !isPlaying,
           let eng = engine, let node = playerNode {
            do {
                if !eng.isRunning { try eng.start() }
                node.volume = volume
                node.play()
                isPlaying = true
                return
            } catch {
                // 引擎重建兜底
            }
        }

        guard let fmt = Self.format else {
            isPlaying = false
            return
        }

        let buffer: AVAudioPCMBuffer
        if let cached = bufferCache[idx] {
            buffer = cached
        } else if let rendered = Self.renderTrackBuffer(index: idx, format: fmt) {
            bufferCache[idx] = rendered
            buffer = rendered
        } else {
            isPlaying = false
            return
        }

        let (eng, node) = ensureEngine(format: fmt)
        playbackToken &+= 1
        let token = playbackToken
        currentTrackIndex = idx

        do {
            if !eng.isRunning { try eng.start() }
            node.stop()
            node.volume = volume
            hasScheduledBuffer = true
            isPlaying = true
            node.scheduleBuffer(buffer, at: nil, options: []) { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self = self,
                          self.playbackToken == token,
                          self.isPlaying else { return }
                    self.hasScheduledBuffer = false
                    self.onTrackFinished?()
                }
            }
            node.play()
        } catch {
            hasScheduledBuffer = false
            isPlaying = false
        }
    }

    func pause() {
        guard isPlaying else { return }
        isPlaying = false
        playerNode?.pause()
    }

    func stop() {
        playbackToken &+= 1
        isPlaying = false
        hasScheduledBuffer = false
        currentTrackIndex = nil
        playerNode?.stop()
    }

    private func ensureEngine(format: AVAudioFormat) -> (AVAudioEngine, AVAudioPlayerNode) {
        if let eng = engine, let node = playerNode {
            return (eng, node)
        }
        let eng = AVAudioEngine()
        let node = AVAudioPlayerNode()
        eng.attach(node)
        eng.connect(node, to: eng.mainMixerNode, format: format)
        node.volume = volume
        engine = eng
        playerNode = node
        return (eng, node)
    }

    // MARK: - 离线五声调式合成引擎

    private enum Voice {
        case guzheng
        case bell
        case bass
    }

    private struct NoteEvent {
        let beat: Double
        let durationBeats: Double
        let freq: Double
        let amp: Double
        let pan: Double
        let voice: Voice
    }

    private enum PercKind {
        case woodblock
        case softDrum
        case shimmer
    }

    private struct PercEvent {
        let beat: Double
        let amp: Double
        let pan: Double
        let kind: PercKind
    }

    private struct TrackScore {
        let bpm: Double
        let totalBeats: Double
        let notes: [NoteEvent]
        let percs: [PercEvent]
    }

    nonisolated private static func renderTrackBuffer(index: Int, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let score = buildScore(for: index)
        let secPerBeat = 60.0 / score.bpm
        let tailSeconds = 2.0
        let totalSeconds = score.totalBeats * secPerBeat + tailSeconds
        let frameCount = Int(totalSeconds * sampleRate)
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount)),
              let leftPtr = buffer.floatChannelData?[0],
              let rightPtr = buffer.floatChannelData?[1] else { return nil }
        buffer.frameLength = AVAudioFrameCount(frameCount)

        var mixL = [Double](repeating: 0.0, count: frameCount)
        var mixR = [Double](repeating: 0.0, count: frameCount)

        for note in score.notes {
            let startSec = note.beat * secPerBeat
            let durSec = max(0.12, note.durationBeats * secPerBeat)
            switch note.voice {
            case .guzheng:
                renderGuzheng(intoL: &mixL, R: &mixR, startSec: startSec, durSec: durSec,
                              freq: note.freq, amp: note.amp, pan: note.pan)
            case .bell:
                renderBell(intoL: &mixL, R: &mixR, startSec: startSec, durSec: durSec,
                           freq: note.freq, amp: note.amp, pan: note.pan)
            case .bass:
                renderBass(intoL: &mixL, R: &mixR, startSec: startSec, durSec: durSec,
                           freq: note.freq, amp: note.amp, pan: note.pan)
            }
        }

        for perc in score.percs {
            let startSec = perc.beat * secPerBeat
            renderPerc(intoL: &mixL, R: &mixR, startSec: startSec,
                       amp: perc.amp, pan: perc.pan, kind: perc.kind)
        }

        // 温暖立体声空间回声（左右不对称短延迟，赋予宫灯音乐盒空间感）
        let delayL = Int(0.185 * sampleRate)
        let delayR = Int(0.265 * sampleRate)
        var wetL = [Double](repeating: 0.0, count: frameCount)
        var wetR = [Double](repeating: 0.0, count: frameCount)
        for i in 0..<frameCount {
            let dL = i >= delayL ? (mixR[i - delayL] * 0.22 + wetL[i - delayL] * 0.24) : 0.0
            let dR = i >= delayR ? (mixL[i - delayR] * 0.20 + wetR[i - delayR] * 0.24) : 0.0
            wetL[i] = dL
            wetR[i] = dR
        }

        // 淡入淡出 + 软限幅（保证绝对零爆音、零截幅）
        let fadeInFrames = min(frameCount, Int(0.025 * sampleRate))
        let fadeOutFrames = min(frameCount, Int(0.45 * sampleRate))
        for i in 0..<frameCount {
            var env = 1.0
            if i < fadeInFrames {
                env = Double(i) / Double(max(1, fadeInFrames))
            } else if i > frameCount - fadeOutFrames {
                env = Double(frameCount - i) / Double(max(1, fadeOutFrames))
            }
            let rawL = (mixL[i] + wetL[i] * 0.65) * env
            let rawR = (mixR[i] + wetR[i] * 0.65) * env
            leftPtr[i] = Float(tanh(rawL * 1.15) * 0.84)
            rightPtr[i] = Float(tanh(rawR * 1.15) * 0.84)
        }

        return buffer
    }

    nonisolated private static func panGains(_ pan: Double) -> (Double, Double) {
        let clamped = max(-1.0, min(1.0, pan))
        let angle = (clamped + 1.0) * 0.25 * Double.pi
        return (cos(angle), sin(angle))
    }

    nonisolated private static func renderGuzheng(intoL: inout [Double], R: inout [Double],
                                                  startSec: Double, durSec: Double,
                                                  freq: Double, amp: Double, pan: Double) {
        let sr = sampleRate
        let startIdx = max(0, Int(startSec * sr))
        let decayTail = max(durSec * 1.85, 0.95)
        let endIdx = min(intoL.count, startIdx + Int(decayTail * sr))
        guard startIdx < endIdx else { return }
        let (gL, gR) = panGains(pan)
        let twoPi = 2.0 * Double.pi

        for i in startIdx..<endIdx {
            let t = Double(i - startIdx) / sr
            let attack = min(1.0, t / 0.0045)
            // 泛音随时间逐级柔化，模拟拨弦木质共鸣
            let d1 = exp(-3.1 * t / decayTail)
            let d2 = exp(-5.6 * t / decayTail)
            let d3 = exp(-9.2 * t / decayTail)
            let d4 = exp(-14.0 * t / decayTail)
            let vib = 1.0 + 0.0022 * sin(twoPi * 5.2 * t) * min(1.0, t / 0.18)
            let p = twoPi * freq * vib * t
            let body = sin(p) * d1
                + 0.44 * sin(p * 2.0) * d2
                + 0.21 * sin(p * 3.003) * d3
                + 0.09 * sin(p * 4.006) * d4
            let pluckSnap = t < 0.006 ? (0.14 * sin(twoPi * freq * 5.5 * t) * exp(-420.0 * t)) : 0.0
            let s = amp * attack * (body + pluckSnap)
            intoL[i] += s * gL
            R[i] += s * gR
        }
    }

    nonisolated private static func renderBell(intoL: inout [Double], R: inout [Double],
                                               startSec: Double, durSec: Double,
                                               freq: Double, amp: Double, pan: Double) {
        let sr = sampleRate
        let startIdx = max(0, Int(startSec * sr))
        let decayTail = max(durSec * 2.1, 1.25)
        let endIdx = min(intoL.count, startIdx + Int(decayTail * sr))
        guard startIdx < endIdx else { return }
        let (gL, gR) = panGains(pan)
        let twoPi = 2.0 * Double.pi

        for i in startIdx..<endIdx {
            let t = Double(i - startIdx) / sr
            let attack = min(1.0, t / 0.006)
            let d1 = exp(-3.4 * t / decayTail)
            let d2 = exp(-6.8 * t / decayTail)
            let d3 = exp(-11.5 * t / decayTail)
            let p = twoPi * freq * t
            let chime = sin(p) * d1
                + 0.34 * sin(p * 2.002) * d2
                + 0.15 * sin(p * 3.006) * d3
                + 0.05 * sin(p * 5.012) * exp(-18.0 * t / decayTail)
            let s = amp * attack * chime
            intoL[i] += s * gL
            R[i] += s * gR
        }
    }

    nonisolated private static func renderBass(intoL: inout [Double], R: inout [Double],
                                               startSec: Double, durSec: Double,
                                               freq: Double, amp: Double, pan: Double) {
        let sr = sampleRate
        let startIdx = max(0, Int(startSec * sr))
        let decayTail = max(durSec * 1.4, 0.75)
        let endIdx = min(intoL.count, startIdx + Int(decayTail * sr))
        guard startIdx < endIdx else { return }
        let (gL, gR) = panGains(pan)
        let twoPi = 2.0 * Double.pi

        for i in startIdx..<endIdx {
            let t = Double(i - startIdx) / sr
            let attack = min(1.0, t / 0.014)
            let env = exp(-2.8 * t / decayTail)
            let p = twoPi * freq * t
            let warm = sin(p) + 0.32 * sin(p * 2.0) * exp(-4.5 * t) + 0.08 * sin(p * 3.0) * exp(-8.0 * t)
            let s = amp * attack * env * warm
            intoL[i] += s * gL
            R[i] += s * gR
        }
    }

    nonisolated private static func renderPerc(intoL: inout [Double], R: inout [Double],
                                               startSec: Double, amp: Double, pan: Double, kind: PercKind) {
        let sr = sampleRate
        let startIdx = max(0, Int(startSec * sr))
        let dur: Double
        switch kind {
        case .woodblock: dur = 0.09
        case .softDrum:  dur = 0.28
        case .shimmer:   dur = 0.22
        }
        let endIdx = min(intoL.count, startIdx + Int(dur * sr))
        guard startIdx < endIdx else { return }
        let (gL, gR) = panGains(pan)
        let twoPi = 2.0 * Double.pi

        for i in startIdx..<endIdx {
            let t = Double(i - startIdx) / sr
            let s: Double
            switch kind {
            case .woodblock:
                let att = min(1.0, t / 0.0015)
                let env = exp(-48.0 * t)
                s = amp * att * env * (sin(twoPi * 940.0 * t) + 0.45 * sin(twoPi * 1485.0 * t))
            case .softDrum:
                let att = min(1.0, t / 0.003)
                let env = exp(-13.5 * t)
                let f = 68.0 + 78.0 * exp(-28.0 * t)
                s = amp * att * env * (sin(twoPi * f * t) + 0.22 * sin(twoPi * f * 1.92 * t))
            case .shimmer:
                let att = min(1.0, t / 0.005)
                let env = exp(-18.0 * t)
                s = amp * att * env * (sin(twoPi * 2960.0 * t) * 0.55 + sin(twoPi * 3520.0 * t) * 0.45)
            }
            intoL[i] += s * gL
            R[i] += s * gR
        }
    }

    // MARK: - 4 首原创五声调式新春曲谱

    nonisolated private static func buildScore(for index: Int) -> TrackScore {
        switch index {
        case 0:  return scoreJoyfulDrums()
        case 1:  return scorePlumGuzheng()
        case 2:  return scoreLanternNocturne()
        default: return scoreSpringFolk()
        }
    }

    /// Track 0: 瑞雪贺岁 · 喜庆锣鼓（D 大调五声：D E F# A B，明快欢腾）
    nonisolated private static func scoreJoyfulDrums() -> TrackScore {
        let d4 = 293.66, a4 = 440.00, b4 = 493.88
        let d5 = 587.33, e5 = 659.25, fs5 = 739.99, a5 = 880.00, b5 = 987.77
        let d6 = 1174.66, e6 = 1318.51
        let d3 = 146.83, a3 = 220.00, b3 = 246.94, fs3 = 185.00

        // 16 拍主乐句（重复两遍并在结尾加高八度华彩）
        let phraseA: [(Double, Double, Double)] = [
            (0.0, 0.5, a5), (0.5, 0.5, b5), (1.0, 0.5, d6), (1.5, 0.5, b5),
            (2.0, 1.0, a5), (3.0, 0.5, fs5), (3.5, 0.5, e5),
            (4.0, 0.5, d5), (4.5, 0.5, e5), (5.0, 1.0, fs5), (6.0, 1.0, a5), (7.0, 1.0, fs5),
            (8.0, 0.5, b5), (8.5, 0.5, a5), (9.0, 0.5, fs5), (9.5, 0.5, a5),
            (10.0, 1.0, d6), (11.0, 0.5, e6), (11.5, 0.5, d6),
            (12.0, 0.5, b5), (12.5, 0.5, a5), (13.0, 0.5, fs5), (13.5, 0.5, e5),
            (14.0, 2.0, d5),
        ]
        let phraseB: [(Double, Double, Double)] = [
            (0.0, 0.75, d6), (0.75, 0.25, b5), (1.0, 0.5, a5), (1.5, 0.5, fs5),
            (2.0, 0.5, e5), (2.5, 0.5, fs5), (3.0, 1.0, a5),
            (4.0, 0.75, b5), (4.75, 0.25, d6), (5.0, 0.5, e6), (5.5, 0.5, d6),
            (6.0, 1.0, b5), (7.0, 1.0, a5),
            (8.0, 0.5, fs5), (8.5, 0.5, a5), (9.0, 0.5, b5), (9.5, 0.5, d6),
            (10.0, 0.5, b5), (10.5, 0.5, a5), (11.0, 0.5, fs5), (11.5, 0.5, e5),
            (12.0, 0.5, d5), (12.5, 0.5, fs5), (13.0, 1.0, a5), (14.0, 2.0, d6),
        ]

        var notes: [NoteEvent] = []
        var percs: [PercEvent] = []

        func appendSection(_ melody: [(Double, Double, Double)], offset: Double, sparkle: Bool) {
            for (b, d, f) in melody {
                let beat = offset + b
                notes.append(NoteEvent(beat: beat, durationBeats: d, freq: f, amp: 0.22, pan: -0.18, voice: .guzheng))
                if sparkle || d >= 1.0 {
                    notes.append(NoteEvent(beat: beat + 0.015, durationBeats: d * 1.1, freq: f, amp: 0.12, pan: 0.26, voice: .bell))
                }
            }
            // 低音与中声部五声柱式伴奏
            let bassProg = [d3, a3, d3, fs3, b3, d3, a3, d3]
            let midProg  = [a4, d4, a4, b4, d5, a4, e5, a4]
            for bar in 0..<8 {
                let b = offset + Double(bar) * 2.0
                notes.append(NoteEvent(beat: b, durationBeats: 1.6, freq: bassProg[bar], amp: 0.16, pan: -0.05, voice: .bass))
                notes.append(NoteEvent(beat: b + 1.0, durationBeats: 0.9, freq: midProg[bar], amp: 0.09, pan: 0.28, voice: .guzheng))
                percs.append(PercEvent(beat: b, amp: bar % 2 == 0 ? 0.16 : 0.11, pan: 0.0, kind: .softDrum))
                percs.append(PercEvent(beat: b + 0.5, amp: 0.055, pan: 0.35, kind: .woodblock))
                percs.append(PercEvent(beat: b + 1.5, amp: 0.065, pan: -0.32, kind: .woodblock))
                if bar == 0 || bar == 4 {
                    percs.append(PercEvent(beat: b, amp: 0.05, pan: 0.22, kind: .shimmer))
                }
            }
        }

        appendSection(phraseA, offset: 0, sparkle: false)
        appendSection(phraseB, offset: 16, sparkle: true)
        appendSection(phraseA, offset: 32, sparkle: true)
        // 结尾喜庆扫弦收尾
        for (i, f) in [d5, e5, fs5, a5, d6].enumerated() {
            notes.append(NoteEvent(beat: 46.0 + Double(i) * 0.09, durationBeats: 2.2, freq: f, amp: 0.14, pan: Double(i - 2) * 0.22, voice: .bell))
        }
        return TrackScore(bpm: 124.0, totalBeats: 48.0, notes: notes, percs: percs)
    }

    /// Track 1: 红梅映雪 · 古筝清音（G 大调五声：G A B D E，典雅抒情）
    nonisolated private static func scorePlumGuzheng() -> TrackScore {
        let g3 = 196.00, d4 = 293.66, e4 = 329.63
        let g4 = 392.00, a4 = 440.00, b4 = 493.88
        let d5 = 587.33, e5 = 659.25, g5 = 783.99, a5 = 880.00, b5 = 987.77, d6 = 1174.66

        var notes: [NoteEvent] = []
        // 古筝优雅上行刮奏引子
        let intro = [g4, a4, b4, d5, e5, g5, a5, b5]
        for (i, f) in intro.enumerated() {
            notes.append(NoteEvent(beat: Double(i) * 0.18, durationBeats: 1.8, freq: f, amp: 0.14, pan: -0.45 + Double(i) * 0.12, voice: .guzheng))
        }

        let melody: [(Double, Double, Double)] = [
            (2.0, 1.5, d5), (3.5, 0.5, e5), (4.0, 1.0, g5), (5.0, 1.0, e5),
            (6.0, 1.5, d5), (7.5, 0.5, b4), (8.0, 2.0, a4),
            (10.0, 1.0, b4), (11.0, 0.5, d5), (11.5, 0.5, e5), (12.0, 1.5, g5), (13.5, 0.5, a5),
            (14.0, 1.0, b5), (15.0, 1.0, a5), (16.0, 2.0, g5),
            (18.0, 1.5, b5), (19.5, 0.5, d6), (20.0, 1.0, b5), (21.0, 1.0, a5),
            (22.0, 1.0, g5), (23.0, 0.5, e5), (23.5, 0.5, d5), (24.0, 2.0, e5),
            (26.0, 1.0, d5), (27.0, 0.5, e5), (27.5, 0.5, g5), (28.0, 1.5, e5), (29.5, 0.5, d5),
            (30.0, 1.0, b4), (31.0, 1.0, a4), (32.0, 3.0, g4),
        ]
        for (b, d, f) in melody {
            notes.append(NoteEvent(beat: b, durationBeats: d * 1.25, freq: f, amp: 0.24, pan: -0.12, voice: .guzheng))
            if d >= 1.5 {
                notes.append(NoteEvent(beat: b + 0.03, durationBeats: d * 1.3, freq: f * 2.0, amp: 0.06, pan: 0.30, voice: .bell))
            }
        }

        // 流动的五声分解和弦伴奏
        let arps: [[Double]] = [
            [g3, d4, g4, b4], [e4, b4, e5, g5], [d4, a4, d5, g5], [g3, d4, a4, b4],
            [e4, b4, d5, g5], [d4, a4, d5, e5], [g3, d4, g4, b4], [g3, d4, g4, d5],
        ]
        for (bar, chord) in arps.enumerated() {
            let base = 2.0 + Double(bar) * 4.0
            notes.append(NoteEvent(beat: base, durationBeats: 3.4, freq: chord[0], amp: 0.14, pan: -0.25, voice: .bass))
            for step in 0..<4 {
                let f = chord[step]
                notes.append(NoteEvent(beat: base + Double(step) * 0.95 + 0.15, durationBeats: 1.6,
                                       freq: f, amp: 0.095, pan: 0.22 + Double(step) * 0.06, voice: .guzheng))
            }
        }
        return TrackScore(bpm: 84.0, totalBeats: 36.0, notes: notes, percs: [])
    }

    /// Track 2: 灯火阑珊 · 宫灯夜曲（C 大调五声：C D E G A，空灵温暖钟琴）
    nonisolated private static func scoreLanternNocturne() -> TrackScore {
        let c3 = 130.81, g3 = 196.00, a3 = 220.00, d3 = 146.83
        let c4 = 261.63, e4 = 329.63, g4 = 392.00, a4 = 440.00
        let c5 = 523.25, d5 = 587.33, e5 = 659.25, g5 = 783.99, a5 = 880.00
        let c6 = 1046.50, d6 = 1174.66

        var notes: [NoteEvent] = []
        let melody: [(Double, Double, Double)] = [
            (0.0, 1.5, e5), (1.5, 0.5, g5), (2.0, 2.0, a5),
            (4.0, 1.0, g5), (5.0, 1.0, e5), (6.0, 2.0, d5),
            (8.0, 1.5, c5), (9.5, 0.5, d5), (10.0, 1.0, e5), (11.0, 1.0, g5),
            (12.0, 3.0, e5),
            (16.0, 1.5, g5), (17.5, 0.5, a5), (18.0, 1.5, c6), (19.5, 0.5, d6),
            (20.0, 1.0, c6), (21.0, 1.0, a5), (22.0, 2.0, g5),
            (24.0, 1.0, e5), (25.0, 0.5, g5), (25.5, 0.5, a5), (26.0, 1.0, g5), (27.0, 1.0, e5),
            (28.0, 1.0, d5), (29.0, 3.0, c5),
        ]
        for (b, d, f) in melody {
            notes.append(NoteEvent(beat: b, durationBeats: d * 1.4, freq: f, amp: 0.22, pan: 0.10, voice: .bell))
            notes.append(NoteEvent(beat: b + 0.04, durationBeats: d * 1.1, freq: f * 0.5, amp: 0.08, pan: -0.22, voice: .guzheng))
        }

        let roots = [c3, a3, g3, c3, d3, a3, g3, c3]
        let pads: [[Double]] = [
            [c4, g4, e5], [a4, e4, c5], [g4, d5, g5], [c4, e4, g4],
            [a4, d5, g5], [a4, e5, c6], [g4, d5, e5], [c4, g4, c5],
        ]
        for bar in 0..<8 {
            let base = Double(bar) * 4.0
            notes.append(NoteEvent(beat: base, durationBeats: 3.8, freq: roots[bar], amp: 0.15, pan: 0.0, voice: .bass))
            for (idx, f) in pads[bar].enumerated() {
                notes.append(NoteEvent(beat: base + 0.5 + Double(idx) * 1.0, durationBeats: 2.0,
                                       freq: f, amp: 0.075, pan: -0.32 + Double(idx) * 0.30, voice: .bell))
            }
        }
        return TrackScore(bpm: 76.0, totalBeats: 32.0, notes: notes, percs: [])
    }

    /// Track 3: 恭贺新禧 · 迎春小调（F 大调五声：F G A C D，欢快灵动）
    nonisolated private static func scoreSpringFolk() -> TrackScore {
        let f3 = 174.61, c3 = 130.81, d3 = 146.83, g3 = 196.00
        let f4 = 349.23, g4 = 392.00, a4 = 440.00
        let c5 = 523.25, d5 = 587.33, f5 = 698.46, g5 = 783.99, a5 = 880.00, c6 = 1046.50

        let phrase: [(Double, Double, Double)] = [
            (0.0, 0.5, c5), (0.5, 0.5, d5), (1.0, 0.5, f5), (1.5, 0.5, g5),
            (2.0, 1.0, a5), (3.0, 0.5, g5), (3.5, 0.5, f5),
            (4.0, 0.5, d5), (4.5, 0.5, f5), (5.0, 1.0, g5), (6.0, 1.0, f5), (7.0, 1.0, c5),
            (8.0, 0.5, a5), (8.5, 0.5, g5), (9.0, 0.5, f5), (9.5, 0.5, g5),
            (10.0, 1.0, c6), (11.0, 0.5, a5), (11.5, 0.5, g5),
            (12.0, 0.5, f5), (12.5, 0.5, d5), (13.0, 0.5, c5), (13.5, 0.5, d5),
            (14.0, 2.0, f5),
        ]
        let bridge: [(Double, Double, Double)] = [
            (0.0, 1.0, c6), (1.0, 0.5, a5), (1.5, 0.5, g5),
            (2.0, 0.5, f5), (2.5, 0.5, g5), (3.0, 1.0, a5),
            (4.0, 0.5, g5), (4.5, 0.5, f5), (5.0, 0.5, d5), (5.5, 0.5, c5),
            (6.0, 1.0, d5), (7.0, 1.0, c5),
            (8.0, 0.5, f5), (8.5, 0.5, g5), (9.0, 0.5, a5), (9.5, 0.5, c6),
            (10.0, 1.0, a5), (11.0, 1.0, g5),
            (12.0, 0.5, f5), (12.5, 0.5, g5), (13.0, 1.0, a5), (14.0, 2.0, f5),
        ]

        var notes: [NoteEvent] = []
        var percs: [PercEvent] = []

        func addPart(_ mel: [(Double, Double, Double)], offset: Double, bellLayer: Bool) {
            for (b, d, f) in mel {
                let beat = offset + b
                notes.append(NoteEvent(beat: beat, durationBeats: d, freq: f, amp: 0.21, pan: 0.16, voice: .bell))
                notes.append(NoteEvent(beat: beat, durationBeats: d * 1.1, freq: f * (bellLayer ? 1.0 : 0.5),
                                       amp: bellLayer ? 0.11 : 0.09, pan: -0.24, voice: .guzheng))
            }
            let bassLine = [f3, c3, d3, c3, f3, g3, c3, f3]
            let midChord = [c5, a4, f4, g4, c5, d5, g4, a4]
            for bar in 0..<8 {
                let b = offset + Double(bar) * 2.0
                notes.append(NoteEvent(beat: b, durationBeats: 1.5, freq: bassLine[bar], amp: 0.15, pan: -0.08, voice: .bass))
                notes.append(NoteEvent(beat: b + 1.0, durationBeats: 0.85, freq: midChord[bar], amp: 0.09, pan: 0.25, voice: .guzheng))
                percs.append(PercEvent(beat: b, amp: 0.12, pan: 0.0, kind: .softDrum))
                percs.append(PercEvent(beat: b + 1.0, amp: 0.06, pan: -0.28, kind: .woodblock))
            }
        }

        addPart(phrase, offset: 0, bellLayer: false)
        addPart(bridge, offset: 16, bellLayer: true)
        addPart(phrase, offset: 32, bellLayer: true)
        return TrackScore(bpm: 114.0, totalBeats: 48.0, notes: notes, percs: percs)
    }
}
