import SwiftUI
import WidgetKit

/// The widget in every size it comes in.
struct DayView: View {
  let family: WidgetFamily
  let saved: WidgetDay.Saved

  private var day: WidgetDay? {
    if case .day(let day) = saved { return day }
    return nil
  }

  /// Only the icon while the phone is locked: asking to open the app would be
  /// wrong for somebody who uses it every day.
  private var asksToOpen: Bool {
    if case .nothing = saved { return true }
    return false
  }

  /// Straight to the log screen (HomeShell). Without it a tap opens the app.
  static let log = URL(string: "platesimple://log")!

  var body: some View {
    if #available(iOS 16.0, *), family.isAccessory {
      LockScreenView(family: family, day: day, asksToOpen: asksToOpen)
        // The space there doesn't grow with the text.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .widgetURL(day == nil ? nil : Self.log)
        .card(nil)
    } else {
      HomeScreenView(small: family == .systemSmall, day: day, asksToOpen: asksToOpen)
    }
  }
}

@available(iOS 16.0, *)
private extension WidgetFamily {
  var isAccessory: Bool {
    self == .accessoryCircular || self == .accessoryRectangular || self == .accessoryInline
  }
}

// MARK: - Home screen

private struct HomeScreenView: View {
  @Environment(\.colorScheme) private var scheme
  let small: Bool
  let day: WidgetDay?
  let asksToOpen: Bool

  var body: some View {
    if #available(iOS 16.0, *) {
      RenderingMode { layout(Look(dark: scheme == .dark, tinted: $0)) }
    } else {
      layout(Look(dark: scheme == .dark, tinted: false))
    }
  }

  @ViewBuilder private func layout(_ look: Look) -> some View {
    Group {
      if let day {
        if small { SmallView(day: day, look: look) } else { MediumView(day: day, look: look) }
      } else {
        StartView(look: look, asksToOpen: asksToOpen)
      }
    }
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .card(look.card)
  }
}

private struct SmallView: View {
  let day: WidgetDay
  let look: Look

  var body: some View {
    VStack(spacing: 8) {
      HStack(alignment: .top, spacing: 0) {
        CalorieRing(day: day, look: look, small: true)
        Spacer(minLength: 4)
        Image(systemName: "plus")
          .font(.system(size: 15, weight: .bold))
          .foregroundColor(look.onButton)
          .frame(width: 30, height: 30)
          .background(Circle().fill(look.button))
          .accessibilityLabel(Text("logFood"))
      }
      HStack(alignment: .bottom, spacing: 8) {
        MacroBar(name: "protein", macro: day.protein, colors: look.protein, look: look, narrow: true)
        MacroBar(name: "carbs", macro: day.carbs, colors: look.carbs, look: look, narrow: true)
        MacroBar(name: "fat", macro: day.fat, colors: look.fat, look: look, narrow: true)
      }
    }
    .widgetURL(DayView.log)
  }
}

private struct MediumView: View {
  let day: WidgetDay
  let look: Look

  var body: some View {
    HStack(spacing: 18) {
      CalorieRing(day: day, look: look, small: false)
      VStack(spacing: 0) {
        MacroBar(name: "protein", macro: day.protein, colors: look.protein, look: look, narrow: false)
        Spacer(minLength: 3)
        MacroBar(name: "carbs", macro: day.carbs, colors: look.carbs, look: look, narrow: false)
        Spacer(minLength: 3)
        MacroBar(name: "fat", macro: day.fat, colors: look.fat, look: look, narrow: false)
        Spacer(minLength: 7)
        LogButton(look: look)
      }
    }
  }
}

/// Without a day to show.
private struct StartView: View {
  let look: Look
  let asksToOpen: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Image(systemName: "fork.knife")
        .font(.system(size: 15, weight: .bold))
        .foregroundColor(look.onButton)
        .frame(width: 36, height: 36)
        .background(Circle().fill(look.button))
        .accessibilityHidden(true)
      Spacer(minLength: 0)
      if asksToOpen {
        Text("start")
          .font(.system(.subheadline, design: .rounded).weight(.bold))
          .foregroundColor(look.text)
          .minimumScaleFactor(0.7)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
  }
}

private struct LogButton: View {
  let look: Look

  var body: some View {
    Link(destination: DayView.log) {
      HStack(spacing: 5) {
        Image(systemName: "plus").font(.system(size: 12, weight: .bold))
        Text("logFood").font(.system(.caption, design: .rounded).weight(.bold))
      }
      .lineLimit(1)
      .minimumScaleFactor(0.6)
      .foregroundColor(look.onButton)
      .padding(.horizontal, 8)
      .frame(maxWidth: .infinity, minHeight: 28, maxHeight: 28)
      .background(Capsule().fill(look.button))
    }
  }
}

