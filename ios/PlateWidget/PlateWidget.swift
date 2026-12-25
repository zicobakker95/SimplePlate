import SwiftUI
import WidgetKit

// What is left of today's calories, the macros, and a button that opens the log
// screen. The app writes the numbers; nothing is fetched or worked out here.

struct DayEntry: TimelineEntry {
  let date: Date
  let saved: WidgetDay.Saved
}

struct DayProvider: TimelineProvider {
  /// For the widget gallery.
  static let sample = WidgetDay(
    day: "", net: 1240, goal: 2000,
    protein: .init(eaten: 96, goal: 150),
    carbs: .init(eaten: 118, goal: 200),
    fat: .init(eaten: 41, goal: 65))

  func placeholder(in context: Context) -> DayEntry {
    DayEntry(date: Date(), saved: .day(Self.sample))
  }

  func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
    let now = Date()
    let saved = WidgetDay.load()
    if case .day(let day) = saved {
      completion(DayEntry(date: now, saved: .day(day.on(now))))
    } else {
      completion(DayEntry(date: now, saved: context.isPreview ? .day(Self.sample) : saved))
    }
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
    let now = Date()
    let saved = WidgetDay.load()
    guard case .day(let day) = saved else {
      // The app reloads the widget when it writes a day. Nobody tells it that
      // the phone has been unlocked, so it looks again. Not more often: after a
      // nightly iOS update a phone stays locked for hours, and the refreshes of
      // a whole day would be gone by breakfast.
      let again = now.addingTimeInterval(15 * 60)
      completion(Timeline(entries: [DayEntry(date: now, saved: saved)], policy: .after(again)))
      return
    }
    // At midnight an empty plate, even if the app stays closed.
    let calendar = Calendar.current
    let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
    let entries = [now, midnight].map { DayEntry(date: $0, saved: .day(day.on($0))) }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

struct PlateWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: DayEntry

  var body: some View { DayView(family: family, saved: entry.saved) }
}

@main
struct PlateWidget: Widget {
  private var families: [WidgetFamily] {
    guard #available(iOS 16.0, *) else { return [.systemSmall, .systemMedium] }
    return [.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline]
  }

  var body: some WidgetConfiguration {
    // The kind is the one WidgetBridge reloads.
    StaticConfiguration(kind: "CalorieWidget", provider: DayProvider()) { PlateWidgetView(entry: $0) }
      .configurationDisplayName("today")
      .description("description")
      .supportedFamilies(families)
  }
}
