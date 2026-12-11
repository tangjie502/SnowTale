import Cocoa
import AVFoundation

@MainActor final class Jingle {
    static let shared = Jingle()
    private var engine: AVAudioEngine?
    private var players: [AVAudioPlayerNode] = []
    private var nextPlayerIndex = 0
    private var chimeStep = 0
    private let sfxSampleRate = 44_100.0
    private lazy var sfxFormat = AVAudioFormat(standardFormatWithSampleRate: sfxSampleRate, channels: 1)

    private init() {}

    private func playMonoBuffer(_ buffer: AVAudioPCMBuffer, interruptAll: Bool = false) {
        guard let format = sfxFormat else { return }
        let audioEngine: AVAudioEngine
        if let existing = engine, !players.isEmpty {
            audioEngine = existing
        } else {
            let newEngine = AVAudioEngine()
            var newPlayers: [AVAudioPlayerNode] = []
            for _ in 0..<4 {
                let p = AVAudioPlayerNode()
                newEngine.attach(p)
                newEngine.connect(p, to: newEngine.mainMixerNode, format: format)
                newPlayers.append(p)
            }
            engine = newEngine
            players = newPlayers
            audioEngine = newEngine
        }

        do {
            if !audioEngine.isRunning { try audioEngine.start() }
            if interruptAll {
                for p in players { p.stop() }
                let p = players[0]
                p.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
                p.play()
            } else {
                let p = players[nextPlayerIndex % players.count]
                nextPlayerIndex = (nextPlayerIndex + 1) % players.count
                p.stop()
                p.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
                p.play()
            }
        } catch {
            // Audio is optional; unavailable output stays silent.
        }
    }

    func play() {
        let sampleRate = sfxSampleRate
        let length = 2.1
        guard let format = sfxFormat else { return }
        let frameCount = AVAudioFrameCount(sampleRate * length)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        let notes: [(start: Double, duration: Double)] = [
            (0.00, 0.24), (0.30, 0.24), (0.60, 0.36),
            (1.08, 0.24), (1.38, 0.24), (1.68, 0.36),
        ]
        let frequency = 659.25
        for i in 0..<Int(frameCount) {
            let time = Double(i) / sampleRate
            var value = 0.0
            for note in notes {
                let age = time - note.start
                guard age >= 0, age < note.duration else { continue }
                let attack = min(1, age / 0.008)
                let decay = exp(-7 * age / note.duration)
                let phase = 2 * Double.pi * frequency * age
                let bell = sin(phase) + 0.38 * sin(phase * 2.03) + 0.18 * sin(phase * 3.91)
                value += 0.11 * attack * decay * bell
            }
            samples[i] = Float(value)
        }
        playMonoBuffer(buffer, interruptAll: true)
    }

    /// 圣诞老人登场专属欢快钟琴与雪橇铃铛和弦音效
    func playSantaArrival() {
        let sampleRate = sfxSampleRate
        let duration = 2.4
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = sfxFormat,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        // 欢快圣诞钟琴上行琶音 (C5-E5-G5-C6-E6) + 雪橇金铃轻响
        let chimeNotes: [(start: Double, dur: Double, freq: Double)] = [
            (0.00, 0.45, 523.25), (0.14, 0.45, 659.25), (0.28, 0.50, 783.99),
            (0.42, 0.65, 1046.50), (0.62, 0.85, 1318.51),
            (0.95, 0.35, 783.99), (1.12, 0.40, 1046.50), (1.30, 0.85, 1567.98),
        ]
        for i in 0..<Int(frameCount) {
            let time = Double(i) / sampleRate
            var v = 0.0
            for n in chimeNotes {
                let age = time - n.start
                guard age >= 0, age < n.dur else { continue }
                let att = min(1.0, age / 0.006)
                let dec = exp(-5.2 * age / n.dur)
                let p = 2 * Double.pi * n.freq * age
                let bell = sin(p) + 0.36 * sin(p * 2.01) + 0.16 * sin(p * 3.96)
                v += 0.10 * att * dec * bell
            }
            // 细碎清脆的雪橇银铃高频泛音
            let jingleEnv = exp(-1.2 * time) * (0.5 + 0.5 * sin(2 * Double.pi * 7.5 * time))
            let shimmer = sin(2 * Double.pi * 2637.0 * time) * 0.018 + sin(2 * Double.pi * 3136.0 * time) * 0.014
            samples[i] = Float(max(-0.85, min(0.85, v + shimmer * jingleEnv)))
        }
        playMonoBuffer(buffer, interruptAll: true)
    }

