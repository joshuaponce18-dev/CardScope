import ActivityKit
import SwiftUI
import WidgetKit

@main
struct CardScopeWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CardAttributes.self) { context in
            VStack(alignment: .leading) {
                Text("CardScope • " + context.attributes.label).font(.caption)
                Text(context.state.card)
                Text(context.state.price).font(.title.bold())
            }.padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Text(context.attributes.label) }
                DynamicIslandExpandedRegion(.trailing) { Text(context.state.price).bold() }
                DynamicIslandExpandedRegion(.bottom) { Text(context.state.card) }
            } compactLeading: {
                Image(systemName: "viewfinder")
            } compactTrailing: {
                Text(context.state.price)
            } minimal: {
                Image(systemName: "dollarsign.circle")
            }
        }
    }
}