private struct CalorieRing: View {
  let day: WidgetDay
  let look: Look
  let small: Bool

  var body: some View {
    let width: CGFloat = small ? 8 : 10
    let balance = Balance(day)
    // "kcal restantes" doesn't fit in the small ring; the other word says more.
    let after = small && balance.after != "kcal"
      ? balance.after.replacingOccurrences(of: "kcal ", with: "") : balance.after
    let color = balance.over ? look.over : look.fill
    ZStack {
      Circle().stroke(look.track, lineWidth: width)
      Circle()
        .trim(from: 0, to: balance.fraction)
        .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round))
        .rotationEffect(.degrees(-90))
      VStack(spacing: 0) {
        if !balance.before.isEmpty { unit(balance.before, balance) }
        Text(verbatim: balance.number)
          .font(.system(.title2, design: .rounded).weight(.heavy))
          .foregroundColor(look.text)
          .lineLimit(1)
          .minimumScaleFactor(0.6)
        if !after.isEmpty { unit(after, balance) }
      }
      .padding(.horizontal, width / 2 + 5)
    }
    .padding(width / 2)
    .aspectRatio(1, contentMode: .fit)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(verbatim: balance.text))
  }

  private func unit(_ text: String, _ balance: Balance) -> some View {
    Text(verbatim: text)
      .font(.system(size: 10, weight: .bold, design: .rounded))
      .foregroundColor(balance.over ? look.overInk : look.muted)
      .lineLimit(1)
      .minimumScaleFactor(0.7)
  }
}

private struct MacroBar: View {
  let name: String
  let macro: WidgetDay.Macro
  let colors: Look.Macro
  let look: Look
  /// Three next to each other: the goal does not fit then.
  let narrow: Bool

  private var label: Text { Text(LocalizedStringKey(name)) }

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      if narrow {
        label.font(.system(size: 9, weight: .bold, design: .rounded)).foregroundColor(colors.ink)
        Text(verbatim: "\(macro.eaten)g")
          .font(.system(size: 11, weight: .heavy, design: .rounded)).foregroundColor(look.text)
      } else {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
          label.font(.system(.caption2, design: .rounded).weight(.bold)).foregroundColor(colors.ink)
          Spacer(minLength: 0)
          Text(verbatim: "\(macro.eaten) / \(macro.goal)g")
            .font(.system(.caption2, design: .rounded).weight(.semibold)).foregroundColor(look.text)
            .layoutPriority(1)
        }
      }
      Bar(fraction: macro.fraction, fill: colors.fill, track: look.track)
    }
    .lineLimit(1)
    .minimumScaleFactor(0.7)
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(label)
    .accessibilityValue(Text(verbatim: "\(macro.eaten) / \(macro.goal)g"))
  }
}

private struct Bar: View {
  let fraction: Double
  let fill: Color
  let track: Color

  var body: some View {
    GeometryReader { box in
      Capsule().fill(track)
      Capsule().fill(fill).frame(width: box.size.width * fraction)
    }
    .frame(height: 4)
  }
}

// MARK: - Lock screen

@available(iOS 16.0, *)
private struct LockScreenView: View {
  let family: WidgetFamily
  let day: WidgetDay?
  let asksToOpen: Bool