    /// 新春烟花音效：柔和升空呼啸 + 温润低频绽放 + 细碎金色星火噼啪声（桌面舒适音量）
    func playSpringFirework(big: Bool = false) {
        let sampleRate = sfxSampleRate
        let duration = big ? 1.55 : 1.05
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = sfxFormat,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        // 确定性伪随机生成细碎星火噼啪事件
        var seed: UInt64 = big ? 0x9E3779B97F4A7C15 : 0x517CC1B727220A95
        seed ^= UInt64(CACurrentMediaTime() * 1000.0) & 0xFFFF
        func nextUnit() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double((seed >> 33) & 0x7FFFFFFF) / Double(0x7FFFFFFF)
        }

        let burstTime = big ? 0.10 : 0.07
        let crackleCount = big ? 44 : 26
        var crackles: [(start: Double, freq: Double, amp: Double, decay: Double)] = []
        crackles.reserveCapacity(crackleCount)
        for _ in 0..<crackleCount {
            let delay = burstTime + 0.03 + pow(nextUnit(), 1.35) * (big ? 1.15 : 0.72)
            let freq = 1400.0 + nextUnit() * 3400.0
            let amp = (big ? 0.055 : 0.042) * (0.45 + 0.55 * nextUnit())
            let decay = 42.0 + nextUnit() * 75.0
            crackles.append((delay, freq, amp, decay))
        }

        let twoPi = 2.0 * Double.pi
        var lpNoise = 0.0
        let gainScale = big ? 0.78 : 0.62

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            var v = 0.0

            // 1. 轻柔升空微啸
            if t < burstTime + 0.04 {
                let u = t / max(0.01, burstTime + 0.04)
                let whooshEnv = sin(Double.pi * u) * 0.045
                let white = nextUnit() * 2.0 - 1.0
                lpNoise = lpNoise * 0.82 + white * 0.18
                v += lpNoise * whooshEnv * (0.6 + 0.8 * u)
            }

            // 2. 绽放刹那的温润低频轰鸣 + 空气扩散
            let bAge = t - burstTime
            if bAge >= 0 {
                let att = min(1.0, bAge / 0.005)
                let thumpFreq = (big ? 52.0 : 64.0) + 108.0 * exp(-26.0 * bAge)
                let thumpEnv = exp(-(big ? 7.2 : 10.5) * bAge)
                v += (big ? 0.24 : 0.18) * att * thumpEnv * sin(twoPi * thumpFreq * bAge)

                let white = nextUnit() * 2.0 - 1.0
                lpNoise = lpNoise * 0.76 + white * 0.24
                let bloomEnv = exp(-(big ? 4.2 : 6.2) * bAge) * min(1.0, bAge / 0.012)
                v += lpNoise * bloomEnv * (big ? 0.16 : 0.12)
            }

            // 3. 金色余晖细碎星火噼啪与微亮风铃光点
            for c in crackles {
                let age = t - c.start
                if age >= 0, age < 0.085 {
                    let env = min(1.0, age / 0.0012) * exp(-c.decay * age)
                    v += c.amp * env * (sin(twoPi * c.freq * age) + 0.45 * sin(twoPi * c.freq * 1.47 * age))
                }
            }

