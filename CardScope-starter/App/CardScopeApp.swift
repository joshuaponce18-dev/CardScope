import SwiftUI
import ActivityKit

@main
struct CardScopeApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @StateObject private var audio = AudioRecognizer()
    @State private var activity: Activity<CardAttributes>?
    @State private var status = "Ready"
    @State private var alternate = false

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "viewfinder").font(.system(size: 54))
            Text("CardScope").font(.largeTitle.bold())
            Text("Audio recognition prototype")
            Text(audio.status).font(.caption)
            Text(audio.product).font(.headline)
            Text(audio.transcript).font(.caption).lineLimit(3)
            Button("Start Audio Test") { audio.start() }.buttonStyle(.borderedProminent)
            Button("Stop Audio Test") { audio.stop() }
            Button("Show Recognized Name in Island") {
                Task {
                    let content = ActivityContent(state: CardAttributes.ContentState(price: "—", card: audio.product), staleDate: nil)
                    if let activity = activity { await activity.update(content) }
                    else {
                        do { activity = try Activity.request(attributes: CardAttributes(label: "AUDIO"), content: content, pushType: nil) }
                        catch { status = error.localizedDescription }
                    }
                }
            }.disabled(audio.product == "Waiting for a card")
            Text("Demo prices only — no live sales or screen capture.")
                .font(.footnote).foregroundStyle(.secondary)
            Button("Start Scanner Demo") {
                guard ActivityAuthorizationInfo().areActivitiesEnabled else {
                    status = "Live Activities are disabled."
                    return
                }
                guard activity == nil else { return }
                do {
                    activity = try Activity.request(
                        attributes: CardAttributes(label: "DEMO"),
                        content: ActivityContent(state: .init(price: "$25", card: "Sample card"), staleDate: nil),
                        pushType: nil)
                    status = "Demo active. Open Whatnot to test visibility."
                } catch { status = error.localizedDescription }
            }.buttonStyle(.borderedProminent)
            Button("Change Sample Price") {
                Task {
                    alternate.toggle()
                    await activity?.update(ActivityContent(state: .init(price: alternate ? "$42" : "$25", card: "Sample card"), staleDate: nil))
                }
            }.disabled(activity == nil)
            Button("Stop Demo") {
                Task {
                    await activity?.end(nil, dismissalPolicy: .immediate)
                    activity = nil
                    status = "Stopped"
                }
            }.disabled(activity == nil)
            Text(status).multilineTextAlignment(.center)
        }.padding()
    }
}
