import SwiftUI
import ActivityKit

@main
struct CardScopeApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var activity: Activity<CardAttributes>?
    @State private var status = "Ready"
    @State private var alternate = false

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "viewfinder").font(.system(size: 54))
            Text("CardScope").font(.largeTitle.bold())
            Text("Dynamic Island prototype")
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