            let fadeOut = t > (duration - 0.14) ? max(0.0, (duration - t) / 0.14) : 1.0
            samples[i] = Float(tanh(v * gainScale * fadeOut) * 0.65)
        }
        playMonoBuffer(buffer, interruptAll: false)
    }

    /// 财神金龙驾临专属音效：喜庆五声古筝钟琴上行华彩 + 暖金铜锣与迎春鼓点
    func playSpringArrival() {
        let sampleRate = sfxSampleRate
        let duration = 2.6
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = sfxFormat,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        // D 大调五声上行琶音 + 喜庆高音落弦
        let notes: [(start: Double, dur: Double, freq: Double, amp: Double)] = [
            (0.04, 0.55, 587.33, 0.11), // D5
            (0.14, 0.55, 659.25, 0.11), // E5
            (0.24, 0.60, 739.99, 0.12), // F#5
            (0.35, 0.65, 880.00, 0.13), // A5
            (0.46, 0.72, 987.77, 0.13), // B5
            (0.58, 0.90, 1174.66, 0.15), // D6
            (0.84, 0.55, 987.77, 0.10), // B5
            (0.98, 0.65, 1174.66, 0.12), // D6
            (1.14, 1.15, 1479.98, 0.14), // F#6
            (1.18, 1.20, 1760.00, 0.10), // A6
        ]
        let drumBeats: [(start: Double, amp: Double)] = [
            (0.00, 0.17), (0.18, 0.12), (0.36, 0.15), (0.58, 0.18),
        ]
        let twoPi = 2.0 * Double.pi

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            var v = 0.0

            // 1. 暖金迎春锣声（柔和渐显与绵长泛音）
            let gongAge = t - 0.02
            if gongAge >= 0 {
                let gAtt = min(1.0, gongAge / 0.035)
                let gDec = exp(-1.55 * gongAge)
                let shimmer = 1.0 + 0.08 * sin(twoPi * 6.5 * gongAge)
                let gWave = sin(twoPi * 146.83 * gongAge) * 0.55
                    + sin(twoPi * 295.4 * gongAge) * 0.30
                    + sin(twoPi * 406.0 * gongAge) * 0.18 * exp(-1.2 * gongAge)
                    + sin(twoPi * 598.0 * gongAge) * 0.10 * exp(-2.2 * gongAge)
                v += 0.14 * gAtt * gDec * shimmer * gWave
            }

            // 2. 喜庆迎春鼓点
            for d in drumBeats {
                let age = t - d.start
                if age >= 0, age < 0.24 {
                    let att = min(1.0, age / 0.003)
                    let dec = exp(-15.0 * age)
                    let f = 72.0 + 82.0 * exp(-26.0 * age)
                    v += d.amp * att * dec * sin(twoPi * f * age)
                }
            }

            // 3. 五声古筝钟琴华彩
            for n in notes {
                let age = t - n.start
                guard age >= 0, age < n.dur else { continue }
                let att = min(1.0, age / 0.005)
                let dec = exp(-4.6 * age / n.dur)
                let p = twoPi * n.freq * age
                let voice = sin(p) + 0.40 * sin(p * 2.002) * exp(-2.5 * age) + 0.16 * sin(p * 3.005) * exp(-5.0 * age)
                v += n.amp * att * dec * voice
            }

            let fadeOut = t > (duration - 0.18) ? max(0.0, (duration - t) / 0.18) : 1.0
            samples[i] = Float(tanh(v * fadeOut) * 0.78)
        }
        playMonoBuffer(buffer, interruptAll: false)
    }

    /// 互动点击轻盈五声古筝清音（顺序轮播宫商角徵羽，连点如拨筝成曲）
    func playSpringChime() {
        let sampleRate = sfxSampleRate
        let duration = 0.68
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = sfxFormat,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        let scale = [587.33, 659.25, 739.99, 880.00, 987.77, 1174.66]
        let freq = scale[chimeStep % scale.count]
        chimeStep = (chimeStep + 1) % scale.count
        let twoPi = 2.0 * Double.pi

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let att = min(1.0, t / 0.004)
            let d1 = exp(-5.5 * t)
            let d2 = exp(-10.5 * t)
            let p = twoPi * freq * t
            let tone = sin(p) * d1
                + 0.38 * sin(p * 2.002) * d2
                + 0.14 * sin(p * 3.005) * exp(-16.0 * t)
            // 轻柔八度余韵泛音
            let octAge = t - 0.045
            let oct = octAge >= 0 ? (0.24 * min(1.0, octAge / 0.005) * exp(-7.5 * octAge) * sin(twoPi * freq * 2.0 * octAge)) : 0.0
            let fadeOut = t > (duration - 0.08) ? max(0.0, (duration - t) / 0.08) : 1.0
            samples[i] = Float(tanh((tone + oct) * 0.22 * att * fadeOut) * 0.72)
        }
        playMonoBuffer(buffer, interruptAll: false)
    }
}

// MARK: - 节日音乐播放器（圣诞 CC-BY 4.0 原声 + 春节五声程序化八音盒 + 本地音乐导入）

@MainActor final class HolidayPlayer: NSObject, AVAudioPlayerDelegate {
    static let shared = HolidayPlayer()

    struct Track {
        let title: String
        let subtitle: String
        let url: URL?
        let isBuiltIn: Bool
        let synthTrackIndex: Int?

        init(title: String, subtitle: String, url: URL?, isBuiltIn: Bool, synthTrackIndex: Int? = nil) {
            self.title = title
            self.subtitle = subtitle
            self.url = url
            self.isBuiltIn = isBuiltIn
            self.synthTrackIndex = synthTrackIndex
        }
    }