  var body: some View {
    if let day {
      let balance = Balance(day)
      switch family {
      case .accessoryInline:
        Label { Text(verbatim: balance.text) } icon: { Image(systemName: "fork.knife") }
      case .accessoryRectangular:
        VStack(alignment: .leading, spacing: 3) {
          Text(verbatim: balance.text)
            .font(.system(.headline, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .widgetAccentable()
          Bar(fraction: balance.fraction, fill: .primary, track: .primary.opacity(0.25))
          HStack(alignment: .bottom, spacing: 8) {
            macro("protein", day.protein)
            macro("carbs", day.carbs)
            macro("fat", day.fat)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      default:
        Gauge(value: balance.fraction) {
          Text(verbatim: "kcal")
        } currentValueLabel: {
          VStack(spacing: -2) {
            Text(verbatim: balance.over ? "+\(balance.number)" : balance.number)
              .font(.system(.body, design: .rounded).weight(.bold))
              .minimumScaleFactor(0.5)
            Text(verbatim: "kcal").font(.system(size: 9, weight: .semibold, design: .rounded))
          }
          .lineLimit(1)
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: balance.text))
      }
    } else if family == .accessoryCircular {
      ZStack {
        AccessoryWidgetBackground()
        Image(systemName: "fork.knife")
          .font(.title3.weight(.semibold))
          .accessibilityLabel(asksToOpen ? Text("start") : Text(verbatim: "PlateSimple"))
      }
    } else if !asksToOpen {
      Label { Text(verbatim: "PlateSimple") } icon: { Image(systemName: "fork.knife") }
        .font(.system(.headline, design: .rounded))
    } else {
      Text("start").font(.system(.headline, design: .rounded)).minimumScaleFactor(0.7)
    }
  }

  private func macro(_ name: String, _ macro: WidgetDay.Macro) -> some View {
    VStack(alignment: .leading, spacing: -1) {
      Text(LocalizedStringKey(name)).font(.system(size: 9, weight: .semibold, design: .rounded)).opacity(0.8)
      Text(verbatim: "\(macro.eaten)g").font(.system(size: 12, weight: .bold, design: .rounded))
    }
    .lineLimit(1)
    .minimumScaleFactor(0.7)
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .combine)
  }
}

// MARK: - Numbers and colours

/// Left or over, in the words of Today.
private struct Balance {
  let over: Bool
  let number: String
  let fraction: Double
  /// "760 kcal left"
  let text: String
  /// The words around the number: some languages put them in front.
  let before: String
  let after: String

  init(_ day: WidgetDay) {
    over = day.net > day.goal
    number = String(abs(day.goal - day.net))
    fraction = WidgetDay.Macro(eaten: day.net, goal: day.goal).fraction
    let format = NSLocalizedString(over ? "kcalOver" : "kcalLeft", comment: "")
    text = format.replacingOccurrences(of: "%@", with: number)
    let around = format.components(separatedBy: "%@").map { $0.trimmingCharacters(in: .whitespaces) }
    before = around.first ?? ""
    after = around.last ?? ""
  }
}

private extension WidgetDay.Macro {
  var fraction: Double { goal > 0 ? min(1, max(0, Double(eaten) / Double(goal))) : 0 }
}

/// The app's own colours (lib/ui/theme/plate_theme.dart).
private struct Look {
  struct Macro {
    let fill: Color
    let ink: Color
  }

  let card, track, text, muted, button, onButton, fill, over, overInk: Color
  let protein, carbs, fat: Macro

  init(dark: Bool, tinted: Bool) {
    card = Color(hex: dark ? 0x211E19 : 0xFFFFFF)
    guard !tinted else {
      // A tinted or clear home screen gives everything one colour: only how
      // solid it is still makes a difference.
      let faint = Color.primary.opacity(0.2)
      (track, button) = (faint, faint)
      (text, muted, onButton, fill) = (.primary, .primary.opacity(0.7), .primary, .primary)
      (over, overInk) = (.primary, .primary)
      protein = Macro(fill: .primary, ink: .primary.opacity(0.7))
      (carbs, fat) = (protein, protein)
      return
    }
    track = Color(hex: dark ? 0x363026 : 0xEFE8DB)
    text = Color(hex: dark ? 0xF4EFE6 : 0x2B2620)
    muted = Color(hex: dark ? 0xB5AB9B : 0x6B6357)
    button = Color(hex: dark ? 0x4CC487 : 0x1E7D4A)
    onButton = Color(hex: dark ? 0x0E1F15 : 0xFFFFFF)
    fill = Color(hex: dark ? 0x5AD094 : 0x3DB873)
    over = Color(hex: dark ? 0xF27F6D : 0xE2604E)
    overInk = Color(hex: dark ? 0xF2735F : 0xC2412F)
    protein = Macro(fill: Color(hex: dark ? 0x6AB0F0 : 0x3F8FD6), ink: Color(hex: dark ? 0x6AB0F0 : 0x1E6FB8))
    carbs = Macro(fill: Color(hex: dark ? 0xF4B04E : 0xE8962A), ink: Color(hex: dark ? 0xF4B04E : 0x9C5E0C))
    fat = Macro(fill: Color(hex: dark ? 0xF27F6D : 0xE2604E), ink: Color(hex: dark ? 0xF27F6D : 0xC2412F))
  }
}

private extension Color {
  init(hex: Int) {
    self.init(
      red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
  }
}

@available(iOS 16.0, *)
private struct RenderingMode<Content: View>: View {
  @Environment(\.widgetRenderingMode) private var mode
  @ViewBuilder let content: (_ tinted: Bool) -> Content

  var body: some View { content(mode == .accented) }
}

private extension View {
  /// The widget's background; since iOS 17 the system draws it and the margins.
  @ViewBuilder func card(_ color: Color?) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(color ?? .clear, for: .widget)
    } else if let color {
      padding(16).frame(maxWidth: .infinity, maxHeight: .infinity).background(color)
    } else {
      self
    }
  }
}
