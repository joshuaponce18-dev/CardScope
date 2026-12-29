import Foundation
import Speech
import AVFoundation

@MainActor
final class AudioRecognizer: ObservableObject {
    @Published var transcript = ""
    @Published var product = "Waiting for a card"
    @Published var status = "Ready"
    private let engine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var tapped = false

    func start() {
        stop()
        SFSpeechRecognizer.requestAuthorization { [weak self] authorization in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard authorization == .authorized else {
                    self.status = "Speech permission denied"; return
                }
                AVAudioSession.sharedInstance().requestRecordPermission { allowed in
                    DispatchQueue.main.async {
                        if allowed { self.begin() }
                        else { self.status = "Microphone permission denied" }
                    }
                }
            }
        }
    }

    private func begin() {
        guard let recognizer = recognizer, recognizer.isAvailable else {
            status = "Speech recognition unavailable"; return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement)
            try session.setActive(true)
            let req = SFSpeechAudioBufferRecognitionRequest()
            req.shouldReportPartialResults = true
            if recognizer.supportsOnDeviceRecognition {
                req.requiresOnDeviceRecognition = true
            } else {
                status = "On-device recognition unavailable"
                stop()
                return
            }
            request = req
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                status = "No microphone input"; stop(); return
            }
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                req.append(buffer)
            }
            tapped = true
            engine.prepare()
            try engine.start()
            status = "Listening to microphone"
            task = recognizer.recognitionTask(with: req) { [weak self] result, error in
                DispatchQueue.main.async {
                    guard let self = self, self.request === req else { return }
                    if let result = result {
                        self.transcript = result.bestTranscription.formattedString
                        self.identify(self.transcript)
                    }
                    if error != nil || result?.isFinal == true {
                        self.stop()
                        self.status = "Session ended. Tap Start to listen again."
                    }
                }
            }
        } catch {
            stop()
            status = error.localizedDescription
        }
    }

    private func identify(_ text: String) {
        let pattern = #"(?i)\b(charizard|pikachu|mewtwo|mew|blastoise|venusaur|umbreon|rayquaza|gengar)(?:\s+(ex|gx|vmax|vstar|v))?\b|\b(elite trainer box|booster box|booster bundle)\b"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).last,
              let range = Range(match.range, in: text) else { return }
        product = String(text[range])
    }

    func stop() {
        engine.stop()
        if tapped { engine.inputNode.removeTap(onBus: 0); tapped = false }
        request?.endAudio()
        request = nil
        task?.cancel()
        task = nil
        try? AVAudioSession.sharedInstance().setActive(false)
        status = "Stopped"
    }
}