    private(set) var tracks: [Track] = []
    private(set) var currentIndex = 0
    private(set) var isPlaying = false
    var isShuffle = false
    var volume: Float = 0.68 {
        didSet {
            filePlayer?.volume = volume
            springSynth.volume = volume
        }
    }
    var onStateChange: (() -> Void)?

    private var filePlayer: AVAudioPlayer?
    private let springSynth = SpringMusicSynth()
    private var activeTheme: AppTheme = Cfg.theme
    private let savedURLsKey = "wic_local_music_paths"

    private static let builtInDefs: [(file: String, title: String)] = [
        ("We Wish You.mp3", "We Wish You a Merry Christmas"),
        ("Jingle Bells.mp3", "Jingle Bells · 铃儿响叮当"),
        ("Deck the Halls B.mp3", "Deck the Halls · 装饰大厅"),
        ("Silent Night.mp3", "Silent Night · 平安夜"),
        ("Dance Of The Sugar Plum Fairies.mp3", "糖梅仙子舞曲"),
    ]

    static let creditsText = """
    内置圣诞音乐均为知识共享署名许可（Creative Commons: By Attribution 4.0 License）的免费商用原声曲目：

    • We Wish you a Merry Christmas
    • Jingle Bells
    • Deck the Halls B
    • Silent Night
    • Dance of the Sugar Plum Fairies

    作者：Kevin MacLeod (incompetech.com)
    许可协议：https://creativecommons.org/licenses/by/4.0/

    您也可以点击「+ 本地」导入自己电脑上的 MP3 / M4A / WAV 音频。
    """

    static let springCreditsText = """
    春节主题内置 4 首原创中国五声调式（宫商角徵羽）八音盒乐曲，由本地 Apple AVAudioEngine 实时程序化合成，无第三方依赖与版权负担：

    • 瑞雪贺岁 · 喜庆锣鼓（D 大调五声）
    • 红梅映雪 · 古筝清音（G 大调五声）
    • 灯火阑珊 · 宫灯夜曲（C 大调五声）
    • 恭贺新禧 · 迎春小调（F 大调五声）

    您也可以点击「+ 本地」导入自己电脑上的 MP3 / M4A / WAV 音频，切换主题时本地曲目会自动保留。
    """

    static var activeCreditsText: String {
        Cfg.isSpring ? springCreditsText : creditsText
    }

    private override init() {
        super.init()
        springSynth.volume = volume
        springSynth.onTrackFinished = { [weak self] in
            guard let self = self, self.isPlaying else { return }
            self.nextTrack()
        }
        let savedLocal = Self.loadSavedLocalTracks(key: savedURLsKey)
        tracks = Self.makeBuiltInTracks(for: activeTheme) + savedLocal
    }

    private static func makeBuiltInTracks(for theme: AppTheme) -> [Track] {
        switch theme {
        case .christmas:
            var list: [Track] = []
            for def in Self.builtInDefs {
                if let u = Self.resolveBuiltInURL(fileName: def.file) {
                    list.append(Track(title: def.title, subtitle: "Kevin MacLeod · CC-BY 4.0", url: u, isBuiltIn: true, synthTrackIndex: nil))
                }
            }
            if list.isEmpty {
                list.append(Track(title: "未找到内置音频资源", subtitle: "请运行 make-app.sh 或点击「+ 本地」", url: nil, isBuiltIn: true, synthTrackIndex: nil))
            }
            return list
        case .spring:
            return SpringMusicSynth.trackDefs.enumerated().map { idx, def in
                Track(title: def.title, subtitle: def.subtitle, url: nil, isBuiltIn: true, synthTrackIndex: idx)
            }
        }
    }

    private static func loadSavedLocalTracks(key: String) -> [Track] {
        guard let paths = UserDefaults.standard.stringArray(forKey: key) else { return [] }
        var result: [Track] = []
        for p in paths where FileManager.default.fileExists(atPath: p) {
            let u = URL(fileURLWithPath: p)
            result.append(Track(title: u.deletingPathExtension().lastPathComponent,
                                subtitle: "本地音乐", url: u, isBuiltIn: false, synthTrackIndex: nil))
        }
        return result
    }

    private static func resolveBuiltInURL(fileName: String) -> URL? {
        let fm = FileManager.default
        if let res = Bundle.main.resourceURL {
            let bundled = res.appendingPathComponent("Music").appendingPathComponent(fileName)
            if fm.fileExists(atPath: bundled.path) { return bundled }
        }
        if let exeDir = Bundle.main.executableURL?.deletingLastPathComponent() {
            let local1 = exeDir.appendingPathComponent("assets/music").appendingPathComponent(fileName)
            if fm.fileExists(atPath: local1.path) { return local1 }
        }
        let cwdLocal = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("assets/music").appendingPathComponent(fileName)
        if fm.fileExists(atPath: cwdLocal.path) { return cwdLocal }
        return nil
    }

    /// 切换主题：重建内置曲目并完整保留用户导入的本地曲目；若正在播放则无缝切至新主题第 1 首
    func switchTheme(_ theme: AppTheme) {
        let wasPlaying = isPlaying
        let localTracks = tracks.filter { !$0.isBuiltIn }
        activeTheme = theme

        filePlayer?.stop()
        filePlayer = nil
        springSynth.stop()
        isPlaying = false

        tracks = Self.makeBuiltInTracks(for: theme) + localTracks
        currentIndex = 0

        if wasPlaying && !tracks.isEmpty {
            playCurrent()
        } else {
            onStateChange?()
        }
    }

    var currentTrack: Track { tracks[max(0, min(currentIndex, tracks.count - 1))] }

    func togglePlay() {
        if isPlaying { pause() } else { playCurrent() }
    }

    func playTrack(at index: Int) {
        guard tracks.indices.contains(index) else { return }
        if index != currentIndex {
            springSynth.stop()
        }
        currentIndex = index
        playCurrent()
    }

    func pause() {
        isPlaying = false
        filePlayer?.pause()
        springSynth.pause()
        onStateChange?()
    }

    func nextTrack() {
        guard !tracks.isEmpty else { return }
        if isShuffle && tracks.count > 1 {
            var next = Int.random(in: 0..<tracks.count)
            if next == currentIndex { next = (currentIndex + 1) % tracks.count }
            currentIndex = next
        } else {
            currentIndex = (currentIndex + 1) % tracks.count
        }
        if isPlaying {
            playCurrent()
        } else {
            springSynth.stop()
            onStateChange?()
        }
    }

    func prevTrack() {
        guard !tracks.isEmpty else { return }
        currentIndex = (currentIndex - 1 + tracks.count) % tracks.count
        if isPlaying {
            playCurrent()
        } else {
            springSynth.stop()
            onStateChange?()
        }
    }

    func addLocalFiles(_ urls: [URL]) {
        var existing = Set(tracks.compactMap { $0.url?.path })
        var addedFirst: Int?
        for u in urls where !existing.contains(u.path) {
            existing.insert(u.path)
            if addedFirst == nil { addedFirst = tracks.count }
            tracks.append(Track(title: u.deletingPathExtension().lastPathComponent,
                                subtitle: "本地音乐", url: u, isBuiltIn: false, synthTrackIndex: nil))
        }
        UserDefaults.standard.set(tracks.filter { !$0.isBuiltIn }.compactMap { $0.url?.path }, forKey: savedURLsKey)
        if let first = addedFirst {
            springSynth.stop()
            currentIndex = first
            playCurrent()
        } else {
            onStateChange?()
        }
    }

    func playCurrent() {
        guard !tracks.isEmpty else {
            isPlaying = false
            onStateChange?()
            return
        }
        let track = currentTrack

        // 1. 程序化五声八音盒曲目
        if let synthIdx = track.synthTrackIndex {
            filePlayer?.stop()
            springSynth.volume = volume
            springSynth.play(trackIndex: synthIdx)
            isPlaying = springSynth.isPlaying
            onStateChange?()
            return
        }

        // 2. 本地或内置音频文件曲目
        springSynth.stop()
        guard let url = track.url else {
            isPlaying = false
            onStateChange?()
            return
        }
        if let p = filePlayer, p.url == url, !p.isPlaying {
            p.volume = volume
            p.play()
            isPlaying = true
            onStateChange?()
            return
        }
        filePlayer?.stop()
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.delegate = self
            p.volume = volume
            p.prepareToPlay()
            filePlayer = p
            p.play()
            isPlaying = true
        } catch {
            isPlaying = false
        }
        onStateChange?()
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor [weak self] in
            guard let self = self, self.isPlaying else { return }
            self.nextTrack()
        }
    }
}
